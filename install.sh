#!/usr/bin/env bash
set -euo pipefail

DOTFILES_DIR="$HOME/.dotfiles"

PACKAGES=(
    # Core Wayland & Hyprland
    "hyprland"
    "uwsm"
    "xdg-desktop-portal-hyprland"
    "hyprpolkitagent"
    "qt5-wayland"
    "qt6-wayland"

    # Shell, Lockscreen & Wallpaper Engine
    "quickshell"
    "hyprlock"
    "greetd"
    "awww"
    "matugen"
    "rofi"
    "mako"
    "copyq"

    # Hardware & System Utilities (Sliders, Toggles, OSD)
    "pipewire"
    "wireplumber"
    "brightnessctl"
    "networkmanager"
    "bluez"
    "bluez-utils"
    "jq"
    "imagemagick"

    # Terminal, Editor & CLI
    "kitty"
    "neovim"
    "starship"
    "btop"
    "yazi"
    "ffmpeg"
    "7zip"
    "fd"
    "ripgrep"
    "resvg"
    "libnewt"

    # Fonts
    "noto-fonts"
    "noto-fonts-emoji"
    "inter-font"
    "ttf-nerd-fonts-symbols"
    "ttc-iosevka-ss14"
)

install_packages() {
    echo ":: Updating system and installing packages..."
    sudo pacman -Syu --needed --noconfirm "${PACKAGES[@]}"
}

link_configs() {
    echo ":: Linking dotfiles into ~/.config..."
    mkdir -p "$HOME/.config"

    ln -sfn "$DOTFILES_DIR/wallpapers" "$HOME/.config/wallpapers"
    ln -sfn "$DOTFILES_DIR/nvim" "$HOME/.config/nvim"
    ln -sfn "$DOTFILES_DIR/hypr" "$HOME/.config/hypr"
    ln -sfn "$DOTFILES_DIR/quickshell" "$HOME/.config/quickshell"
    ln -sfn "$DOTFILES_DIR/mako" "$HOME/.config/mako"
    ln -sfn "$DOTFILES_DIR/kitty" "$HOME/.config/kitty"
    ln -sfn "$DOTFILES_DIR/rofi" "$HOME/.config/rofi"
    ln -sfn "$DOTFILES_DIR/matugen" "$HOME/.config/matugen"
    ln -sfn "$DOTFILES_DIR/starship.toml" "$HOME/.config/starship.toml"
    ln -sfn "$DOTFILES_DIR/.bashrc" "$HOME/.bashrc"
}

init_theme() {
    echo ":: Enabling core services..."
    sudo systemctl enable --now NetworkManager bluetooth 2>/dev/null || true

    echo ":: Starting awww daemon"
    awww-daemon &
    sleep 0.5

    # Generate initial matugen files directly from $DOTFILES_DIR/wallpapers
    FIRST_WALL=$(find "$DOTFILES_DIR/wallpapers" -maxdepth 2 -type f \( -iname '*.jpg' -o -iname '*.jpeg' -o -iname '*.png' -o -iname '*.webp' \) | sort | head -n1)
    if [ -n "${FIRST_WALL:-}" ] && command -v matugen &>/dev/null; then
        echo ":: Generating initial Material You palette from $FIRST_WALL..."
        matugen image "$FIRST_WALL" -t scheme-smart --source-color-index 0
	awww img "$FIRST_WALL" --transition-type swipe --transition-angle 30 --transition-duration 1.2 --transition-fps 60    fi
}

install_packages
link_configs
init_theme

echo ":: Done! Reboot or start Hyprland via UWSM."

