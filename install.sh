#!/usr/bin/env bash

# ╔════════════════════════════════════════════════════════════════════════════╗
# ║                    DOTFILES INSTALLATION SCRIPT                           ║
# ║              Installation automatique des configurations                   ║
# ╚════════════════════════════════════════════════════════════════════════════╝

set -e

# Couleurs pour l'output
readonly RED='\033[0;31m'
readonly GREEN='\033[0;32m'
readonly YELLOW='\033[1;33m'
readonly BLUE='\033[0;34m'
readonly NC='\033[0m'

# Variables
readonly SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
readonly CONFIG_DIR="$HOME/.config"
readonly LOCAL_BIN_DIR="$HOME/.local/bin"

# Fonctions utilitaires
log_info() {
    echo -e "${BLUE}ℹ️  $1${NC}"
}

log_success() {
    echo -e "${GREEN}✅ $1${NC}"
}

log_warning() {
    echo -e "${YELLOW}⚠️  $1${NC}"
}

log_error() {
    echo -e "${RED}❌ $1${NC}"
}

# Créer un backup des fichiers existants
backup_existing_configs() {
    local backup_dir="$HOME/.config/dotfiles-backup-$(date +%Y%m%d-%H%M%S)"

    if [[ -f "$CONFIG_DIR/ghostty/config" ]]; then
        log_warning "Configuration ghostty existante détectée. Création d'une sauvegarde..."
        mkdir -p "$backup_dir/ghostty"
        cp -r "$CONFIG_DIR/ghostty"/* "$backup_dir/ghostty/" 2>/dev/null || true
        log_success "Sauvegarde créée : $backup_dir"
    fi
}

# Installer les fichiers de configuration
install_configs() {
    log_info "Installation des fichiers de configuration..."

    # Ghostty
    if [[ -d "$SCRIPT_DIR/.config/ghostty" ]]; then
        mkdir -p "$CONFIG_DIR/ghostty"
        cp "$SCRIPT_DIR/.config/ghostty/config" "$CONFIG_DIR/ghostty/config"
        log_success "Configuration Ghostty installée"
    fi

    # Waybar (si existant)
    if [[ -d "$SCRIPT_DIR/.config/waybar" ]]; then
        mkdir -p "$CONFIG_DIR/waybar"
        cp -r "$SCRIPT_DIR/.config/waybar"/* "$CONFIG_DIR/waybar/" 2>/dev/null || true
        log_success "Configuration Waybar installée"
    fi

    # Hyprland (si existant)
    if [[ -d "$SCRIPT_DIR/.config/hypr" ]]; then
        mkdir -p "$CONFIG_DIR/hypr"
        cp -r "$SCRIPT_DIR/.config/hypr"/* "$CONFIG_DIR/hypr/" 2>/dev/null || true
        log_success "Configuration Hyprland installée"
    fi
}

# Installer les scripts utilitaires
install_scripts() {
    log_info "Installation des scripts utilitaires..."

    if [[ -d "$SCRIPT_DIR/.local/bin" ]]; then
        mkdir -p "$LOCAL_BIN_DIR"
        cp "$SCRIPT_DIR/.local/bin"/* "$LOCAL_BIN_DIR/" 2>/dev/null || true
        chmod +x "$LOCAL_BIN_DIR"/* 2>/dev/null || true
        log_success "Scripts installés dans $LOCAL_BIN_DIR"
    fi
}

# Vérifier les dépendances
check_dependencies() {
    log_info "Vérification des dépendances..."

    local missing_deps=()

    # Vérifier les applications principales
    for cmd in ghostty git; do
        if ! command -v "$cmd" &> /dev/null; then
            missing_deps+=("$cmd")
        fi
    done

    if [[ ${#missing_deps[@]} -gt 0 ]]; then
        log_warning "Dépendances manquantes: ${missing_deps[*]}"
        log_warning "Installez-les manuellement selon votre distribution"
        echo ""
        echo "Arch Linux / Manjaro:"
        echo "  sudo pacman -S ${missing_deps[*]}"
        echo ""
        echo "Debian / Ubuntu:"
        echo "  sudo apt install ${missing_deps[*]}"
        echo ""
    else
        log_success "Toutes les dépendances sont installées"
    fi
}

# Afficher le menu principal
show_menu() {
    echo ""
    echo -e "${BLUE}╔════════════════════════════════════════════════════╗${NC}"
    echo -e "${BLUE}║          DOTFILES INSTALLATION MENU               ║${NC}"
    echo -e "${BLUE}╚════════════════════════════════════════════════════╝${NC}"
    echo ""
    echo "1) Installation complète (recommandé)"
    echo "2) Installer avec sauvegarde des fichiers existants"
    echo "3) Vérifier les dépendances uniquement"
    echo "4) Quitter"
    echo ""
}

# Afficher la configuration installée
show_installed_config() {
    echo ""
    echo -e "${GREEN}╔════════════════════════════════════════════════════╗${NC}"
    echo -e "${GREEN}║          INSTALLATION TERMINÉE ✅                  ║${NC}"
    echo -e "${GREEN}╚════════════════════════════════════════════════════╝${NC}"
    echo ""
    echo "Configurations installées :"
    echo "  • Ghostty : $CONFIG_DIR/ghostty/config"
    echo ""
    echo "Prochaines étapes :"
    echo "  1. Redémarrez Ghostty pour appliquer les changements"
    echo "  2. Vérifiez les configurations : ~/.config/"
    echo ""
}

# Main
main() {
    echo -e "${BLUE}"
    echo "╔════════════════════════════════════════════════════════════════════════════╗"
    echo "║                    DOTFILES INSTALLATION SCRIPT                           ║"
    echo "║              Installation automatique des configurations                   ║"
    echo "╚════════════════════════════════════════════════════════════════════════════╝"
    echo -e "${NC}"

    check_dependencies

    show_menu
    read -p "Choisissez une option (1-4) : " choice

    case $choice in
        1)
            log_info "Installation complète en cours..."
            install_configs
            install_scripts
            show_installed_config
            ;;
        2)
            log_info "Installation avec sauvegarde..."
            backup_existing_configs
            install_configs
            install_scripts
            show_installed_config
            ;;
        3)
            check_dependencies
            ;;
        4)
            log_info "Annulation de l'installation"
            exit 0
            ;;
        *)
            log_error "Option invalide"
            exit 1
            ;;
    esac
}

# Exécuter le script
main
