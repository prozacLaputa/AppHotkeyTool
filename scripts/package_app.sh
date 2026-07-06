#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "$0")/.." && pwd)"
APP_NAME="快捷启动"
BUNDLE_ID="com.comind.AppHotkeyTool"
DIST_DIR="$ROOT_DIR/dist"
APP_DIR="$DIST_DIR/$APP_NAME.app"
CONTENTS_DIR="$APP_DIR/Contents"
MACOS_DIR="$CONTENTS_DIR/MacOS"
RESOURCES_DIR="$CONTENTS_DIR/Resources"
ICONSET_DIR="$DIST_DIR/AppIcon.iconset"
ASSET_BUILD_DIR="$DIST_DIR/asset-build"

cd "$ROOT_DIR"

swift build -c release --disable-sandbox

rm -rf "$APP_DIR" "$ICONSET_DIR" "$DIST_DIR/AppIcon.icns" "$ASSET_BUILD_DIR"
mkdir -p "$MACOS_DIR" "$RESOURCES_DIR" "$ASSET_BUILD_DIR"

swift scripts/generate_icon.swift "$ICONSET_DIR"
if iconutil -c icns "$ICONSET_DIR" -o "$RESOURCES_DIR/AppIcon.icns"; then
  ICON_PLIST_ENTRY='  <key>CFBundleIconFile</key>
  <string>AppIcon</string>'
else
  echo "warning: iconutil failed; the app can still draw its runtime icon" >&2
  ICON_PLIST_ENTRY=''
fi

cp ".build/release/AppHotkeyTool" "$MACOS_DIR/$APP_NAME"

xcrun actool Assets.xcassets \
  --compile "$RESOURCES_DIR" \
  --platform macosx \
  --minimum-deployment-target 14.0 \
  --app-icon AppIcon \
  --output-partial-info-plist "$ASSET_BUILD_DIR/asset-info.plist" >/dev/null

cat > "$CONTENTS_DIR/Info.plist" <<PLIST
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
  <key>CFBundleDevelopmentRegion</key>
  <string>zh_CN</string>
  <key>CFBundleExecutable</key>
  <string>$APP_NAME</string>
$ICON_PLIST_ENTRY
  <key>CFBundleIdentifier</key>
  <string>$BUNDLE_ID</string>
  <key>CFBundleInfoDictionaryVersion</key>
  <string>6.0</string>
  <key>CFBundleIconName</key>
  <string>AppIcon</string>
  <key>CFBundleName</key>
  <string>$APP_NAME</string>
  <key>CFBundleDisplayName</key>
  <string>$APP_NAME</string>
  <key>CFBundlePackageType</key>
  <string>APPL</string>
  <key>CFBundleShortVersionString</key>
  <string>0.1.0</string>
  <key>CFBundleVersion</key>
  <string>1</string>
  <key>LSMinimumSystemVersion</key>
  <string>14.0</string>
  <key>LSUIElement</key>
  <true/>
  <key>NSHumanReadableCopyright</key>
  <string>Copyright © 2026 AppHotkeyTool</string>
</dict>
</plist>
PLIST

codesign -f --deep --sign - "$APP_DIR"

echo "$APP_DIR"
