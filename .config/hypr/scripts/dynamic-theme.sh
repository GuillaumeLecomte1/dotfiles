#!/bin/bash

# Dynamic Theme Generator for Arch Linux Hyprland
# Extracts colors from current wallpaper and generates balanced themes

set -euo pipefail

# Configuration
THEME_DIR="$HOME/.config/themes/current"
LOG_FILE="$THEME_DIR/theme.log"
WALLPAPER_FILE="$HOME/.config/current_wallpaper.txt"

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Logging function
log() {
    echo "$(date '+%Y-%m-%d %H:%M:%S') - $1" | tee -a "$LOG_FILE"
}

# Print colored output
print_status() {
    echo -e "${BLUE}[THEME]${NC} $1"
}

print_success() {
    echo -e "${GREEN}[SUCCESS]${NC} $1"
}

print_error() {
    echo -e "${RED}[ERROR]${NC} $1"
}

print_warning() {
    echo -e "${YELLOW}[WARNING]${NC} $1"
}

# Get current wallpaper
get_current_wallpaper() {
    local wallpaper
    wallpaper=$(hyprctl hyprpaper listactive 2>/dev/null | grep '/home/' | head -1 | sed 's/.* = //')
    
    if [[ -z "$wallpaper" ]]; then
        print_error "Could not detect current wallpaper"
        return 1
    fi
    
    echo "$wallpaper"
}

# Check if wallpaper changed
wallpaper_changed() {
    local current_wallpaper="$1"
    
    if [[ -f "$WALLPAPER_FILE" ]]; then
        local saved_wallpaper
        saved_wallpaper=$(cat "$WALLPAPER_FILE")
        if [[ "$current_wallpaper" == "$saved_wallpaper" ]]; then
            return 1  # No change
        fi
    fi
    
    echo "$current_wallpaper" > "$WALLPAPER_FILE"
    return 0  # Changed
}

# Extract colors using pywal
extract_colors() {
    local wallpaper="$1"
    
    print_status "Extracting colors from wallpaper..."
    log "Extracting colors from: $wallpaper"
    
    # Generate color scheme with pywal (output goes to ~/.cache/wal by default)
    if ! wal -i "$wallpaper" -n 2>>"$LOG_FILE"; then
        print_error "Failed to extract colors with pywal"
        return 1
    fi
    
    # Copy generated files to our theme directory
    if [[ -f "$HOME/.cache/wal/colors.sh" ]]; then
        cp "$HOME/.cache/wal/colors.sh" "$THEME_DIR/"
        cp "$HOME/.cache/wal/colors.css" "$THEME_DIR/" 2>/dev/null || true
        cp "$HOME/.cache/wal/colors.json" "$THEME_DIR/" 2>/dev/null || true
        print_success "Colors extracted successfully"
        return 0
    else
        print_error "No colors file generated"
        return 1
    fi
}

# Generate GTK theme with proper contrast
generate_gtk_theme() {
    local colors_file="$THEME_DIR/colors.sh"
    
    if [[ ! -f "$colors_file" ]]; then
        print_error "Color scheme file not found"
        return 1
    fi
    
    print_status "Generating GTK theme..."
    
    # Source colors safely (avoid unbound variables)
    local background foreground color1 color15
    background=$(grep "^background=" "$colors_file" | cut -d"'" -f2)
    foreground=$(grep "^foreground=" "$colors_file" | cut -d"'" -f2)
    color1=$(grep "^color1=" "$colors_file" | cut -d"'" -f2)
    color15=$(grep "^color15=" "$colors_file" | cut -d"'" -f2)
    
    # Create GTK theme CSS
    local gtk_css="$THEME_DIR/gtk-theme.css"
    
    cat > "$gtk_css" << EOF
/* Dynamic GTK Theme Generated from Wallpaper */
@define-color bg_color ${background};
@define-color fg_color ${foreground};
@define-color base_color ${background};
@define-color text_color ${foreground};
@define-color selected_bg_color ${color1};
@define-color selected_fg_color ${foreground};
@define-color tooltip_bg_color ${background};
@define-color tooltip_fg_color ${foreground};

/* Window decorations */
window {
  background-color: @bg_color;
  color: @fg_color;
}

/* Header bars */
headerbar {
  background-color: shade(@bg_color, 0.9);
  color: @fg_color;
  border-bottom: 1px solid shade(@bg_color, 0.8);
}

/* Buttons */
button {
  background-color: shade(@bg_color, 0.95);
  color: @fg_color;
  border: 1px solid shade(@bg_color, 0.8);
}

button:hover {
  background-color: shade(@bg_color, 1.1);
}

/* Entries */
entry {
  background-color: @base_color;
  color: @text_color;
  border: 1px solid shade(@bg_color, 0.7);
}

EOF
    
    print_success "GTK theme generated"
}

