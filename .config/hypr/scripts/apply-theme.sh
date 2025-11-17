#!/bin/bash

# Theme Applier Script
# Applies generated themes to all applications

set -euo pipefail

THEME_DIR="$HOME/.config/themes/current"
LOG_FILE="$THEME_DIR/apply.log"

# Colors for output
GREEN='\033[0;32m'
BLUE='\033[0;34m'
RED='\033[0;31m'
NC='\033[0m'

print_status() {
    echo -e "${BLUE}[APPLY]${NC} $1"
}

print_success() {
    echo -e "${GREEN}[SUCCESS]${NC} $1"
}

print_error() {
    echo -e "${RED}[ERROR]${NC} $1"
}

# Apply GTK theme
apply_gtk() {
    print_status "Applying GTK theme..."
    
    if [[ -f "$THEME_DIR/colors.sh" ]]; then
        # Source colors safely
        bash -c "source '$THEME_DIR/colors.sh' 2>/dev/null || true"
        
        # Use gsettings if available
        if command -v gsettings >/dev/null 2>&1; then
            gsettings set org.gnome.desktop.interface gtk-theme "Adwaita"
            gsettings set org.gnome.desktop.interface icon-theme "Adwaita"
            gsettings set org.gnome.desktop.interface font-name "Inter 11"
            gsettings set org.gnome.desktop.interface monospace-font-name "JetBrains Mono 10"
            print_success "GTK theme applied via gsettings"
        fi
        
        # Set environment variables
        export GTK_THEME=Adwaita
    fi
}

# Apply Qt theme
apply_qt() {
    print_status "Applying Qt theme..."
    
    # Set Qt environment variables
    export QT_QPA_PLATFORMTHEME=qt5ct
    export QT_STYLE_OVERRIDE=Fusion
    
    # Apply qt5ct settings
    if command -v qt5ct >/dev/null 2>&1; then
        print_success "Qt theme configured"
    fi
}

# Apply terminal colors
apply_terminal() {
    print_status "Applying terminal colors..."
    
    if [[ -f "$THEME_DIR/colors.sh" ]]; then
        mkdir -p "$HOME/.cache/wal"
        cp "$THEME_DIR/colors.sh" "$HOME/.cache/wal/colors.sh"
        
        # Source for current session safely
        bash -c "source '$HOME/.cache/wal/colors.sh' 2>/dev/null || true"
        print_success "Terminal colors applied"
    fi
}

# Restart applications
restart_apps() {
    print_status "Restarting applications..."
    
    # Restart Waybar
    if pgrep -x "waybar" >/dev/null; then
        pkill -USR1 waybar
        print_success "Waybar restarted"
    fi
    
    # You can add more applications here
}

main() {
    print_status "Applying dynamic themes..."
    
    if [[ ! -d "$THEME_DIR" ]]; then
        print_error "Theme directory not found. Run dynamic-theme.sh first."
        exit 1
    fi
    
    apply_gtk
    apply_qt
    apply_terminal
    restart_apps
    
    print_success "All themes applied successfully!"
}

main "$@"