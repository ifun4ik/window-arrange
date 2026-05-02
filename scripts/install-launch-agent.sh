#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
BIN_DIR="$HOME/.local/bin"
CONFIG_DIR="$HOME/.config/window-arrange"
AGENT_DIR="$HOME/Library/LaunchAgents"
BIN_PATH="$BIN_DIR/window-arrange"
CONFIG_PATH="$CONFIG_DIR/layouts.json"
PLIST_PATH="$AGENT_DIR/com.local.window-arrange.plist"

cd "$ROOT_DIR"
swift build -c release

mkdir -p "$BIN_DIR" "$CONFIG_DIR" "$AGENT_DIR"
install -m 0755 ".build/release/window-arrange" "$BIN_PATH"

if [[ ! -f "$CONFIG_PATH" ]]; then
  cp "$ROOT_DIR/examples/layouts.json" "$CONFIG_PATH"
fi

cat > "$PLIST_PATH" <<PLIST
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN"
  "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
  <key>Label</key>
  <string>com.local.window-arrange</string>
  <key>ProgramArguments</key>
  <array>
    <string>$BIN_PATH</string>
    <string>watch</string>
    <string>--config</string>
    <string>$CONFIG_PATH</string>
  </array>
  <key>RunAtLoad</key>
  <true/>
  <key>KeepAlive</key>
  <true/>
  <key>StandardOutPath</key>
  <string>/tmp/window-arrange.log</string>
  <key>StandardErrorPath</key>
  <string>/tmp/window-arrange.err</string>
</dict>
</plist>
PLIST

launchctl bootout "gui/$(id -u)" "$PLIST_PATH" >/dev/null 2>&1 || true
launchctl bootstrap "gui/$(id -u)" "$PLIST_PATH"
launchctl enable "gui/$(id -u)/com.local.window-arrange"

echo "Installed $BIN_PATH"
echo "Config: $CONFIG_PATH"
echo "LaunchAgent: $PLIST_PATH"
echo "Now grant Accessibility permission to window-arrange when macOS asks."
