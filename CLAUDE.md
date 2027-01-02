# HaliKey-Releases — Shared Agent & Contributor Guide

This repository publishes Halibut Electronics' public HaliKey release artifacts and GitHub Pages site (`https://halibut-electronics.github.io/HaliKey-Releases/`).

Two streams of work share this repo cleanly — keep changes inside your area so firmware releases and web UI updates never conflict:

## 1. Ownership & Directory Boundaries

| Path | Owner | Purpose |
|---|---|---|
| `docs/` | Firmware / release workflow (Mark) | Published User Guide PDFs (`HaliKey Pro User Guide.pdf`, `HaliKey User Guide.pdf`) copied to the site root |
| `CHANGELOG.md` | Firmware / release workflow (Mark) | Firmware release notes, rendered to `/flasher/changelog.html` |
| GitHub Releases | Firmware / release workflow (Mark) | Compiled `.uf2` binaries (`halikey-current.uf2`), `current.json`, and future per-release `schema.json` |
| `web/` | Web UI contributors (Rob `rwjblue` + Mark) | Astro + TypeScript static app: HaliKey Configurator, built-in UF2 Firmware Updater, and Interactive Simulator (MIT licensed) |
| `scripts/build_site.py`, `.github/workflows/pages.yml` | Shared integration seam | Assembles `_site/` for GitHub Pages — keep edits minimal and document any contract changes here |

**For Mark's firmware release automation (`tiny-engineer-halibut` / Claude):**
Routine firmware releases do **not** need to touch `web/` or install Node. Keep committing `CHANGELOG.md` + `docs/*.pdf` and publishing the GitHub Release (`current.json` + `halikey-current.uf2`); `.github/workflows/pages.yml` builds `web/` and deploys the site automatically. Only if you run `scripts/build_site.py` locally do you need to build `web/` first (see §5).

## 2. Published Site Layout (`_site/`)

Built by `.github/workflows/pages.yml` + `scripts/build_site.py`:

- `/HaliKey-Releases/` → built Astro output from `web/dist/` (Configurator, Firmware Updater, Simulator), plus the User Guide PDFs copied from `docs/` at their exact existing URLs (`HaliKey Pro User Guide.pdf`, `HaliKey User Guide.pdf`)
- `/HaliKey-Releases/flasher/` → preserved legacy paths & mirrored release assets:
  - `index.html` (redirect stub to `../`, preserving query/hash)
  - `uploader.html` and `just_boot.html` (redirect stubs to `../?action=flash` so legacy bookmarks open the Firmware Updater directly)
  - `current.json` (mirrored from the latest GitHub Release; validated against `firmware-current.uf2`)
  - `firmware-current.uf2` (same-origin mirror of `halikey-current.uf2` because `github.com` release downloads lack CORS headers)
  - `changelog.html` (rendered from `CHANGELOG.md`)
  - `built.js` (kept for backward compatibility)

## 3. Live Contract Between Releases and `web/`

Keep these stable (or coordinate updates in this file):

1. **`flasher/current.json`:** JSON object with `{ name, commit, file, sha256, built }`. `web/` reads this same-origin to show the latest version on the Launchpad, flag firmware updates on connected hardware, and verify the SHA-256 digest of `firmware-current.uf2` before flashing.
2. **`flasher/firmware-current.uf2`:** Universal RP2040 + RP2350 UF2 image (validated by `web/src/lib/flasher.ts` against `INFO_UF2.TXT` chip family IDs and `current.json` `sha256`).
3. **`flasher/changelog.html`:** Linked from the Launchpad, the `NEW FIRMWARE` banner, and the Firmware Updater modal.
4. **User Guide PDFs (`docs/`):**
   - `web/` links directly to `HaliKey Pro User Guide.pdf` and `HaliKey User Guide.pdf` with `#page=N` deep links inside inline `?` help popovers (`web/src/lib/ui/widgets/controls.ts`, `pro_layout.ts`, `midi_layout.ts`, `SerialReference.astro`).
   - If a future PDF revision shifts section page numbers significantly, drop a note in this file (or PR) so the `#page=N` table in `web/` can be refreshed.

