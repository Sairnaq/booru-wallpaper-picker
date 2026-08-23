# 🌌 Booru Wallpaper Picker (Standalone for Niri, Noctalia & Wayland)

A completely standalone, zero-dependency **Quickshell (QML)** layer-shell overlay designed for **Niri**, **Noctalia**, **Hyprland**, and **Sway**. It lets you search, filter by color, inspect high-res art, and apply wallpapers using your native Wayland wallpaper daemon (`swww`, `hyprpaper`, `swaybg`, `wbg`, `mpvpaper`, or `feh`).

---

## ✨ Key Features

- **🛡️ 100% Standalone**: Zero reliance on Omarchy or custom shell frameworks. Runs anywhere `quickshell` is available.
- **🎨 Noctalia-Inspired Modern Design**: Frosted glass dark theme (`#161922`), rounded cards, smooth transitions, and glowing blue accents.
- **🖥️ Auto Screen-Sensing for Niri & Wayland**:
  - Automatically queries `niri msg -j outputs`, `hyprctl monitors -j`, or `wlr-randr --json`.
  - Automatically filters out vertical/distorted crops and labels matching widescreen aspect ratios (`✨ 16:10 Fit`, `✨ 16:9 Fit`).
- **🎨 Neutral Color Palette Filtering**:
  - Filter with 1-click swatches: **`Green`**, **`Blue`**, **`Purple`**, **`Red`**, **`Yellow`**, **`Pink`**, **`Cyan`**, **`Orange`**, **`Monochrome`**, **`White`**, and **`All`**.
- **🌐 5 Booru Search Engines**:
  - `Konachan`, `yande.re`, `Danbooru`, `Gelbooru`, and `Zerochan` (SFW curated).
- **🔍 Fullscreen Inspection Modal**:
  - Click any card to inspect full high-resolution artwork, resolution details, and artist tags before applying.
  - Navigate between wallpapers using `Left` and `Right` arrow keys directly in preview mode.
- **⚡ Universal Wallpaper Setter Support**:
  - Automatically uses **`swww`** *(smooth wave transitions)*, **`hyprpaper`**, **`swaybg`**, **`wbg`**, **`mpvpaper`**, **`feh`**, or custom script at `~/.config/wallpaper/set.sh`.

---

## ⌨️ Shortcuts & Keybindings

### In Niri (`~/.config/niri/config.kdl`):
```kdl
binds {
    Mod+Grave { spawn "booru-picker"; }
}
```

### In Hyprland (`~/.config/hypr/hyprland.conf`):
```ini
bind = SUPER, grave, exec, booru-picker
```

### In Sway (`~/.config/sway/config`):
```ini
bindsym $mod+grave exec booru-picker
```

---

## 🚀 Quick Install

```bash
git clone https://github.com/Sairnaq/booru-wallpaper-picker.git
cd booru-wallpaper-picker
./install.sh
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
