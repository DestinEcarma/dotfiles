#!/usr/bin/env bash

set -euo pipefail

# ------------------------------
# Configuration
# ------------------------------

ZINIT_HOME="${XDG_DATA_HOME:-$HOME/.local/share}/zinit/zinit.git"
DOTFILES_DIR="$HOME/.dotfiles/zsh"

# ------------------------------
# Check dependencies
# ------------------------------

if ! command -v pacman &>/dev/null; then
    echo "Error: This installer requires Arch Linux (pacman)."
    exit 1
fi

# ------------------------------
# Install official packages
# ------------------------------

echo "==> Installing official packages..."

sudo pacman -S --needed --noconfirm \
  zsh \
    git \
    fzf \
    bat \
    eza \
    ripgrep \
    zoxide \
    coreutils \
    file \
    chafa \
    glow \
    man-db \
    tldr \
    which \
    neovim \
    playerctl \
    wireplumber \
    ttf-cascadia-code-nerd \
    hyprland \
    hyprpicker \
    quickshell \
    hyprshutdown \
    hyprshot \
    nautilus

# ------------------------------
# Install Zinit
# ------------------------------

if [[ ! -d "$ZINIT_HOME" ]]; then
    echo "==> Installing Zinit..."

    mkdir -p "$(dirname "$ZINIT_HOME")"

    git clone https://github.com/zdharma-continuum/zinit.git \
        "$ZINIT_HOME"
else
    echo "==> Zinit is already installed."
fi

# ------------------------------
# Set default shell
# ------------------------------

if [[ "$SHELL" != "$(command -v zsh)" ]]; then
    echo "==> Setting Zsh as default shell..."

    sudo chsh -s "$(command -v zsh)"
fi

# ------------------------------
# Done
# ------------------------------

echo "================================"
echo " Installation complete!"
echo "================================"