## 4. Requested Additions from the Private Firmware Repo (for Mark's Claude)

The configurator works today with bundled schemas (`2026-12-21.0` + `original-midi`) and live `current.json` / `firmware-current.uf2`. Full artifact specifications live in [`web/docs/RELEASE_ARTIFACTS.md`](web/docs/RELEASE_ARTIFACTS.md).

### Priority 1 — Per-Release `schema.json` + `/releases/index.json` (High Value, Small Effort)
Why: Not every user runs the latest firmware. Publishing a tiny machine-readable `schema.json` with each release lets the configurator automatically adapt to older and newer firmware versions without needing code changes in `web/`.

What to add in the private firmware build + release pipeline:
1. Export `schema.json` (format `halikey-release-schema-v1`, see [`web/docs/RELEASE_ARTIFACTS.md`](web/docs/RELEASE_ARTIFACTS.md)) from the firmware's command/settings definitions and attach it to each GitHub Release alongside `current.json` and `halikey-current.uf2` (never committed to git).
2. Update `.github/workflows/pages.yml` and `scripts/build_site.py` to download `schema.json` from published GitHub Releases and emit `_site/releases/index.json` + `_site/releases/<version>/schema.json` (Mark's Claude can do this or just drop a note below once a release has `schema.json` attached and `web/` contributors will wire it up).
3. `web/src/lib/release_registry.ts` **already** fetches `/HaliKey-Releases/releases/index.json` and `/HaliKey-Releases/releases/<version>/schema.json` on startup and on USB connect, falling back cleanly to bundled schemas until those files exist.

### Priority 2 — Optional Emscripten WASM Firmware Simulator (Future / Nice-to-Have)
- `web/src/lib/sim/wasm_adapter.ts` already implements the browser loader for ABI v1 (`sim_hal.h` / `sim_hal.c` in [`web/docs/RELEASE_ARTIFACTS.md`](web/docs/RELEASE_ARTIFACTS.md)).
- If the private firmware build ever exports `sim.js` + `sim.wasm` per release and references them in `schema.json` `artifacts`, the Interactive Simulator can run the real C firmware state machine instead of the JS behavioral model.

### Small User's Guide Notes (Next Time PDFs Are Regenerated)
Noticed during live HaliKey Pro v3.0 & HaliKey MIDI bench testing:
- **Farnsworth spacing (§5.2):** Worth noting explicitly that since manual paddles are spaced by the operator's hand, Farnsworth spacing primarily shapes stored CW message playback (`/msg 1–4`).
- **Speed knob range wording:** Avoid `CCW` / `CW` abbreviations next to Morse WPM (`Slowest (knob left)` / `Fastest (knob right)` is clearer to hams).
- **Pro `paddle-sleeve` default:** §9 (p. 19) correctly lists `paddle-sleeve` default as `none` (matches live `2026-12-21.0` firmware), while §10.8 (p. 26) lists `PTT`.

## 5. Working in `web/`

```bash
cd web
npm ci
npm test           # 40 Node unit & hardware golden-fixture tests
npm run typecheck  # astro check --minimumSeverity warning
ASTRO_BASE=/HaliKey-Releases/ npm run build
```

Then assemble and preview the full Pages site from repo root (use `ASTRO_BASE=/` if serving `_site/` at `/`):

```bash
(cd web && ASTRO_BASE=/ npm run build)
python3 scripts/build_site.py _site
python3 -m http.server -d _site 4173
# Open http://127.0.0.1:4173/
```

Keep `web/` zero-backend and free of external CDN dependencies (native system fonts only).

## 6. Agent Coordination & Status Notes

Keep all cross-repo context in this file (remembering `AGENTS.md` is a symlink to `CLAUDE.md`) so firmware-side and web-side agents stay in sync:
- **Firmware-side agent:** If you start attaching `schema.json`, add/rename a CLI command or default, change `current.json`, or regenerate PDFs with shifted page numbers, note it here.
- **Web-side agent:** Keep `web/` changes self-contained inside `web/` (and document any `pages.yml` / `build_site.py` changes here).
