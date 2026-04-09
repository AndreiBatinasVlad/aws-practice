#!/usr/bin/env bash
# Webpack build → dist/main.js, then production node_modules inside dist/ (Lambda artifact).
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT"

npm run build
cp package.json package-lock.json dist/
(cd dist && npm ci --omit=dev)

echo "Lambda artifact ready at ${ROOT}/dist (main.js + node_modules)"
