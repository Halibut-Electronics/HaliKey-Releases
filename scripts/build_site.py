#!/usr/bin/env python3
"""Puts together the GitHub Pages site.  The Pages workflow
(.github/workflows/pages.yml) runs it; run it yourself to look before pushing.

    python3 scripts/build_site.py OUT [RELEASES]

OUT, made fresh (everything in it is public):
    /                   web/dist/ (HaliKey Configurator, Firmware Updater & Simulator)
                        + User Guide PDFs from docs/
    /flasher/           legacy redirect stubs (index.html, uploader.html, just_boot.html)
        changelog.html          CHANGELOG.md
        built.js                the latest release's name (legacy compatibility)
        current.json            the latest release's metadata + SHA-256 digest
        firmware-current.uf2    the latest release's firmware, for the browser
                                updater alone: github.com release assets have no
                                CORS headers, so the updater can't fetch them
                                cross-origin; everything else uses Releases

RELEASES is this repo's GitHub Releases metadata, downloaded by the workflow
(`gh release download`): a folder for the latest release holding its current.json
and halikey-current.uf2, and a file LATEST naming the one GitHub calls "Latest".
Without it, the updater has no release to name and no firmware to offer.

Build the Astro app in `web/` first before running this script:
    cd web && npm ci && ASTRO_BASE=/HaliKey-Releases/ npm run build
"""
import hashlib
import html
import json
import os
import shutil
import subprocess
import sys

from markdown_it import MarkdownIt

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))

CHANGELOG_PAGE = """<!DOCTYPE html>
<html>
<head>
<meta charset="utf-8"/>
<title>HaliKey Firmware Change Log</title>
<style>
body { font-family: sans-serif; max-width: 50em; margin: 2em auto; padding: 0 1em; line-height: 1.4; }
code { background: #eee; padding: 0 0.2em; }
h2 { border-top: 1px solid #ccc; padding-top: 0.8em; }
</style>
</head>
<body>
%s
</body>
</html>
"""


def tracked(folder):
    out = subprocess.run(["git", "ls-files", "-z", folder], cwd=ROOT, capture_output=True, text=True, check=True)
    return [p for p in out.stdout.split("\0") if p]


def copy_tracked(folder, dest, skip=()):
    for path in tracked(folder):
        if os.path.basename(path) in skip:
            continue
        target = os.path.join(dest, os.path.relpath(path, folder))
        os.makedirs(os.path.dirname(target), exist_ok=True)
        shutil.copy2(os.path.join(ROOT, path), target)


def current_release(releases, flasher):
    """The latest release: its name goes in built.js, and its firmware is mirrored
    as firmware-current.uf2 for the browser updater (its sha256 checked)."""
    latest_file = os.path.join(releases, "LATEST")
    if not os.path.exists(latest_file):
        return None
    latest = open(latest_file).read().strip()
    if not latest:
        return None
    rj = os.path.join(releases, latest, "current.json")
    uf2 = os.path.join(releases, latest, "halikey-current.uf2")
    if not os.path.exists(rj) or not os.path.exists(uf2):
        sys.exit("the latest release, %s, has no current.json and halikey-current.uf2" % latest)
    rel = json.load(open(rj))
    if rel["name"] != latest:
        sys.exit("release %s: its current.json says it's %s" % (latest, rel["name"]))
    if hashlib.sha256(open(uf2, "rb").read()).hexdigest() != rel["sha256"]:
        sys.exit("release %s: halikey-current.uf2's SHA-256 doesn't match current.json" % latest)
    shutil.copy2(uf2, os.path.join(flasher, "firmware-current.uf2"))
    shutil.copy2(rj, os.path.join(flasher, "current.json"))
    print("  latest release: %s (firmware mirrored for the updater)" % latest)
    return rel


def main():
    if len(sys.argv) not in (2, 3):
        sys.exit(__doc__)
    out = sys.argv[1]
    releases = sys.argv[2] if len(sys.argv) == 3 else None
    if os.path.exists(out):
        shutil.rmtree(out)
    web_dist = os.path.join(ROOT, "web", "dist")
    if not os.path.isfile(os.path.join(web_dist, "index.html")):
        sys.exit(
            "web/dist/index.html is missing. Build the web app first:\n"
            "  cd web && npm ci && ASTRO_BASE=/HaliKey-Releases/ npm run build"
        )
    shutil.copytree(web_dist, out)
    copy_tracked("docs", out, skip=("index.html",))

    flasher = os.path.join(out, "flasher")
    os.makedirs(flasher, exist_ok=True)

    md = MarkdownIt("commonmark", {"html": True})
    with open(os.path.join(flasher, "changelog.html"), "w") as f:
        f.write(CHANGELOG_PAGE % md.render(open(os.path.join(ROOT, "CHANGELOG.md")).read()))

    current = current_release(releases, flasher) if releases and os.path.isdir(releases) else None
    shown = current["name"] if current else "(none yet)"
    with open(os.path.join(flasher, "built.js"), "w") as f:
        f.write("document.write(%s);\n" % json.dumps(html.escape(shown)))
    print("Site in %s: latest release %s" % (out, shown))


if __name__ == "__main__":
    main()
