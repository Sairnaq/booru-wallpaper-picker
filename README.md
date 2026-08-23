# 🌌 Booru Wallpaper Picker (CachyOS, Niri & Noctalia)

A high-performance, standalone **Quickshell (QML)** layer-shell overlay designed specifically for **CachyOS**, **Niri**, **Noctalia**, and **Wayland**. It allows you to search, filter by color, inspect high-res anime & fantasy art, and apply wallpapers with smooth transitions via **`swww`** (or `hyprpaper`/`swaybg`).

---

## ✨ Features Tailored for CachyOS + Niri

- **⚡ CachyOS Optimized**:
  - Auto-initializes **`swww-daemon`** with hardware-accelerated animated transitions.
  - Automatically triggers **`matugen`** or **`wallust`** color generation if installed on your system.
- **🖥️ Native Niri IPC**:
  - Queries **`niri msg -j outputs`** to auto-sense display resolution (e.g. `16:10`, `16:9`, `21:9`) and prioritize widescreen wallpapers.
- **🎨 Noctalia-Inspired Design**:
  - Frosted glass dark theme (`#161922`), rounded cards, smooth transitions, and glowing Noctalia blue accents.
- **🎨 10-Color Palette Swatches**:
  - Filter with 1-click swatches: `Green`, `Blue`, `Purple`, `Red`, `Yellow`, `Pink`, `Cyan`, `Orange`, `Monochrome`, `White`, and `All`.
- **🔍 Fullscreen Inspection Lightbox**:
  - Inspect artwork in high resolution, view author credits, and navigate with `Left`/`Right` arrow keys before saving.
- **🏷️ Multi-Tag Search**:
  - Search using comma separation (e.g. `landscape, night sky, castle`) with live autocomplete suggestions.
- **🌐 5 Booru Engines**:
  - `Konachan`, `yande.re`, `Danbooru`, `Gelbooru`, and `Zerochan` (SFW curated).

---

## 📦 Dependencies (CachyOS / Arch)

```bash
# Install Quickshell and swww via pacman / paru
sudo pacman -S swww
paru -S quickshell-git
```

---

## 🚀 Quick Install

```bash
git clone https://github.com/Sairnaq/booru-wallpaper-picker.git
cd booru-wallpaper-picker
./install.sh
```

---

## ⌨️ Shortcuts & Keybindings

| Shortcut | Description |
| :--- | :--- |
| **`Super + \``** *(Backtick / Tilde `~` key, below `Esc` and left of `1`)* | Open / toggle Booru Wallpaper Browser |

### In Niri (`~/.config/niri/config.kdl`):
```kdl
binds {
    // Mod + Backtick / Tilde (the key below Esc, left of 1)
    Mod+Grave { spawn "booru-picker"; }
}
```

### In Hyprland (`~/.config/hypr/hyprland.conf`):
```ini
# Super + Backtick / Tilde
bind = SUPER, grave, exec, booru-picker
```

### In Sway (`~/.config/sway/config`):
```ini
# Super + Backtick / Tilde
bindsym $mod+grave exec booru-picker
```

---

## 🕹️ Controls inside Overlay

- **`Type text`** : Filter by tags (separate multiple tags with commas `,`).
- **`Click swatch`** : Filter by color palette.
- **`Click card`** : Open high-resolution preview & inspector.
- **`Left / Right Arrows`** : Cycle through images while in preview mode.
- **`Enter`** : Apply wallpaper immediately to desktop.
- **`PageUp / PageDown`** : Navigate pages.
- **`Escape`** : Close preview / dismiss overlay.

---

## 📄 License

MIT License.
