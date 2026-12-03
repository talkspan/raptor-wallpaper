#!/bin/zsh
# Builds Raptor Wallpaper into ~/Applications and starts it.
#   ./install.sh            build, install and launch
#   ./install.sh --login    also start it automatically at login
#   ./install.sh --uninstall
set -e
cd "${0:A:h}"
APP="$HOME/Applications/Raptor Wallpaper.app"
AGENT="$HOME/Library/LaunchAgents/io.github.talkspan.raptorwallpaper.plist"

if [[ "$1" == "--uninstall" ]]; then
  launchctl bootout "gui/$(id -u)" "$AGENT" 2>/dev/null || true
  pkill -x RaptorWallpaper 2>/dev/null || true
  rm -rf "$APP" "$AGENT"
  echo "Removed Raptor Wallpaper."; exit 0
fi

command -v swiftc >/dev/null || { echo "swiftc not found: install the Xcode Command Line Tools (xcode-select --install)"; exit 1; }
mkdir -p "$APP/Contents/MacOS" "$APP/Contents/Resources"
swiftc -O -o "$APP/Contents/MacOS/RaptorWallpaper" app/main.swift -framework AppKit -framework WebKit -framework IOKit
cp index.html "$APP/Contents/Resources/index.html"
cat > "$APP/Contents/Info.plist" <<EOF
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0"><dict>
  <key>CFBundleIdentifier</key><string>io.github.talkspan.raptorwallpaper</string>
  <key>CFBundleName</key><string>Raptor Wallpaper</string>
  <key>CFBundleExecutable</key><string>RaptorWallpaper</string>
  <key>CFBundlePackageType</key><string>APPL</string>
  <key>CFBundleShortVersionString</key><string>1.0</string>
  <key>LSMinimumSystemVersion</key><string>13.0</string>
  <key>LSUIElement</key><true/>
</dict></plist>
EOF
codesign --force -s - "$APP"

if [[ "$1" == "--login" ]]; then
  mkdir -p "${AGENT:h}"
  cat > "$AGENT" <<EOF
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0"><dict>
  <key>Label</key><string>io.github.talkspan.raptorwallpaper</string>
  <key>ProgramArguments</key><array><string>$APP/Contents/MacOS/RaptorWallpaper</string></array>
  <key>RunAtLoad</key><true/>
  <key>KeepAlive</key><dict><key>SuccessfulExit</key><false/></dict>
</dict></plist>
EOF
  launchctl bootout "gui/$(id -u)" "$AGENT" 2>/dev/null || true
  launchctl bootstrap "gui/$(id -u)" "$AGENT"
  echo "Installed; starts at login."
else
  pkill -x RaptorWallpaper 2>/dev/null || true
  open "$APP"
  echo "Installed to $APP and started. Run ./install.sh --login to start it at login."
fi
