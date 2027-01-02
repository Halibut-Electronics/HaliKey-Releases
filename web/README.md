# HaliKey Web Configurator, Firmware Updater & Simulator

Static Astro + TypeScript web app (MIT licensed) published to
`https://halibut-electronics.github.io/HaliKey-Releases/` by
`.github/workflows/pages.yml` and `scripts/build_site.py`.

Replaces the legacy `RPI_Uploader` HTML pages with a unified, zero-backend
browser tool covering:

- **Built-in UF2 Firmware Updater** (RP2040 / RP2350): `/bootsel` + 1200-bps fallback,
  `INFO_UF2.TXT` board check, UF2 family + SHA-256 verification against `current.json`,
  and automatic USB reboot detection & reconnect.
- **USB Serial Configurator** (Chrome / Edge / Brave): live `/show` & `/dump` readback,
  hardware-anchored workspaces for HaliKey Pro, MIDI, and MIDI+, side-by-side diff review,
  `/dump` backup/restore, presets, and Serial Reference for HaliKey Serial / v1.
- **Interactive Simulator**: animated paddle & live CW keying ribbon, WebMIDI input,
  MoMIDI Output Monitor, WebAudio sidetone, and virtual CLI.

## Local Development

```bash
cd web
npm ci
npm run dev        # http://127.0.0.1:4173/
npm run typecheck  # astro check --minimumSeverity warning
npm test           # zero-dependency Node test suite (node --test tests/*.test.ts)
ASTRO_BASE=/HaliKey-Releases/ npm run build
```

To preview the full GitHub Pages `_site/` bundle locally:

```bash
# From the repository root (build web with ASTRO_BASE=/ for local root preview):
(cd web && ASTRO_BASE=/ npm run build)
python3 scripts/build_site.py _site
python3 -m http.server -d _site 4173
# Open http://127.0.0.1:4173/
```

## Branding Assets

- **Header logo & favicons:** `public/assets/logo-halibut-fish.svg` is a copy of Halibut Electronics' master vector fish mark (`Logo Fish.svg`). `public/assets/logo-halibut-fish-white.svg` renders the mark in white for the dark navy header; `public/assets/favicon.svg`, `public/assets/favicon.png`, and `public/assets/apple-touch-icon.png` are generated from the same master vector.
- **Product photos:** `public/assets/devices/{pro,midi,serial}.jpg` (640 px wide) come from Mark's bench photos in `HaliKey-Firmware/user-guides/Images/` (`midi.jpg` is also used for HaliKey MIDI+ until a dedicated photo is taken).

## Release Artifacts Contract

See [docs/RELEASE_ARTIFACTS.md](docs/RELEASE_ARTIFACTS.md) and the repository
root [CLAUDE.md](../CLAUDE.md) for the release-tree schema (`releases/index.json`,
`releases/<version>/schema.json`, and optional WASM simulator) and coordination
notes with the private firmware repo.
