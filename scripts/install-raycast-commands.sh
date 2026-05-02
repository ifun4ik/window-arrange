#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
BIN_DIR="$HOME/.local/bin"
CONFIG_DIR="$HOME/.config/window-arrange"
RAYCAST_DIR="$HOME/.local/share/raycast-script-commands/window-arrange"

cd "$ROOT_DIR"
swift build -c release

mkdir -p "$BIN_DIR" "$CONFIG_DIR" "$RAYCAST_DIR"
install -m 0755 ".build/release/window-arrange" "$BIN_DIR/window-arrange"

if [[ ! -f "$CONFIG_DIR/layouts.json" ]]; then
  cp "$ROOT_DIR/examples/layouts.json" "$CONFIG_DIR/layouts.json"
fi

install -m 0755 "$ROOT_DIR/raycast/arrange-windows.sh" "$RAYCAST_DIR/arrange-windows.sh"
install -m 0755 "$ROOT_DIR/raycast/preview-window-layout.sh" "$RAYCAST_DIR/preview-window-layout.sh"

echo "Installed Raycast commands to:"
echo "$RAYCAST_DIR"
echo ""
echo "In Raycast, add that folder under Extensions > Script Commands > Add Directories."
