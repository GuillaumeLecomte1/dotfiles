#!/bin/bash

# Startup Theme Script
# Runs on Hyprland startup to apply initial theme

set -euo pipefail

SCRIPT_DIR="$HOME/.config/hypr/scripts"

# Colors for output
GREEN='\033[0;32m'
BLUE='\033[0;34m'
NC='\033[0m'

print_status() {
    echo -e "${BLUE}[STARTUP]${NC} $1"
}

print_success() {
    echo -e "${GREEN}[SUCCESS]${NC} $1"
}

# Wait for system to be ready
wait_for_system() {
    print_status "Waiting for system to be ready..."
    
    # Wait for hyprpaper to be available
    local timeout=10
    while [[ $timeout -gt 0 ]]; do
        if hyprctl hyprpaper listactive >/dev/null 2>&1; then
            break
        fi
        sleep 1
        ((timeout--))
    done
    
    if [[ $timeout -eq 0 ]]; then
        echo "Warning: hyprpaper not ready after 10 seconds"
    fi
}

# Apply initial theme
apply_initial_theme() {
    print_status "Applying initial theme..."
    
    # Generate theme from current wallpaper
    if [[ -x "$SCRIPT_DIR/dynamic-theme.sh" ]]; then
        "$SCRIPT_DIR/dynamic-theme.sh"
        print_success "Initial theme applied"
    else
        echo "Warning: dynamic-theme.sh not found or not executable"
    fi
}

# Set environment variables for Qt applications
set_environment() {
    export QT_QPA_PLATFORMTHEME=qt5ct
    export QT_STYLE_OVERRIDE=Fusion
    export GTK_THEME=Adwaita
}

main() {
    print_status "Starting theme initialization..."
    
    wait_for_system
    set_environment
    apply_initial_theme
    
    print_success "Theme initialization completed"
}

main "$@"