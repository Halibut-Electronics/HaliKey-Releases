# The HaliKey firmware updater pages (legacy)

Since 2026-12-30 the configurator (`configurator/`, built by
`scripts/build_configurator.sh`) is the flasher page: its `index.html` is
served at `flasher/`, and its own Firmware Update feature is the primary way
to flash.  These pages stay published at the same paths as a fallback for that
page: `uploader.html`, `just_boot.html` and `branding.js`.  They are not a way
around anything: `uploader.html` writes the bootloader drive with the browser's
File System Access API (`showDirectoryPicker`), exactly like the configurator
does, so whichever page the customer is on, the process is the same two steps
— reboot the HaliKey into its bootloader, then get `firmware-current.uf2` onto
the `RPI-RP2` / `RP2350` drive it mounts.  Where a page can pick the drive it
writes it in one click; where it cannot, the customer downloads the `.uf2` and
copies it onto the drive.  Mark proved that process end to end on Firefox and
on non-snap Chromium, 2027-01-01.  `web/index.html`, the old updater's link
page, is not published any more: the configurator's page took its place.  Don't
delete the others until a browser session has proved the configurator's updater
on both chips.

The pages below are published in `flasher/` on GitHub Pages
(halibut-electronics.github.io/HaliKey-Releases/flasher/) by the Pages
workflow, along with the change log and the current firmware as
`firmware-current.uf2` (see `scripts/build_site.py`).  The uf2 is mirrored
onto the site only because a browser can't fetch a github.com release asset
cross-origin; Releases are the source of it.  This README isn't published.

- `index.html`: ours.  How to update, with links to the two below.
- `uploader.html`: flashes the current firmware from the browser.  An unmodified
  copy of `rp2040-uploader.html` from RPI_Uploader; our names for it are in
  `branding.js`.
- `just_boot.html`: reboots a board into BOOTSEL, for a drag and drop.
  An unmodified copy from RPI_Uploader.

RPI_Uploader is Jean-Luc Deladriere's (github.com/deladriere/RPI_Uploader, no
licence stated yet), with Mark Smith's `uf2_url` query parameter, and the
RP2350 support, UF2 check and branding.js in
`upstream/rpi-uploader-rp2350-branding.patch` in the (private) HaliKey-Firmware
repo.  To update them, copy the two files over from a newer RPI_Uploader: keep
them unmodified, so that stays a plain copy.
