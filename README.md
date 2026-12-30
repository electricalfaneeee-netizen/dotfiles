<div align="center">

# wow it's a shell
**A dynamic Material You Arch Linux & Hyprland desktop built with Quickshell, `awww`, and `matugen`.**

![Arch Linux](https://shields.io)
![Hyprland](https://shields.io)
![Quickshell](https://shields.io)
![Material You](https://shields.io)

<!-- Drop your showcase screenshots here -->
<!-- ![Desktop Preview](assets/preview-desktop.png) -->

</div>

---

## ✨ Highlights

- **Expanding Architectural Frame (`Quickshell`):** The top bar and right-hand control panel share a continuous, morphing surface geometry—sliding open seamlessly to expand the desktop frame.
- **Live Material You Pipeline (`matugen` + `awww`):** Switching wallpapers triggers smooth shader transitions via `awww` while `matugen` hot-reloads color tokens across **Quickshell**, **Hyprland** (custom `acrylic` blur & gradient borders), **Rofi**, and **`hyprlock`** in real time.
- **Circadian Wallpaper Ring (Dawn • Noon • Dusk):** A radial wallpaper wheel with drag-and-drop scheduling slots (`10h` Dawn, `4h` Noon, `10h` Dusk) plus instant manual override.
- **Resolution-Agnostic (`1080p` & `4K`):** Powered by a custom `Scaling` QML singleton (`QS_SCALE`) and relative layouts so a single branch runs identically on a 1080p laptop and a 4K desktop.
- **Minimalist `hyprlock`:** Frosted acrylic glass card, two-tone typography, live battery badge, and diamond-glyph password feedback.

---

## 🛠️ Stack

| Component | Tool |
| :--- | :--- |
| **Compositor** | Hyprland (Lua configuration + `acrylic` blur shader) |
| **Session Manager** | `uwsm` (systemd-managed Wayland session) |
| **Shell / Bar / OSD** | Quickshell (Qt6 / QML) |
| **Wallpaper Daemon** | `awww` |
| **Dynamic Theming** | `matugen` (`scheme-smart`) |
| **App Launcher** | Rofi (bottom-docked slide-in theme) |
| **Lockscreen** | `hyprlock` |
| **Terminal & Prompt** | Kitty + Starship + Neovim |

---

## 🚀 Installation

1. **Install `uwsm` (if not handled by your base Arch setup):**
   ```bash
   sudo pacman -S uwsm libnewt
   ```

2. **Clone this repository into `~/.dotfiles`:**
   ```bash
   git clone https://github.com/electricalfaneeee-netizen/dotfiles/ ~/.dotfiles
   cd ~/.dotfiles
   ```

3. **Run the automated setup script** (installs Arch packages, symlinks configs, and generates initial `matugen` colors):
   ```bash
   chmod +x install.sh
   ./install.sh
   ```

4. **Launch Hyprland via `uwsm`:**
   * **Display Manager (SDDM, GDM, greetd, etc.):** Select **`Hyprland (uwsm-managed)`** from your session menu.
   * **TTY Auto-Start:** Add the following to your shell profile (`~/.bash_profile` or `~/.zprofile`) to launch automatically on login:
     ```bash
     if uwsm check may-start; then
         exec uwsm start hyprland.desktop
     fi
     ```

5. *(Optional)* **Environment & Multi-Monitor / 4K Scaling:**
   * When using `uwsm`, define session-wide environment variables in `~/.config/uwsm/env` and Hyprland-specific variables (`HYPR*`, `AQ_*`) in `~/.config/uwsm/env-hyprland` instead of inside your Hyprland config.
   * For multi-monitor or 4K setups, create an untracked `~/.config/hypr/local.conf` for monitor rules and scaling:
     ```lua
     -- ~/.config/hypr/local.conf
     hl.config({ env = { "QS_SCALE,1.5" } })
     ```

---

## 📁 Structure

```text
~/.dotfiles/
├── hypr/          # Modular Lua Hyprland config & hyprlock.conf
├── quickshell/    # Modular QML shell (theme/, services/, modules/)
├── matugen/       # Material You templates & config.toml
├── rofi/          # Bottom-docked launcher theme
├── kitty/         # Terminal config
└── wallpapers/    # Default & circadian rotation wallpapers
```
