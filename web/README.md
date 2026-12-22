# The HaliKey firmware updater site

The pages of the firmware updater, published in `flasher/` on GitHub Pages
(halibut-electronics.github.io/HaliKey-Releases/flasher/) by the Pages
workflow, along with the change log (see `scripts/build_site.py`).  The
firmware itself isn't copied onto the site: the updater fetches it straight
from this repo's GitHub Releases.  This README isn't published.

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
