#!/bin/sh
set -eu
cd "$(dirname "$0")"
case "${1:---dry-run}" in
  --dry-run|--publish) ;;
  *) exit 2 ;;
esac
test -s dist/public/index.html || { echo "Build ausente em dist/public" >&2; exit 1; }
node -e '
const c = require("./wrangler.json")
if (c.name !== "ginkgo-landing" || c.workers_dev !== false || c.preview_urls !== false ||
    c.routes?.length !== 2 || c.routes[0].pattern !== "ginkgoaisystems.com" ||
    c.routes[1].pattern !== "www.ginkgoaisystems.com" || c.routes[1].custom_domain !== true ||
    c.routes[0].custom_domain !== true || c.assets.directory !== "./dist/public") process.exit(1)
'
set -- "${1:---dry-run}"
if [ "$1" = --publish ]; then set --; fi
exec npx --yes wrangler@4.176.0 deploy --config wrangler.json "$@"
