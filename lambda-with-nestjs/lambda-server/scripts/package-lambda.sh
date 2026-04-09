#!/usr/bin/env bash
# Build Nest (webpack via nest-cli.json) and assemble Lambda: dist/main.js + production node_modules.
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT"

rm -rf lambda-package
npm run build
mkdir -p lambda-package
cp -R dist/. lambda-package/
cp package.json package-lock.json lambda-package/
(cd lambda-package && npm ci --omit=dev)

echo "Lambda package ready at ${ROOT}/lambda-package"
