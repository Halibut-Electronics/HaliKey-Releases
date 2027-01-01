#!/bin/sh
# Builds the configurator (configurator/) into configurator/dist, with the
# paths and branding of where it is served: the flasher page on our Pages
# site, https://halibut-electronics.github.io/HaliKey-Releases/flasher/.
# The Pages workflow runs this before scripts/build_site.py, which copies
# configurator/dist into the site's /flasher/.
#
# Run it after changing anything under configurator/src: the dist is not
# committed, the source is.  Requires Node 20 or newer (Rob's mise pins 26;
# Astro 5 works with 20).
#
# Run Rob's own tests too: (cd configurator && npm test) needs Node 26
# (they import the .ts files directly, which Node only does from 23).
set -e
cd "$(dirname "$0")/../configurator"
[ -d node_modules ] || npm ci
ASTRO_BASE=/HaliKey-Releases/flasher \
PUBLIC_SITE_URL=https://halibut-electronics.github.io/HaliKey-Releases/flasher/ \
PUBLIC_REPO_URL=https://github.com/Halibut-Electronics/HaliKey-Releases \
PUBLIC_IS_OFFICIAL=true \
npm run build
