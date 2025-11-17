#!/bin/bash

# Installation Script for Dynamic Theming System
# Sets up all necessary files and configurations

set -euo pipefail

# Colors for output
GREEN='\033[0;32m'
BLUE='\033[0;34m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
NC='\033[0m'

print_status() {
    echo -e "${BLUE}[INSTALL]${NC} $1"
}

print_success() {
    echo -e "${GREEN}[SUCCESS]${NC} $1"
}

print_warning() {
    echo -e "${YELLOW}[WARNING]${NC} $1"
}

print_error() {
    echo -e "${RED}[ERROR]${NC} $1"
}

# Check if running on Arch Linux
check_system() {
    if [[ ! -f /etc/arch-release ]]; then
        print_error "This script is designed for Arch Linux"
        exit 1
    fi
    
    if ! command -v hyprctl >/dev/null 2>&1; then
        print_error "Hyprland not found. Please install Hyprland first."
        exit 1
    fi
    
    print_success "System requirements met"
}

# Install required packages
install_packages() {
    print_status "Installing required packages..."
    
    local packages=(
        "python-pywal"
        "nwg-look"
        "qt5ct"
        "qt6ct"
        "hyprpaper"
        "hyprpicker"
    )
    
    for package in "${packages[@]}"; do
        if ! pacman -Q "$package" >/dev/null 2>&1; then
            print_status "Installing $package..."
            if ! sudo pacman -S "$package" --noconfirm; then
                print_warning "Failed to install $package"
            fi
        else
            print_status "$package already installed"
        fi
    done
    
    print_success "Package installation completed"
}

# Create directory structure
create_directories() {
    print_status "Creating directory structure..."
    
    local directories=(
        "$HOME/.config/hypr/scripts"
        "$HOME/.config/themes/current"
        "$HOME/.config/themes/templates"
        "$HOME/.config/qt5ct"
        "$HOME/.cache/wal"
    )
    
    for dir in "${directories[@]}"; do
        mkdir -p "$dir"
    done
    
    print_success "Directories created"
}

# Make scripts executable
make_executable() {
    print_status "Making scripts executable..."
    
    local script_dir="$HOME/.config/hypr/scripts"
    local scripts=(
        "dynamic-theme.sh"
        "apply-theme.sh"
        "wallpaper-manager.sh"
        "startup-theme.sh"
    )
    
    for script in "${scripts[@]}"; do
        if [[ -f "$script_dir/$script" ]]; then
            chmod +x "$script_dir/$script"
            print_status "Made $script executable"
        else
            print_warning "Script $script not found"
        fi
    done
    
    print_success "Scripts made executable"
}

# Configure Qt5ct
configure_qt5ct() {
    print_status "Configuring qt5ct..."
    
    local qt5ct_config="$HOME/.config/qt5ct/qt5ct.conf"
    
    if [[ ! -f "$qt5ct_config" ]]; then
        cat > "$qt5ct_config" << 'EOF'
[Appearance]
style=Fusion
color_scheme=Custom
custom_palette=true

[Fonts]
general="Inter,11,-1,5,50,0,0,0,0,0"
fixed="JetBrains Mono,10,-1,5,50,0,0,0,0,0"

[Interface]
activate_item_on_single_click=1
dialog_buttons_have_icons=1
mouse_cursor=auto
EOF
        print_success "qt5ct configured"
    else
        print_status "qt5ct already configured"
    fi
}

# Configure GTK settings
configure_gtk() {
    print_status "Configuring GTK settings..."
    
    # Create GTK settings if they don't exist
    local gtk_settings="$HOME/.config/gtk-3.0/settings.ini"
    
    if [[ ! -f "$gtk_settings" ]]; then
        mkdir -p "$(dirname "$gtk_settings")"
        cat > "$gtk_settings" << 'EOF'
[Settings]
gtk-theme-name=Adwaita
gtk-icon-theme-name=Adwaita
gtk-font-name=Inter 11
gtk-cursor-theme-name=Adwaita
gtk-cursor-theme-size=24
gtk-toolbar-style=GTK_TOOLBAR_ICONS
gtk-toolbar-icon-size=GTK_ICON_SIZE_LARGE_TOOLBAR
gtk-button-images=1
gtk-menu-images=1
gtk-enable-event-sounds=1
gtk-enable-input-feedback-sounds=1
gtk-xft-antialias=1
gtk-xft-hinting=1
gtk-xft-hintstyle=hintfull
gtk-xft-rgba=rgb
EOF
        print_success "GTK settings configured"
    else
        print_status "GTK settings already exist"
    fi
}

