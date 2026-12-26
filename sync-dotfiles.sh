#!/usr/bin/env bash

set -euo pipefail

REPO="$HOME/workspace/dotfiles"

echo "======================================"
echo "       ELDERGROVE DOTFILES SYNC"
echo "======================================"

mkdir -p "$REPO"

sync_config() {
    local app="$1"
    local source="$HOME/.config/$app"
    local destination="$REPO/.config/$app"

    if [[ -d "$source" ]]; then
        mkdir -p "$destination"

        rsync -av \
            --exclude='*.bak' \
            --exclude='*.pre-*' \
            --exclude='*.tmp' \
            --exclude='cache/' \
            --exclude='caches/' \
            "$source/" "$destination/"

        echo "[SYNCED] .config/$app"
    else
        echo "[SKIPPED] .config/$app (not found)"
    fi
}

# ======================================
# Desktop and application configurations
# ======================================

APPS=(
    hypr
    waybar
    wezterm
    fuzzel
    nvim
)

for app in "${APPS[@]}"; do
    sync_config "$app"
done

# ======================================
# Wallpapers
# ======================================

if [[ -d "$HOME/Pictures/Wallpapers" ]]; then
    mkdir -p "$REPO/Pictures/Wallpapers"

    rsync -av \
        --include='eldergrove-*' \
        --exclude='*' \
        "$HOME/Pictures/Wallpapers/" \
        "$REPO/Pictures/Wallpapers/"

    echo "[SYNCED] Pictures/Wallpapers"
fi

# ======================================
# Shell configuration
# ======================================

for file in .bashrc .bash_profile .bash_aliases .zshrc .profile; do
    if [[ -f "$HOME/$file" ]]; then
        cp -p "$HOME/$file" "$REPO/$file"
        echo "[SYNCED] $file"
    fi
done

echo
echo "======================================"
echo "          SYNC COMPLETE"
echo "======================================"
echo "Repository: $REPO"
echo
echo "Files currently tracked in snapshot:"
find "$REPO" -type f \
    ! -name 'sync-dotfiles.sh' \
    | sort
