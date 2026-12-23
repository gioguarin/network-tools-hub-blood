#!/bin/sh
# Builds a self-contained macOS .app bundle (dist/NetworkToolsHub.app) with bundled
# Markdown curriculum under Contents/Resources/docs so it works from Finder or /Applications.
set -eu

REPO_ROOT=$(CDPATH='' cd -- "$(dirname "$0")/.." && pwd -P)
cd "$REPO_ROOT"

BLOOD_BIN="${BLOOD_BIN:-$(command -v blood || true)}"
if [ -z "$BLOOD_BIN" ] && [ -x "$HOME/.blood/bin/blood" ]; then
  BLOOD_BIN="$HOME/.blood/bin/blood"
fi
if [ -z "$BLOOD_BIN" ]; then
  echo "error: 'blood' not found on PATH or ~/.blood/bin/blood" >&2
  exit 1
fi

APP_DIR="$REPO_ROOT/dist/NetworkToolsHub.app"
MACOS_DIR="$APP_DIR/Contents/MacOS"
RES_DIR="$APP_DIR/Contents/Resources"

rm -rf "$APP_DIR"
mkdir -p "$MACOS_DIR" "$RES_DIR"

echo "Building native Apple Silicon desktop binary (net_hub_desktop.main)..."
"$BLOOD_BIN" build net_hub_desktop.main -o "$MACOS_DIR/NetworkToolsHub-bin"
chmod +x "$MACOS_DIR/NetworkToolsHub-bin"

cp -R "$REPO_ROOT/docs" "$RES_DIR/docs"

ICON_SRC="$REPO_ROOT/assets/AppIcon.icns"
if [ ! -f "$ICON_SRC" ] && [ -x /usr/bin/swift ]; then
  echo "Generating macOS AppIcon.icns via scripts/generate-macos-icon.swift..."
  /usr/bin/swift -module-cache-path /tmp/swift-module-cache "$REPO_ROOT/scripts/generate-macos-icon.swift"
fi
if [ -f "$ICON_SRC" ]; then
  cp "$ICON_SRC" "$RES_DIR/AppIcon.icns"
fi

cat > "$MACOS_DIR/NetworkToolsHub" <<'EOF'
#!/bin/sh
SELF_DIR=$(CDPATH='' cd -- "$(dirname "$0")" && pwd -P)
RES_DOCS="$SELF_DIR/../Resources/docs"
if [ -z "${NET_HUB_DOCS:-}" ] && [ -d "$RES_DOCS" ]; then
  export NET_HUB_DOCS="$RES_DOCS"
fi
exec "$SELF_DIR/NetworkToolsHub-bin" "$@"
EOF
chmod +x "$MACOS_DIR/NetworkToolsHub"

cat > "$APP_DIR/Contents/Info.plist" <<'EOF'
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
  <key>CFBundleDevelopmentRegion</key>
  <string>en</string>
  <key>CFBundleDisplayName</key>
  <string>Network Tools Hub</string>
  <key>CFBundleExecutable</key>
  <string>NetworkToolsHub</string>
  <key>CFBundleIconFile</key>
  <string>AppIcon</string>
  <key>CFBundleIconName</key>
  <string>AppIcon</string>
  <key>CFBundleIdentifier</key>
  <string>com.gioguarin.network-tools-hub-blood</string>
  <key>CFBundleInfoDictionaryVersion</key>
  <string>6.0</string>
  <key>CFBundleName</key>
  <string>NetworkTools Hub</string>
  <key>CFBundlePackageType</key>
  <string>APPL</string>
  <key>CFBundleShortVersionString</key>
  <string>0.3.4</string>
  <key>CFBundleVersion</key>
  <string>7</string>
  <key>LSMinimumSystemVersion</key>
  <string>15.0</string>
  <key>NSHighResolutionCapable</key>
  <true/>
</dict>
</plist>
EOF

touch "$APP_DIR"
echo "Built macOS desktop bundle: $APP_DIR"
echo "Launch with: open \"$APP_DIR\""