# Update Hyprland configuration
update_hyprland_config() {
    print_status "Updating Hyprland configuration..."
    
    local hyprland_config="$HOME/.config/hypr/hyprland.conf"
    local backup_config="$HOME/.config/hypr/hyprland.conf.backup"
    
    if [[ -f "$hyprland_config" ]]; then
        # Backup existing config
        cp "$hyprland_config" "$backup_config"
        print_status "Backed up existing configuration"
        
        # Check if our keybinds already exist
        if ! grep -q "wallpaper-manager.sh" "$hyprland_config"; then
            # Add our keybinds to the config
            cat >> "$hyprland_config" << 'EOF'

# Dynamic Theming Keybinds
bind = SUPER, period, exec, ~/.config/hypr/scripts/wallpaper-manager.sh next
bind = SUPER, comma, exec, ~/.config/hypr/scripts/wallpaper-manager.sh prev
bind = SUPER + SHIFT, period, exec, ~/.config/hypr/scripts/wallpaper-manager.sh random
bind = SUPER, W, exec, ~/.config/hypr/scripts/wallpaper-manager.sh update-theme

# Startup theme application
exec-once = ~/.config/hypr/scripts/startup-theme.sh
EOF
            print_success "Hyprland configuration updated"
        else
            print_status "Hyprland keybinds already configured"
        fi
    else
        print_warning "Hyprland config not found at $hyprland_config"
    fi
}

# Install fonts
install_fonts() {
    print_status "Installing fonts..."
    
    local fonts=(
        "inter-font"
        "ttf-jetbrains-mono"
        "noto-fonts"
    )
    
    for font in "${fonts[@]}"; do
        if ! pacman -Q "$font" >/dev/null 2>&1; then
            print_status "Installing $font..."
            if ! sudo pacman -S "$font" --noconfirm; then
                print_warning "Failed to install $font"
            fi
        else
            print_status "$font already installed"
        fi
    done
    
    print_success "Font installation completed"
}

# Create desktop entry for wallpaper manager
create_desktop_entry() {
    print_status "Creating desktop entry..."
    
    local desktop_dir="$HOME/.local/share/applications"
    mkdir -p "$desktop_dir"
    
    cat > "$desktop_dir/wallpaper-manager.desktop" << 'EOF'
[Desktop Entry]
Name=Wallpaper Manager
Comment=Dynamic wallpaper and theme manager for Hyprland
Exec=~/.config/hypr/scripts/wallpaper-manager.sh
Icon=preferences-desktop-wallpaper
Terminal=true
Type=Application
Categories=Settings;DesktopSettings;
EOF
    
    print_success "Desktop entry created"
}

# Test installation
test_installation() {
    print_status "Testing installation..."
    
    local script_dir="$HOME/.config/hypr/scripts"
    local errors=0
    
    # Test if scripts exist and are executable
    local scripts=(
        "dynamic-theme.sh"
        "apply-theme.sh"
        "wallpaper-manager.sh"
        "startup-theme.sh"
    )
    
    for script in "${scripts[@]}"; do
        if [[ -x "$script_dir/$script" ]]; then
            print_status "✓ $script is executable"
        else
            print_error "✗ $script is missing or not executable"
            ((errors++))
        fi
    done
    
    # Test if required commands are available
    local commands=(
        "wal"
        "hyprpaper"
        "qt5ct"
    )
    
    for cmd in "${commands[@]}"; do
        if command -v "$cmd" >/dev/null 2>&1; then
            print_status "✓ $cmd is available"
        else
            print_error "✗ $cmd is not available"
            ((errors++))
        fi
    done
    
    if [[ $errors -eq 0 ]]; then
        print_success "Installation test passed!"
    else
        print_error "Installation test failed with $errors errors"
        return 1
    fi
}

# Show usage instructions
show_usage() {
    print_success "Installation completed successfully!"
    echo ""
    echo "Usage Instructions:"
    echo ""
    echo "Keybinds added to Hyprland:"
    echo "  SUPER + period     : Next wallpaper"
    echo "  SUPER + comma      : Previous wallpaper"
    echo "  SUPER + SHIFT + period : Random wallpaper"
    echo "  SUPER + W           : Update theme for current wallpaper"
    echo ""
    echo "Manual commands:"
    echo "  ~/.config/hypr/scripts/wallpaper-manager.sh list"
    echo "  ~/.config/hypr/scripts/wallpaper-manager.sh next"
    echo "  ~/.config/hypr/scripts/wallpaper-manager.sh random"
    echo "  ~/.config/hypr/scripts/dynamic-theme.sh"
    echo ""
    echo "Configuration files:"
    echo "  ~/.config/themes/current/     : Generated themes"
    echo "  ~/.config/hypr/scripts/      : Theme scripts"
    echo "  ~/.config/qt5ct/qt5ct.conf   : Qt configuration"
    echo ""
    echo "Restart Hyprland or run ~/.config/hypr/scripts/startup-theme.sh to apply initial theme."
}

# Main installation function
main() {
    print_status "Starting dynamic theming installation..."
    
    check_system
    install_packages
    install_fonts
    create_directories
    make_executable
    configure_qt5ct
    configure_gtk
    update_hyprland_config
    create_desktop_entry
    test_installation
    show_usage
    
    print_success "Dynamic theming system installation completed!"
}

# Run installation
main "$@"