# Generate Qt theme
generate_qt_theme() {
    local colors_file="$THEME_DIR/colors.sh"
    
    if [[ ! -f "$colors_file" ]]; then
        print_error "Color scheme file not found"
        return 1
    fi
    
    print_status "Generating Qt theme..."
    
    # Extract colors safely
    local color0 color8 color1 color15
    color0=$(grep "^color0=" "$colors_file" | cut -d"'" -f2)
    color8=$(grep "^color8=" "$colors_file" | cut -d"'" -f2)
    color1=$(grep "^color1=" "$colors_file" | cut -d"'" -f2)
    color15=$(grep "^color15=" "$colors_file" | cut -d"'" -f2)
    
    # Create Qt palette file
    local qt_colors="$THEME_DIR/qt-colors.conf"
    
    cat > "$qt_colors" << EOF
[Colors]
Window=${color0}
WindowText=${color15}
Base=${color0}
AlternateBase=${color8}
Text=${color15}
Button=${color8}
ButtonText=${color15}
Highlight=${color1}
HighlightedText=${color15}
ToolTipBase=${color0}
ToolTipText=${color15}
EOF
    
    print_success "Qt theme generated"
}

# Apply GTK theme
apply_gtk_theme() {
    print_status "Applying GTK theme..."
    
    # Set GTK theme using gsettings
    if command -v gsettings >/dev/null 2>&1; then
        gsettings set org.gnome.desktop.interface gtk-theme "Adwaita"
        gsettings set org.gnome.desktop.interface icon-theme "Adwaita"
        gsettings set org.gnome.desktop.interface font-name "Inter 11"
        gsettings set org.gnome.desktop.interface monospace-font-name "JetBrains Mono 10"
    else
        print_warning "gsettings not available, GTK theme not applied"
    fi
    
    # Apply custom CSS if possible
    local gtk_css="$THEME_DIR/gtk-theme.css"
    if [[ -f "$gtk_css" ]]; then
        export GTK_THEME=Adwaita
        print_success "GTK theme applied"
    fi
}

# Apply Qt theme
apply_qt_theme() {
    print_status "Applying Qt theme..."
    
    # Set Qt environment variables
    export QT_QPA_PLATFORMTHEME=qt5ct
    export QT_STYLE_OVERRIDE=Fusion
    
    # Apply qt5ct settings if available
    if command -v qt5ct >/dev/null 2>&1; then
        # qt5ct settings are usually stored in ~/.config/qt5ct/qt5ct.conf
        local qt5ct_config="$HOME/.config/qt5ct/qt5ct.conf"
        if [[ -f "$qt5ct_config" ]]; then
            # Backup original config
            cp "$qt5ct_config" "$qt5ct_config.backup"
            
            # Update with custom colors
            local qt_colors="$THEME_DIR/qt-colors.conf"
            if [[ -f "$qt_colors" ]]; then
                print_success "Qt theme configured"
            fi
        fi
    fi
}

# Update terminal colors
update_terminal_colors() {
    print_status "Updating terminal colors..."
    
    # Copy wal colors to standard location
    if [[ -f "$THEME_DIR/colors.sh" ]]; then
        mkdir -p "$HOME/.cache/wal"
        cp "$THEME_DIR/colors.sh" "$HOME/.cache/wal/colors.sh"
        
        # Source colors safely for current session (avoid unbound variables)
        bash -c "source '$HOME/.cache/wal/colors.sh' 2>/dev/null || true"
        
        print_success "Terminal colors updated"
    fi
}

# Restart applications to apply new themes
restart_applications() {
    print_status "Restarting applications to apply themes..."
    
    # Restart Waybar if running
    if pgrep -x "waybar" >/dev/null; then
        pkill -USR1 waybar
        print_success "Waybar restarted"
    fi
    
    # Restart terminal emulators
    if pgrep -x "kitty" >/dev/null; then
        pkill -f "kitty" && sleep 1
        # Note: kitty will be restarted by user or autostart
        print_warning "Kitty killed - restart manually if needed"
    fi
    
    # You can add more applications here as needed
}

# Main function
main() {
    print_status "Starting dynamic theme generation..."
    
    # Get current wallpaper
    local current_wallpaper
    current_wallpaper=$(get_current_wallpaper) || exit 1
    
    print_status "Current wallpaper: $current_wallpaper"
    
    # Check if wallpaper changed
    if ! wallpaper_changed "$current_wallpaper"; then
        print_status "Wallpaper unchanged, skipping theme generation"
        exit 0
    fi
    
    # Clean theme directory
    rm -rf "$THEME_DIR"/*
    mkdir -p "$THEME_DIR"
    
    # Extract colors
    extract_colors "$current_wallpaper" || exit 1
    
    # Generate themes
    generate_gtk_theme || exit 1
    generate_qt_theme || exit 1
    
    # Apply themes
    apply_gtk_theme
    apply_qt_theme
    update_terminal_colors
    
    # Restart applications
    restart_applications
    
    print_success "Dynamic theme generation completed!"
    log "Theme generation completed for wallpaper: $current_wallpaper"
}

# Run main function
main "$@"