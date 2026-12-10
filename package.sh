#!/usr/bin/env bash
# Package the mod into a Factorio-ready zip: <name>_<version>.zip
# containing a single top-level folder <name>_<version>/.
# Excludes .git, editor config, previous zips and other non-shipping files.
set -euo pipefail
cd "$(dirname "$0")"

NAME=$(python3 -c "import json; print(json.load(open('info.json'))['name'])")
VERSION=$(python3 -c "import json; print(json.load(open('info.json'))['version'])")
OUT="${NAME}_${VERSION}.zip"
STAGE="${NAME}_${VERSION}"

rm -f "$OUT"

# Stage a clean copy under the expected top-level folder name
TMP=$(mktemp -d)
trap 'rm -rf "$TMP"' EXIT
mkdir "$TMP/$STAGE"
cp -r . "$TMP/$STAGE/"

# Remove everything that must not ship
rm -rf \
  "$TMP/$STAGE/.git" \
  "$TMP/$STAGE/.github" \
  "$TMP/$STAGE/.vscode" \
  "$TMP/$STAGE/dev" \
  "$TMP/$STAGE/graphics/unused" \
  "$TMP/$STAGE/.gitignore" \
  "$TMP/$STAGE/package.sh" \
  "$TMP/$STAGE"/*.zip

cd "$TMP"
zip -r -q "$OLDPWD/$OUT" "$STAGE"
cd "$OLDPWD"

echo "Created $OUT:"
zip -sf "$OUT" | head -5
echo "  ... ($(zip -sf "$OUT" | wc -l) files total)"
