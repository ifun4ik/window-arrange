#!/usr/bin/env bash

# @raycast.schemaVersion 1
# @raycast.title Arrange Windows
# @raycast.mode compact
# @raycast.packageName Window Arrange
# @raycast.description Scale your current wide/narrow window layout onto the active display setup.

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_DIR="$(cd "$SCRIPT_DIR/.." && pwd)"

if [[ -x "$HOME/.local/bin/window-arrange" ]]; then
  BIN="$HOME/.local/bin/window-arrange"
elif [[ -x "$PROJECT_DIR/.build/release/window-arrange" ]]; then
  BIN="$PROJECT_DIR/.build/release/window-arrange"
elif [[ -x "$PROJECT_DIR/.build/debug/window-arrange" ]]; then
  BIN="$PROJECT_DIR/.build/debug/window-arrange"
else
  echo "Build first: cd \"$PROJECT_DIR\" && swift build -c release"
  exit 1
fi

CONFIG_ARGS=()
if [[ -f "$HOME/.config/window-arrange/layouts.json" ]]; then
  CONFIG_ARGS=(--config "$HOME/.config/window-arrange/layouts.json")
fi

"$BIN" apply "${CONFIG_ARGS[@]}"
echo "Arranged windows"
