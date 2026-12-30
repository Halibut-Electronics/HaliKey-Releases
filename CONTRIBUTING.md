# Contributing to HaliKey-Releases

Thanks for contributing! This repository publishes Halibut Electronics' public
HaliKey releases, User Guide PDFs, and the browser-based **HaliKey Configurator,
Firmware Updater & Simulator** at
<https://halibut-electronics.github.io/HaliKey-Releases/>.

## Repository Scope

| Path | Ownership & Notes |
|---|---|
| `web/` | Open-source Astro + TypeScript web app ([MIT License](web/LICENSE)) — PRs welcome here |
| `scripts/build_site.py`, `.github/workflows/` | GitHub Pages & CI assembly — keep changes minimal and tested end-to-end |
| `docs/`, `CHANGELOG.md`, GitHub Releases | Published by Halibut Electronics' private firmware release pipeline — do not hand-edit PDFs or commit `.uf2` binaries into git |
| `CLAUDE.md` (`AGENTS.md` symlink) | Shared contributor & coding-agent guide documenting the live `/flasher/` and future `/releases/` contracts |

## Prerequisites

- **Node.js 26 LTS** (recommended; minimum **Node 22.18+**, which enables built-in TypeScript stripping for `node --test`)
- **Python 3.12+** with `markdown-it-py` (only needed to run `scripts/build_site.py` for full GitHub Pages assembly previews)

## Developing in `web/`

```bash
cd web
npm ci
npm run dev        # local dev server at http://127.0.0.1:4173/
```

Before opening a pull request, run the full check suite from `web/`:

```bash
npm test           # unit & golden bench-fixture tests (node --test tests/*.test.ts)
npm run typecheck  # astro check --minimumSeverity warning
ASTRO_BASE=/HaliKey-Releases/ npm run build
```

## Previewing the Full GitHub Pages Site

To verify how `scripts/build_site.py` combines `web/dist/`, `docs/*.pdf`,
`CHANGELOG.md`, and the `/flasher/` redirect stubs:

```bash
# Build web/ for local root serving (ASTRO_BASE=/):
(cd web && ASTRO_BASE=/ npm run build)

# Assemble _site/ (install markdown-it-py in a venv or run via uv):
python3 scripts/build_site.py _site
# or: uv run --with markdown-it-py python3 scripts/build_site.py _site

python3 -m http.server -d _site 4173
# Open http://127.0.0.1:4173/
```

To also test live `current.json` / `firmware-current.uf2` mirroring locally,
download the latest release into `releases/` (gitignored) and pass it as the
second argument:

```bash
latest=$(gh release view --repo Halibut-Electronics/HaliKey-Releases --json tagName -q .tagName)
mkdir -p "releases/$latest"
echo "$latest" > releases/LATEST
gh release download "$latest" --repo Halibut-Electronics/HaliKey-Releases \
  -D "releases/$latest" -p current.json -p halikey-current.uf2
python3 scripts/build_site.py _site releases
```

## Hardware & Browser Testing Notes

- Direct USB Serial (`WebSerial`) and UF2 drive picking (`File System Access`)
  require desktop **Chrome**, **Edge**, or **Brave**.
- Keep `web/` zero-backend and free of external runtime CDN dependencies
  (native system fonts only).
- When changing CLI parsing, command formatting, or device capabilities, include
  a regression test in `web/tests/` (using `/show` and `/dump` captures from real
  hardware when possible).

## Pull Requests

1. Fork the repo and work on a feature branch off `main`.
2. Keep `web/` changes self-contained; if you change anything in the
   `/flasher/` or `/releases/` contract, update [CLAUDE.md](CLAUDE.md) and
   [web/docs/RELEASE_ARTIFACTS.md](web/docs/RELEASE_ARTIFACTS.md) to match.
3. Open a pull request against `Halibut-Electronics/HaliKey-Releases` (`main`)
   with a concise summary of what changed and how you tested it.
