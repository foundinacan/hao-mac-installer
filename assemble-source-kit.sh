#!/bin/bash
set -euo pipefail

ROOT="$(cd "$(dirname "$0")" && pwd)"
STAGE="$ROOT/build/HAO-Source-Kit"
DMG="$ROOT/build/HAO-Source-Kit-Intel-Mac.dmg"
ZIP="$ROOT/build/HAO-Source-Kit.zip"

rm -rf "$ROOT/build"
mkdir -p "$STAGE/Upstream"

cp -R "$ROOT/upstream/hao-patcher" "$STAGE/Upstream/hao-patcher"
cp -R "$ROOT/upstream/hao-assets" "$STAGE/Upstream/hao-assets"
cp "$ROOT/HAO-SOURCE-KIT-README.md" "$STAGE/README.md"

cat > "$STAGE/Check-HAO-Release.command" <<'CHECK'
#!/bin/bash
set -u
cd "$(dirname "$0")"
echo "HAO official release payload check"
echo "=================================="
ASSETS="Upstream/hao-assets"
missing=0
for f in hao release.json SHA256SUMS; do
  if find "$ASSETS" -type f -name "$f" -print -quit | grep -q .; then
    echo "[FOUND] $f"
  else
    echo "[MISSING] $f"
    missing=1
  fi
done
if find "$ASSETS" -type f -name 'hao-*.tar' -print -quit | grep -q .; then
  echo "[FOUND] versioned hao-*.tar archive"
else
  echo "[MISSING] versioned hao-*.tar archive"
  missing=1
fi
if [ "$missing" -eq 0 ]; then
  echo
  echo "A candidate release payload is present. Read the upstream verification and install docs before using it."
else
  echo
  echo "This source kit is NOT a USB installer. The official release payload is not included."
  echo "Do not substitute files from untrusted sources."
fi
echo
read -r -p "Press Return to close..."
CHECK
chmod +x "$STAGE/Check-HAO-Release.command"

# Preserve upstream repository metadata and source; do not invent generated release binaries.
ditto -c -k --sequesterRsrc --keepParent "$STAGE" "$ZIP"
hdiutil create -volname "HAO Source Kit" -srcfolder "$STAGE" -ov -format UDZO "$DMG"
echo "Created: $DMG"
echo "Created: $ZIP"
