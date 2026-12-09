#!/usr/bin/env bash
# Build the video wallpaper player into ~/Applications and start it at login.
# Videos: ~/.wallpapers/day.mp4 and night.mp4 (prepare new ones with ./convert.sh).
set -euo pipefail
cd "$(dirname "$0")"

APP="$HOME/Applications/WallpaperPlayer.app"
LABEL="local.wallpaper-player"
PLIST="$HOME/Library/LaunchAgents/$LABEL.plist"

mkdir -p "$APP/Contents/MacOS" "$HOME/Library/LaunchAgents" "$HOME/.wallpapers"
swiftc -O wallpaper-player.swift -o "$APP/Contents/MacOS/WallpaperPlayer"
cat > "$APP/Contents/Info.plist" <<EOF
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0"><dict>
  <key>CFBundleIdentifier</key><string>$LABEL</string>
  <key>CFBundleName</key><string>WallpaperPlayer</string>
  <key>CFBundleExecutable</key><string>WallpaperPlayer</string>
  <key>CFBundlePackageType</key><string>APPL</string>
  <key>LSUIElement</key><true/>
</dict></plist>
EOF
codesign --force --sign - "$APP" >/dev/null 2>&1 || true

cat > "$PLIST" <<EOF
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0"><dict>
  <key>Label</key><string>$LABEL</string>
  <key>ProgramArguments</key><array><string>$APP/Contents/MacOS/WallpaperPlayer</string></array>
  <key>RunAtLoad</key><true/>
  <key>KeepAlive</key><true/>
  <key>ProcessType</key><string>Interactive</string>
</dict></plist>
EOF

launchctl bootout "gui/$(id -u)/$LABEL" 2>/dev/null || true
launchctl bootstrap "gui/$(id -u)" "$PLIST"
echo "WallpaperPlayer running. Stop: launchctl bootout gui/$(id -u)/$LABEL"
