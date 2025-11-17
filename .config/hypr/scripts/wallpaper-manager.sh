#!/bin/bash

# Wallpaper Change Script with Theme Update
# Changes wallpaper and automatically updates themes

set -euo pipefail

WALLPAPER_DIR="$HOME/.local/share/wallpapers"
SCRIPT_DIR="$HOME/.config/hypr/scripts"

# Colors for output
GREEN='\033[0;32m'
BLUE='\033[0;34m'
YELLOW='\033[1;33m'
NC='\033[0m'

print_status() {
    echo -e "${BLUE}[WALLPAPER]${NC} $1"
}

print_success() {
    echo -e "${GREEN}[SUCCESS]${NC} $1"
}

print_warning() {
    echo -e "${YELLOW}[WARNING]${NC} $1"
}

# List available wallpapers
list_wallpapers() {
    print_status "Available wallpapers:"
    local i=1
    find "$WALLPAPER_DIR" -type f \( -name "*.jpg" -o -name "*.png" -o -name "*.jpeg" \) | while read -r wallpaper; do
        echo "  $i) $(basename "$wallpaper")"
        ((i++))
    done
}

# Get current wallpaper
get_current_wallpaper() {
    hyprctl hyprpaper listactive 2>/dev/null | grep -oP '/[^/]+\.jpg|/[^/]+\.png|/[^/]+\.jpeg' | head -1
}

# Set wallpaper and update theme
set_wallpaper() {
    local wallpaper_path="$1"
    
    if [[ ! -f "$wallpaper_path" ]]; then
        print_warning "Wallpaper not found: $wallpaper_path"
        return 1
    fi
    
    print_status "Setting wallpaper: $(basename "$wallpaper_path")"
    
    # Preload wallpaper
    hyprctl hyprpaper preload "$wallpaper_path"
    
    # Set wallpaper for all monitors
    hyprctl hyprpaper wallpaper "all,$wallpaper_path"
    
    print_success "Wallpaper set successfully"

    # Generate blurred wallpaper for hyprlock
    print_status "Generating blurred wallpaper for lock screen..."
    "$SCRIPT_DIR/generate-blurred-wallpaper.sh"

    # Update theme
    print_status "Updating theme to match new wallpaper..."
    "$SCRIPT_DIR/dynamic-theme.sh"
}

# Next wallpaper
next_wallpaper() {
    local current_wallpaper
    current_wallpaper=$(get_current_wallpaper)
    
    local next_wallpaper
    next_wallpaper=$(find "$WALLPAPER_DIR" -type f \( -name "*.jpg" -o -name "*.png" -o -name "*.jpeg" \) | grep -A1 "$current_wallpaper" | tail -1)
    
    if [[ -z "$next_wallpaper" ]]; then
        # Get first wallpaper if we're at the end
        next_wallpaper=$(find "$WALLPAPER_DIR" -type f \( -name "*.jpg" -o -name "*.png" -o -name "*.jpeg" \) | head -1)
    fi
    
    set_wallpaper "$next_wallpaper"
}

# Previous wallpaper
prev_wallpaper() {
    local current_wallpaper
    current_wallpaper=$(get_current_wallpaper)
    
    local prev_wallpaper
    prev_wallpaper=$(find "$WALLPAPER_DIR" -type f \( -name "*.jpg" -o -name "*.png" -o -name "*.jpeg" \) | grep -B1 "$current_wallpaper" | head -1)
    
    if [[ -z "$prev_wallpaper" ]]; then
        # Get last wallpaper if we're at the beginning
        prev_wallpaper=$(find "$WALLPAPER_DIR" -type f \( -name "*.jpg" -o -name "*.png" -o -name "*.jpeg" \) | tail -1)
    fi
    
    set_wallpaper "$prev_wallpaper"
}

# Random wallpaper
random_wallpaper() {
    local wallpapers
    readarray -t wallpapers < <(find "$WALLPAPER_DIR" -type f \( -name "*.jpg" -o -name "*.png" -o -name "*.jpeg" \))
    
    if [[ ${#wallpapers[@]} -eq 0 ]]; then
        print_warning "No wallpapers found in $WALLPAPER_DIR"
        return 1
    fi
    
    local random_index=$((RANDOM % ${#wallpapers[@]}))
    set_wallpaper "${wallpapers[$random_index]}"
}

# Show usage
usage() {
    echo "Usage: $0 [COMMAND] [wallpaper]"
    echo ""
    echo "Commands:"
    echo "  list                    List available wallpapers"
    echo "  current                 Show current wallpaper"
    echo "  set <wallpaper>         Set specific wallpaper"
    echo "  next                    Switch to next wallpaper"
    echo "  prev                    Switch to previous wallpaper"
    echo "  random                  Set random wallpaper"
    echo "  update-theme            Update theme for current wallpaper"
    echo ""
    echo "Examples:"
    echo "  $0 list"
    echo "  $0 set /path/to/wallpaper.jpg"
    echo "  $0 next"
    echo "  $0 random"
}

# Main function
main() {
    case "${1:-}" in
        "list")
            list_wallpapers
            ;;
        "current")
            get_current_wallpaper
            ;;
        "set")
            if [[ -z "${2:-}" ]]; then
                echo "Error: Please specify a wallpaper path"
                usage
                exit 1
            fi
            set_wallpaper "$2"
            ;;
        "next")
            next_wallpaper
            ;;
        "prev")
            prev_wallpaper
            ;;
        "random")
            random_wallpaper
            ;;
        "update-theme")
            "$SCRIPT_DIR/dynamic-theme.sh"
            ;;
        *)
            usage
            exit 1
            ;;
    esac
}

main "$@"