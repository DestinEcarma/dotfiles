#!/usr/bin/env bash

set -euo pipefail

# ------------------------------
# Directories
# ------------------------------

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd -P)"
TARGET_DIR="${DOTFILES_DIR:-$HOME/.dotfiles}"
TARGET_DIR="$(cd "$TARGET_DIR" 2>/dev/null && pwd -P || echo "$TARGET_DIR")"

if [[ "$SCRIPT_DIR" != "$TARGET_DIR" ]]; then
    echo "Script is in $SCRIPT_DIR but expected $TARGET_DIR. Exiting..." >&2
    exit 1
fi

# ------------------------------
# Utilities
# ------------------------------

ASSUME_YES=0
[[ "${1:-}" == "-y" || "${1:-}" == "--yes" ]] && ASSUME_YES=1

TIMESTAMP="$(date +%Y%m%d%H%M%S)"

prompt_yes_no() {
    local prompt="$1" default="${2:-Y}" reply

    if ((ASSUME_YES)); then
        return 0
    fi

    # No terminal available: fall back to the default instead of hanging
    if [[ ! -t 0 ]]; then
        [[ "$default" =~ ^[Yy] ]]
        return
    fi

    local hint="[Y/n]"
    [[ "$default" =~ ^[Nn] ]] && hint="[y/N]"

    while true; do
        read -r -p "$prompt $hint " reply
        reply="${reply:-$default}"
        case "$reply" in
        [Yy] | [Yy][Ee][Ss]) return 0 ;;
        [Nn] | [Nn][Oo]) return 1 ;;
        *) echo "Please answer yes or no." ;;
        esac
    done
}

# link_item <source> <target>
link_item() {
    local src="$1" dest="$2"

    if [[ ! -e "$src" ]]; then
        echo "Source $src not found. Skipping."
        return 0
    fi

    # Already correctly linked: nothing to do
    if [[ -L "$dest" && "$(readlink "$dest")" == "$src" ]]; then
        echo "Already linked: $dest"
        return 0
    fi

    if [[ -e "$dest" || -L "$dest" ]]; then
        if prompt_yes_no "$dest already exists. Back up and replace?"; then
            local backup="$dest.bak.$TIMESTAMP"
            mv "$dest" "$backup"
            echo "Backed up to $backup"
        else
            echo "Skipping $dest"
            return 0
        fi
    fi

    mkdir -p "$(dirname "$dest")"
    ln -sfn "$src" "$dest"
    echo "Linked $dest -> $src"
}

# ------------------------------
# Symlink
# ------------------------------

# .zshrc
echo "==> Symlinking .zshrc file to $HOME"
link_item "$SCRIPT_DIR/zsh/.zshrc" "$HOME/.zshrc"

# config/* -> ~/.config/*
CONFIG_SRC="$SCRIPT_DIR/config"
IGNORE_LIST=(".gitignore" "README.md")

is_ignored() {
    local name="$1" ignored
    for ignored in "${IGNORE_LIST[@]}"; do
        [[ "$name" == "$ignored" ]] && return 0
    done
    return 1
}

if [[ -d "$CONFIG_SRC" ]]; then
    echo "==> Symlinking contents of $CONFIG_SRC into $HOME/.config"
    mkdir -p "$HOME/.config"

    shopt -s nullglob dotglob
    for item in "$CONFIG_SRC"/*; do
        base="$(basename "$item")"

        if is_ignored "$base"; then
            continue
        fi

        link_item "$item" "$HOME/.config/$base"
    done
    shopt -u nullglob dotglob
else
    echo "Config directory not found at $CONFIG_SRC. Nothing to symlink."
fi

echo "================================"
echo " Bootstrap complete!"
echo "================================"
