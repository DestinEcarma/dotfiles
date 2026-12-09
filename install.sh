#!/usr/bin/env bash

set -euo pipefail

die() {
    echo "Error: $*" >&2; exit 1
}

ASSUME_YES=0
[[ "${1:-}" == "-y" || "${1:-}" == "--yes" ]] && ASSUME_YES=1

# ------------------------------
# Check environment
# ------------------------------

command -v pacman &>/dev/null || die "This installer requires an Arch-based system (pacman)."
((EUID != 0)) || die "Run as a normal user, not root. sudo will be used when needed."
command -v sudo &>/dev/null || die "sudo is required."

# ------------------------------
# Packages
# ------------------------------

PACKAGES=(
    # Shell & CLI tools
    zsh git fzf bat eza ripgrep zoxide file chafa glow
    man-db tldr neovim tmux fastfetch cliphist libqalculate inotify-tools

    # Audio / media
    playerctl wireplumber cava ffmpeg mpvpaper

    # Fonts
    inter-font ttf-cascadia-code-nerd ttf-material-symbols-variable

    # Desktop
    kitty hyprland hyprpicker hyprshutdown hyprshot
    quickshell matugen nautilus awww
)

# ------------------------------
# Sync and verify availability
# ------------------------------

echo "==> Syncing package databases..."
sudo pacman -Sy

missing=()
for pkg in "${PACKAGES[@]}"; do
    pacman -Si "$pkg" &>/dev/null || missing+=("$pkg")
done

if ((${#missing[@]})); then
    echo "These packages were not found in the enabled repos:" >&2
    printf '  - %s\n' "${missing[@]}" >&2
    echo "They may be AUR-only or misspelled. Install them with an AUR helper, or remove them from the list." >&2
    exit 1
fi

# ------------------------------
# Install
# ------------------------------

echo "==> Upgrading system and installing packages..."
pacman_args=(-Syu --needed)
((ASSUME_YES)) && pacman_args+=(--noconfirm)
sudo pacman "${pacman_args[@]}" "${PACKAGES[@]}"

# ------------------------------
# Set default shell
# ------------------------------

zsh_path="$(command -v zsh)"
current_shell="$(getent passwd "$USER" | cut -d: -f7)"

if [[ "$current_shell" != "$zsh_path" ]]; then
    echo "==> Setting Zsh as default shell for $USER..."
    if grep -qx "$zsh_path" /etc/shells; then
        chsh -s "$zsh_path"
    else
        echo "Warning: $zsh_path is not listed in /etc/shells. Skipping chsh." >&2
    fi
fi

echo "================================"
echo " Installation complete!"
echo " Log out and back in for the shell change to take effect."
echo "================================"
