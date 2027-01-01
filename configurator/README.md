# HaliKey Web Configurator & Simulator (Pro · MIDI+ · MIDI · Serial)

> **Official HaliKey configurator**, maintained by Halibut Electronics.  Rob
> (N1RWJ / `rwjblue`) wrote it; at his request it was imported into
> `Halibut-Electronics/HaliKey-Releases` on 2026-12-30 (from
> [SmittyHalibut/halikey-configurator](https://github.com/SmittyHalibut/halikey-configurator),
> commit `ce4f36b`) and he stays a contributor.  It is served as the HaliKey
> flasher page at
> <https://halibut-electronics.github.io/HaliKey-Releases/flasher/>; see that
> repo's `scripts/build_configurator.sh` for how it is built.  MIT license
> retained below.

Written from the public HaliKey Pro & HaliKey User's Guides; live USB Serial
was pending full bench verification on shipping Pro hardware when Rob wrote
it.

A static web configurator, native `/dump` preset manager, built-in UF2 firmware updater, and interactive hardware simulator for the Halibut Electronics HaliKey lineup:

- **[HaliKey Pro](https://electronics.halibut.com/product/halikey-pro/)** (`?device=pro`) — RP2350 · hardware iambic keyer, ~2 ms sidetone, USB/Morse audio mixer, OLED menu, 4 message buttons, 3 rotary knobs, 11 remappable inputs
- **[HaliKey MIDI+](https://electronics.halibut.com/product/halikey/)** (`?device=midi-plus`) — RP2040 · 3-input 3.5 mm TRRS jack with CTIA headset splitter support, 4 stored CW messages, single RGB Status LED, boot-time TRS Sleeve short detection
- **[HaliKey MIDI](https://electronics.halibut.com/product/halikey/)** (`?device=midi`) — RP2040 · 2-input 3.5 mm TRS jack, `/ptttip` parallel PTT switch support, 4 stored CW messages, single RGB Status LED
- **[HaliKey Serial / v1](https://electronics.halibut.com/product/halikey/)** (`?device=serial`) — FTDI hardware flow-control adapter (no firmware/CLI) · dedicated pinout, parallel PTT wiring, software setup reference, and simulated `CTS` / `DSR` / `DCD` signal visualizer

Deep-link any device (and optionally the Simulator tab, firmware release, or Firmware Updater) via query parameters, e.g. `?device=pro`, `?device=midi-plus`, `?device=midi`, `?device=serial`, `?device=midi-plus#simulator`, or `?action=flash`.

## Key features

- **Model-agnostic Launchpad & USB auto-detect:** Plug in any HaliKey over USB-C WebSerial (`VID 0x2E8A`, `PID 0x10CD` / `0x10CC`) to auto-detect both hardware model and firmware release, or pick a unit visually to plan offline.
- **Native `/dump` presets:** Save presets locally in your browser as native HaliKey `/dump` text (with optional `# Name:` / `# Device:` / `# Description:` comments), copy clean `/` commands straight to any serial terminal, or import/export `.txt` `/dump` scripts (with drag-and-drop anywhere on the page).
- **Built-in UF2 Firmware Updater:** Reboots connected hardware into BOOTSEL via `/bootsel` (2026-12-21.0+) or 1200-bps touch, verifies `INFO_UF2.TXT` on `RPI-RP2` / `RP2350`, validates UF2 magic, chip families, and `/flasher/current.json` SHA-256 checksums, and writes `firmware-current.uf2` directly from `Halibut-Electronics/HaliKey-Releases`.
- **Versioned firmware release artifacts:** Pulls `/flasher/current.json` and optional per-release `releases/<version>/schema.json` definitions from `HaliKey-Releases`, falling back cleanly to bundled schemas offline and detecting Original pre-rewrite HaliKey MIDI firmware.
- **Interactive hardware simulator:** Model-agnostic chooser with WebMIDI auto-match (`inferDeviceFromMidiName`), animated top-down dual-lever iambic Morse paddle, color-coded MoMIDI Output Monitor (Pause/Copy/Clear), and live Practice Mode syncing back to the Configurator.
- **Static Astro + modular TypeScript architecture:** Canonical per-device metadata in `src/data/devices/*.json` with standalone SVGs in `src/assets/devices/*.svg`, building to plain static HTML/CSS/JS in `dist/` with History API routing that preserves active WebSerial, WebMIDI, and WebAudio connections across views.

## Requirements

- Any modern browser for offline configuration and the simulator.
- **Chrome or Edge** (desktop) for live USB WebSerial, WebMIDI, and the built-in UF2 Firmware Updater.
- Local dev tooling: `mise` (pins Node 26 for Astro, `astro check`, and `node --test`).

## Quick start

```sh
npm install
mise run serve
```

Then open <http://127.0.0.1:4173/>.

Run type checks, unit tests, and production build:

```sh
mise run check
# or individually:
#   mise run lint   (astro check)
#   mise run test   (node --test tests/*.test.ts)
#   mise run build  (astro build -> dist/)
#   mise run stage  (ASTRO_BASE=/halikey-configurator -> _site/)
```

## Protocol reference & integration docs

- Commands, ranges, defaults, pinouts, and menu hierarchy follow the [HaliKey Pro User's Guide](https://halibut-electronics.github.io/HaliKey-Releases/HaliKey%20Pro%20User%20Guide.pdf) and the [HaliKey User's Guide (MIDI / MIDI+)](https://halibut-electronics.github.io/HaliKey-Releases/HaliKey%20User%20Guide.pdf) (unified firmware `2026-12-21.0`).
- [Versioned Firmware Release Artifacts Specification](docs/RELEASE_ARTIFACTS.md) — `releases/index.json`, per-version `schema.json` layout, and optional future WASM simulator contract (`sim_hal.h`).
- [Hardware Bring-Up & Live WebSerial Integration Guide](docs/HARDWARE_INTEGRATION.md) — what is real vs. simulated today, how to capture bench transcripts, and how to verify live hardware I/O.
- [Halibut Electronics Site Integration & Deployment Guide](docs/SITE_INTEGRATION.md) — how to host on `static.electronics.halibut.com` or GitHub Pages, embed/link from `electronics.halibut.com`, and swap production branding & firmware links.

## Branding assets

Official builds (`PUBLIC_IS_OFFICIAL=true`, which `scripts/build_configurator.sh`
sets for our Pages site) use Halibut Electronics' own art; unofficial builds fall
back to Rob's placeholders, so a fork cannot look like ours:

| | Official | Unofficial |
| --- | --- | --- |
| Header mark | `src/assets/branding/logo-halibut-fish-mono.svg`, inlined by `components/Header.astro` (the master mark, `currentColor`, so it is white on the dark header and black on a light one) | drawn fish, inline SVG in `components/Header.astro` |
| Favicon | `public/assets/favicon-official.svg`, with `favicon-official.png` (64) as the fallback and `apple-touch-icon.png` (180) for iOS | `public/assets/favicon.svg` |
| Share card | `public/assets/og-card-official.png` | `public/assets/og-card.png` |
| Device photos | `public/assets/devices/{pro,midi,serial}.jpg` | the same photos |

Where they came from, and what is still owed to Mark:

- The fish comes from Mark's master vector, `Images/Logo/Halibut Fish.svg` in the
  private Business-Stuff repo.  A copy of it is committed here as
  `public/assets/logo-halibut-fish.svg` so a build never depends on that repo.
  Everything else is derived from it and regenerates with
  `scripts/branding_assets.sh`:
  `src/assets/branding/logo-halibut-fish-mono.svg` is the same paths with the
  fill set to `currentColor`, Inkscape's editor markup gone and the size the
  header draws (49 x 20), so `Header.astro` can inline it; the header's own text
  colour then decides what it looks like — white on the brand-navy bar in both
  light and dark, black on a light bar.  There is no longer a brand-sky copy of
  the mark, and `.brand-fish` no longer sets a colour of its own.
  `favicon-official.svg` is the mark centred at 72% width in a brand-navy
  (`#000e38`) rounded square with the fill set to brand green (`#00ad64`); the
  two PNGs are rasterized from that badge.
  `og-card-official.png` still carries the old art and awaits Mark's call on the
  share card.
- The device photos are copies of Mark's own bench photos from
  `HaliKey-Firmware/user-guides/Images/` — `HaliKey Pro On Top-1024px.JPG`,
  `HaliKey-MIDI-USB-End-640px.JPG`, `Serial Front Right 640px.JPG` — the same
  three the user guides caption HaliKey Pro, HaliKey MIDI and HaliKey Serial.
  Resized to 640 px wide.  HaliKey MIDI+ has no photo of its own, so its card
  keeps the line drawing.

## License

MIT — see [LICENSE](LICENSE).

## Changelog

See [CHANGELOG.md](CHANGELOG.md).
