#!/bin/sh
# Regenerate the configurator's branding assets from Mark's master logo SVG.
#
#   scripts/branding_assets.sh "<path to>/Logo Fish.svg"
#
# The master lives in the private Business-Stuff repo
# (Images/Logo/Logo Fish.svg); it is not in here, and CI does not need it,
# because the derived files and a copy of the master are committed under
# configurator/public/assets.  Run this only when the master changes.
#
# What it produces, all in configurator/public/assets:
#   logo-halibut-fish.svg       a copy of the master, unchanged
#   logo-halibut-fish-sky.svg   same paths, filled brand sky, for the dark header
#   favicon-official.svg        the mark centred at 72% width in a brand-navy
#                               rounded square, filled brand green
#   favicon-official.png (64)   rasterized from the badge, for browsers that
#   apple-touch-icon.png (180)  ignore SVG favicons and for iOS
#
# Needs inkscape for the tight crop and the PNGs.
set -e

MASTER=${1:-}
[ -f "$MASTER" ] || { echo "usage: $0 <master logo SVG>" >&2; exit 2; }
command -v inkscape >/dev/null || { echo "inkscape is required" >&2; exit 2; }

HERE=$(cd "$(dirname "$0")/.." && pwd)
OUT=$HERE/configurator/public/assets
TMP=$(mktemp -d)
trap 'rm -rf "$TMP"' EXIT

# A copy of the master, so builds never reach outside this repo.
cp "$MASTER" "$OUT/logo-halibut-fish.svg"

# Header variant: the same art in brand sky.
sed 's/fill:#000000/fill:#4fc3f7/g' "$MASTER" > "$OUT/logo-halibut-fish-sky.svg"

# Tight crop, so the badge can centre the mark by its ink bounds rather than by
# whatever empty margin the drawing's canvas happens to carry.
inkscape -D --export-type=svg -o "$TMP/crop.svg" "$MASTER" >/dev/null

python3 -I - "$TMP/crop.svg" "$OUT/favicon-official.svg" <<'PY'
import re, sys, pathlib
crop = pathlib.Path(sys.argv[1]).read_text(encoding="utf-8")
vb = re.search(r'viewBox="([\d. \-]+)"', crop).group(1).split()
W, H = float(vb[2]), float(vb[3])
root = re.search(r"<svg\b[^>]*>", crop).group(0)
inner = crop[crop.index(root) + len(root): crop.rindex("</svg>")]
inner = re.sub(r"<metadata\b.*?</metadata>", "", inner, flags=re.S)
inner = re.sub(r"<defs\b.*?</defs>", "", inner, flags=re.S)
inner = re.sub(r"<(?:sodipodi|inkscape):[a-zA-Z:-]+\b[^>]*/>", "", inner, flags=re.S)
# The badge declares only the svg namespace, so drop Inkscape's own attributes:
# they are editor leftovers, and leaving them in makes the file invalid XML.
inner = re.sub(r'\s(?:inkscape|sodipodi):[a-zA-Z:-]+=(?:"[^"]*"|\'[^\']*\')', "", inner)
inner = inner.strip().replace("fill:#000000", "fill:#00ad64")
scale = 72.0 / W
w, h = W * scale, H * scale
tx, ty = (100 - w) / 2, (100 - h) / 2
badge = ('<?xml version="1.0" encoding="UTF-8"?>\n'
         '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 100 100" width="100" height="100">\n'
         '  <rect width="100" height="100" rx="22" fill="#000e38"/>\n'
         f'  <g transform="translate({tx:.3f},{ty:.3f}) scale({scale:.5f})">\n    {inner}\n  </g>\n</svg>\n')
pathlib.Path(sys.argv[2]).write_text(badge, encoding="utf-8")
PY

inkscape -w 64  -o "$OUT/favicon-official.png"  "$OUT/favicon-official.svg" >/dev/null
inkscape -w 180 -o "$OUT/apple-touch-icon.png" "$OUT/favicon-official.svg" >/dev/null

ls -l "$OUT"/logo-halibut-fish*.svg "$OUT"/favicon-official.* "$OUT"/apple-touch-icon.png
