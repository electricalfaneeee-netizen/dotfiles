#!/usr/bin/env bash
set -euo pipefail

if [[ $EUID -eq 0 ]]; then
    echo "Error: Do not run this script as root or with sudo. Run as your normal user."
    exit 1
fi

DOTFILES_DIR="$HOME/.dotfiles"

PACKAGES=(
    # Core Wayland & Hyprland
    "hyprland"
    "uwsm"
    "xdg-desktop-portal-hyprland"
    "xdg-user-dirs"
    "polkit"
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

    # Hardware & System Utilities
    "pipewire"
    "pipewire-pulse"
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
    "fastfetch"
    "btop"
    "yazi"
    "ffmpeg"
    "7zip"
    "fd"
    "ripgrep"
    "resvg"
    "libnewt"

    # Fonts
    "fontconfig"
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
    echo ":: Creating user directories and linking dotfiles..."
    xdg-user-dirs-update
    mkdir -p "$HOME/.config"

    local links=(
        "wallpapers"
        "nvim"
        "hypr"
        "quickshell"
        "mako"
        "kitty"
        "rofi"
        "matugen"
        "starship.toml"
    )

    for item in "${links[@]}"; do
        if [[ -e "$DOTFILES_DIR/$item" ]]; then
            ln -sfn "$DOTFILES_DIR/$item" "$HOME/.config/$item"
        fi
    done

    if [[ -f "$DOTFILES_DIR/.bashrc" ]]; then
        ln -sfn "$DOTFILES_DIR/.bashrc" "$HOME/.bashrc"
    fi
}

setup_greetd() {
    local src_dir="$DOTFILES_DIR/greetd"
    local dest_dir="/etc/greetd"

    if [[ ! -d "$src_dir" || ! -f "$src_dir/config.toml" ]]; then
        echo ":: Warning: $src_dir/config.toml not found, skipping greetd setup."
        return 0
    fi

    echo ":: Linking /etc/greetd to $src_dir..."
    # Ensure root and greeter can traverse into ~/.dotfiles/greetd
    chmod 755 "$HOME" "$DOTFILES_DIR" "$src_dir"
    chmod 644 "$src_dir/config.toml"

    # Remove existing real directory or old symlink so ln -sfn never nests
    if [[ -e "$dest_dir" || -L "$dest_dir" ]]; then
        sudo rm -rf "$dest_dir"
    fi

    sudo ln -sfn "$src_dir" "$dest_dir"

    if [[ ! -r "$dest_dir/config.toml" ]]; then
        echo "Error: /etc/greetd/config.toml is unreadable after linking." >&2
        exit 1
    fi

    echo ":: Enabling greetd service..."
    sudo systemctl enable greetd.service
}

init_system() {
    echo ":: Enabling core services..."
    sudo systemctl enable --now NetworkManager bluetooth 2>/dev/null || true

    sudo usermod -aG video "$USER" || true

    echo ":: Starting awww daemon"
    awww-daemon &
    sleep 0.5

    # Generate initial matugen files directly from $DOTFILES_DIR/wallpapers
    FIRST_WALL=$(find "$DOTFILES_DIR/wallpapers" -maxdepth 2 -type f \( -iname '*.jpg' -o -iname '*.jpeg' -o -iname '*.png' -o -iname '*.webp' \) | sort | head -n1)
    if [ -n "${FIRST_WALL:-}" ] && command -v matugen &>/dev/null; then
        echo ":: Generating initial Material You palette from $FIRST_WALL..."
        matugen image "$FIRST_WALL" -t scheme-smart --source-color-index 0
	awww img "$FIRST_WALL" --transition-type wipe --transition-angle 30 --transition-duration 1.2 --transition-fps 60
    fi
}

install_packages
link_configs
setup_greetd
init_system

echo ":: Done! Reboot recommended."

