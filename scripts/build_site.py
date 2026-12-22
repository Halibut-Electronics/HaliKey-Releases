#!/usr/bin/env python3
"""Puts together the GitHub Pages site.  The Pages workflow
(.github/workflows/pages.yml) runs it; run it yourself to look before pushing.

    python3 scripts/build_site.py OUT [RELEASES]

OUT, made fresh (everything in it is public):
    /                   docs/
    /flasher/           web/ (but its README): the firmware updater
        changelog.html          CHANGELOG.md
        built.js                the latest release's name, for the updater page

RELEASES is this repo's GitHub Releases metadata, downloaded by the workflow
(`gh release download`): a folder for the latest release holding its current.json,
and a file LATEST naming the one GitHub calls "Latest".  No firmware is copied
onto the site: the updater and every download take it from the GitHub Releases
themselves.  Without it, the updater has no release to name.

Only files git tracks are taken from docs/ and web/, as the workflow sees them.
"""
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


def current_release(releases):
    """The latest release's current.json: its name goes in built.js.  No firmware
    is copied: the site links to the Releases themselves."""
    latest_file = os.path.join(releases, "LATEST")
    if not os.path.exists(latest_file):
        return None
    latest = open(latest_file).read().strip()
    if not latest:
        return None
    rj = os.path.join(releases, latest, "current.json")
    if not os.path.exists(rj):
        sys.exit("the latest release, %s, has no current.json" % latest)
    rel = json.load(open(rj))
    if rel["name"] != latest:
        sys.exit("release %s: its current.json says it's %s" % (latest, rel["name"]))
    print("  latest release: %s" % latest)
    return rel


def main():
    if len(sys.argv) not in (2, 3):
        sys.exit(__doc__)
    out = sys.argv[1]
    releases = sys.argv[2] if len(sys.argv) == 3 else None
    if os.path.exists(out):
        shutil.rmtree(out)
    os.makedirs(out)

    copy_tracked("docs", out)
    flasher = os.path.join(out, "flasher")
    copy_tracked("web", flasher, skip=("README.md",))

    md = MarkdownIt("commonmark", {"html": True})
    with open(os.path.join(flasher, "changelog.html"), "w") as f:
        f.write(CHANGELOG_PAGE % md.render(open(os.path.join(ROOT, "CHANGELOG.md")).read()))

    current = current_release(releases) if releases and os.path.isdir(releases) else None
    shown = current["name"] if current else "(none yet)"
    with open(os.path.join(flasher, "built.js"), "w") as f:
        f.write("document.write(%s);\n" % json.dumps(html.escape(shown)))
    print("Site in %s: latest release %s" % (out, shown))


if __name__ == "__main__":
    main()
