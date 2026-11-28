#!/bin/bash
set -euo pipefail

ROOT="$(cd "$(dirname "$0")" && pwd)"
BUILD="$ROOT/build"
APP="$BUILD/HAO USB Installer.app"
DMG="$BUILD/HAO-USB-Installer-Intel.dmg"

rm -rf "$BUILD"
mkdir -p "$APP/Contents/MacOS" "$APP/Contents/Resources"

xcrun swiftc -O -target x86_64-apple-macosx13.0 \
  -framework Cocoa -framework Foundation \
  "$ROOT/HAOInstaller/Sources/main.swift" \
  -o "$APP/Contents/MacOS/HAOInstaller"

cat > "$APP/Contents/Info.plist" <<'PLIST'
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
  <key>CFBundleExecutable</key><string>HAOInstaller</string>
  <key>CFBundleIdentifier</key><string>org.foundinacan.hao-usb-installer</string>
  <key>CFBundleName</key><string>HAO USB Installer</string>
  <key>CFBundlePackageType</key><string>APPL</string>
  <key>CFBundleShortVersionString</key><string>1.1</string>
  <key>LSMinimumSystemVersion</key><string>13.0</string>
  <key>NSHighResolutionCapable</key><true/>
  <key>NSAppleEventsUsageDescription</key><string>HAO USB Installer opens Terminal to run the official HAO installer.</string>
</dict>
</plist>
PLIST

/usr/bin/codesign --force --deep --sign - "$APP"
mkdir -p "$BUILD/dmg-root"
cp -R "$APP" "$BUILD/dmg-root/"
ln -s /Applications "$BUILD/dmg-root/Applications"
hdiutil create -volname "HAO USB Installer" -srcfolder "$BUILD/dmg-root" -ov -format UDZO "$DMG"
echo "Created: $DMG"
