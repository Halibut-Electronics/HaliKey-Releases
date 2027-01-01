#!/bin/sh
# Regenerate the configurator's branding assets from Mark's master logo SVG.
#
#   scripts/branding_assets.sh "<path to>/Halibut Fish.svg"
#
# The master lives in the private Business-Stuff repo
# (Images/Logo/Halibut Fish.svg); it is not in here, and CI does not need it,
# because the derived files and a copy of the master are committed.  Run this
# only when the master changes.
#
# What it produces:
#   configurator/public/assets/logo-halibut-fish.svg
#                               a copy of the master, unchanged
#   configurator/src/assets/branding/logo-halibut-fish-mono.svg
#                               the same paths filled currentColor, at header
#                               size, with Inkscape's editor markup gone:
#                               components/Header.astro inlines it, so the mark
#                               takes the header's ink (white on the navy bar,
#                               black on a light one) instead of one brand blue
#   configurator/public/assets/favicon-official.svg
#                               the mark centred at 72% width in a brand-navy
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
IN=$HERE/configurator/src/assets/branding
TMP=$(mktemp -d)
trap 'rm -rf "$TMP"' EXIT
mkdir -p "$IN"

# A copy of the master, so builds never reach outside this repo.
cp "$MASTER" "$OUT/logo-halibut-fish.svg"

# Header variant: the same paths, filled currentColor, at the size the header
# draws them, and stripped of Inkscape's editor markup because it goes inline
# into every page.  The header's own colour decides what the mark looks like,
# so one file covers light and dark; the old brand-sky copy is gone.
python3 -I - "$MASTER" "$IN/logo-halibut-fish-mono.svg" <<'PY'
import re, sys, pathlib
src = pathlib.Path(sys.argv[1]).read_text(encoding="utf-8")
vb = re.search(r'viewBox="([\d. \-]+)"', src).group(1)
W, H = (float(v) for v in vb.split()[2:4])
root = re.search(r"<svg\b[^>]*>", src).group(0)
inner = src[src.index(root) + len(root): src.rindex("</svg>")]
inner = re.sub(r"<metadata\b.*?</metadata>", "", inner, flags=re.S)
inner = re.sub(r"<defs\b.*?</defs>", "", inner, flags=re.S)
inner = re.sub(r"<(?:sodipodi|inkscape):[a-zA-Z:-]+\b[^>]*/>", "", inner, flags=re.S)
# Editor leftovers only: they make the inlined page heavier and the namespaces
# they declare are not ours.
inner = re.sub(r'\s(?:inkscape|sodipodi):[a-zA-Z:-]+=(?:"[^"]*"|\'[^\']*\')', "", inner)
inner = inner.strip().replace("fill:#000000", "fill:currentColor")
# 49 x 20 is what the header has always drawn; the master's canvas ratio is
# 88.9 x 36.5, so this keeps the mark the same shape, ink and all.
mono = ('<?xml version="1.0" encoding="UTF-8"?>\n'
        f'<svg xmlns="http://www.w3.org/2000/svg" viewBox="{vb}" width="49" height="20">\n'
        f'{inner}\n</svg>\n')
pathlib.Path(sys.argv[2]).write_text(mono, encoding="utf-8")
print(f"mono mark: viewBox {vb}, drawn 49x20")
PY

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

ls -l "$OUT"/logo-halibut-fish.svg "$IN"/logo-halibut-fish-mono.svg \
      "$OUT"/favicon-official.* "$OUT"/apple-touch-icon.png
