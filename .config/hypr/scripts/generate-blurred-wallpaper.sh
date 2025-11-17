#!/bin/bash

# Script to generate blurred wallpaper for hyprlock
# Based on LierB's wallpaper.sh

set -euo pipefail

# Configuration
WALLPAPER_DIR="$HOME/.local/share/wallpapers"
BLURRED_WALLPAPER="$HOME/.local/share/wallpapers/current_wallpaper_blurred.png"

# Colors for output
GREEN='\033[0;32m'
BLUE='\033[0;34m'
NC='\033[0m'

print_status() {
    echo -e "${BLUE}[BLUR]${NC} $1"
}

print_success() {
    echo -e "${GREEN}[SUCCESS]${NC} $1"
}

# Get current wallpaper path
get_current_wallpaper() {
    # From hyprpaper
    hyprctl hyprpaper listactive 2>/dev/null | grep -oP '/home/[^ ]+' | head -1
}

# Generate blurred wallpaper
generate_blurred_wallpaper() {
    local wallpaper="$1"

    if [[ ! -f "$wallpaper" ]]; then
        echo "Wallpaper not found: $wallpaper"
        return 1
    fi

    print_status "Generating blurred wallpaper from: $(basename "$wallpaper")"

    # Resize to 1920x1080 and blur (same as LierB's config)
    magick "$wallpaper" -resize 1920x1080^ -gravity center -extent 1920x1080 -blur 50x30 "$BLURRED_WALLPAPER"

    print_success "Blurred wallpaper generated at: $BLURRED_WALLPAPER"
}

main() {
    local current_wallpaper
    current_wallpaper=$(get_current_wallpaper)

    if [[ -z "$current_wallpaper" ]]; then
        echo "Could not detect current wallpaper"
        exit 1
    fi

    generate_blurred_wallpaper "$current_wallpaper"
}

main "$@"