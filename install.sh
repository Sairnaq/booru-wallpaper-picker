#!/usr/bin/env bash
# ==============================================================================
# Standalone Installer for Booru Wallpaper Picker (Niri & Noctalia)
# ==============================================================================

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
TARGET_DIR="$HOME/.local/share/booru-wallpaper-picker"
BIN_DIR="$HOME/.local/bin"
WALLPAPER_DIR="$HOME/Pictures/Wallpapers/Booru"

echo "💠 Installing Standalone Booru Wallpaper Picker (Niri / Noctalia / Wayland)..."

mkdir -p "$TARGET_DIR" "$BIN_DIR" "$WALLPAPER_DIR"

echo "📦 Copying files to $TARGET_DIR..."
cp "$SCRIPT_DIR/shell.qml" "$TARGET_DIR/"
cp "$SCRIPT_DIR/booru-manager" "$TARGET_DIR/"
chmod +x "$TARGET_DIR/booru-manager"

echo "🚀 Installing CLI launcher at $BIN_DIR/booru-picker..."
cp "$SCRIPT_DIR/booru-picker" "$BIN_DIR/"
chmod +x "$BIN_DIR/booru-picker"

echo ""
echo "✨ Installation Successful!"
echo ""
echo "👉 Launch with: booru-picker"
echo ""
echo "🛠️ To bind in Niri (~/.config/niri/config.kdl):"
echo "   binds {"
echo "       Mod+Grave { spawn \"booru-picker\"; }"
echo "   }"
echo ""
echo "🛠️ To bind in Hyprland (~/.config/hypr/hyprland.conf):"
echo "   bind = SUPER, grave, exec, booru-picker"
echo ""
