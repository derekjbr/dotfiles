#!/usr/bin/env bash

set -euo pipefail

REPO="$HOME/workspace/dotfiles"
BACKUP="$HOME/.local/share/dotfiles-backup/$(date +%Y%m%d-%H%M%S)"

echo "======================================"
echo "      ELDERGROVE DOTFILES INSTALL"
echo "======================================"

if [[ ! -d "$REPO" ]]; then
    echo "ERROR: Dotfiles repository not found: $REPO"
    exit 1
fi

mkdir -p "$BACKUP"

# ======================================
# Configuration directories
# ======================================

install_config() {
    local app="$1"
    local source="$REPO/.config/$app"
    local destination="$HOME/.config/$app"

    if [[ ! -d "$source" ]]; then
        echo "[SKIPPED] $app (not in repository)"
        return
    fi

    # Back up existing configuration
    if [[ -d "$destination" ]]; then
        mkdir -p "$BACKUP/.config"
        cp -a "$destination" "$BACKUP/.config/"
        echo "[BACKUP] .config/$app"
    fi

    mkdir -p "$destination"

    # Merge repository configuration into destination
    rsync -av "$source/" "$destination/"

    echo "[INSTALLED] .config/$app"
}

APPS=(
    hypr
    waybar
    wezterm
    fuzzel
)

for app in "${APPS[@]}"; do
    install_config "$app"
done

# ======================================
# Wallpapers
# ======================================

if [[ -d "$REPO/Pictures/Wallpapers" ]]; then
    mkdir -p "$HOME/Pictures/Wallpapers"

    if [[ -f "$HOME/Pictures/Wallpapers/eldergrove-forest.jpg" ]]; then
        mkdir -p "$BACKUP/Pictures/Wallpapers"
        cp -a "$HOME/Pictures/Wallpapers/eldergrove-forest.jpg" \
            "$BACKUP/Pictures/Wallpapers/"
    fi

    rsync -av "$REPO/Pictures/Wallpapers/" \
        "$HOME/Pictures/Wallpapers/"

    echo "[INSTALLED] Pictures/Wallpapers"
fi

# ======================================
# Shell configuration
# ======================================

SHELL_FILES=(
    .bashrc
    .bash_profile
    .bash_aliases
    .zshrc
    .profile
)

for file in "${SHELL_FILES[@]}"; do
    if [[ -f "$REPO/$file" ]]; then
        if [[ -f "$HOME/$file" ]]; then
            cp -p "$HOME/$file" "$BACKUP/$file"
            echo "[BACKUP] $file"
        fi

        cp -p "$REPO/$file" "$HOME/$file"
        echo "[INSTALLED] $file"
    fi
done

echo
echo "======================================"
echo "          INSTALL COMPLETE"
echo "======================================"
echo "Repository: $REPO"
echo "Backups:    $BACKUP"
echo
echo "Existing configurations were backed up."
echo "Restart affected applications to apply changes."
