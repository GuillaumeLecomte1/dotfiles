# 🎨 Dotfiles - Configuration Système Élégante

Configuration système complète et prête à être installée sur n'importe quel ordinateur. Ce dépôt contient des configurations optimisées pour **productivité** et **style**.

## 📋 Contenu

- **Ghostty** : Terminal moderne avec thème Dracula violet amélioré
- **Waybar** : Barre d'état élégante (Hyprland)
- **Hyprland** : Configuration du gestionnaire de fenêtres
- **Scripts utilitaires** : Outils pratiques pour automatiser les tâches

## 🚀 Installation rapide

### Option 1 : Installation guidée (recommandée)

```bash
# Cloner le dépôt
git clone https://github.com/yourusername/dotfiles.git
cd dotfiles

# Lancer le script d'installation
./install.sh
```

Le script vous proposera plusieurs options :
1. **Installation complète** - Installe tout
2. **Installation avec sauvegarde** - Sauvegarde les fichiers existants avant installation
3. **Vérifier les dépendances** - Vérifie ce qui doit être installé
4. **Quitter**

### Option 2 : Installation manuelle

```bash
# Ghostty
mkdir -p ~/.config/ghostty
cp .config/ghostty/config ~/.config/ghostty/config

# Waybar (si utilisé)
mkdir -p ~/.config/waybar
cp -r .config/waybar/* ~/.config/waybar/

# Hyprland (si utilisé)
mkdir -p ~/.config/hypr
cp -r .config/hypr/* ~/.config/hypr/

# Scripts
mkdir -p ~/.local/bin
cp .local/bin/* ~/.local/bin/
chmod +x ~/.local/bin/*
```

## 📦 Dépendances

### Obligatoires
- `ghostty` - Terminal moderne
- `git` - Pour le contrôle de version

### Optionnels
- `waybar` - Barre d'état (pour Hyprland)
- `hyprland` - Gestionnaire de fenêtres (Wayland)

### Installation des dépendances

**Arch Linux / Manjaro :**
```bash
sudo pacman -S ghostty hyprland waybar
```

**Debian / Ubuntu :**
```bash
sudo apt install ghostty hyprland waybar
```

**Fedora :**
```bash
sudo dnf install ghostty hyprland waybar
```

## ⚙️ Configuration

### Ghostty

La configuration Ghostty inclut :

#### Apparence
- **Police** : JetBrains Mono avec variantes OpenType
- **Thème** : Dracula violet amélioré
- **Curseur** : Block style avec clignotement
- **Padding** : Espacement optimal pour confort visuel

#### Productivité
- **Copie intelligente** : Copie automatique à la sélection
- **Historique** : 50 000 lignes de scrollback
- **Onglets** : Navigation par raccourcis clavier
- **Splits** : Division de fenêtre avec Super+D

#### Raccourcis clavier
| Raccourci | Action |
|-----------|--------|
| `Super+T` | Nouvel onglet |
| `Super+W` | Fermer onglet |
| `Super+Tab` | Onglet suivant |
| `Super+Shift+Tab` | Onglet précédent |
| `Super+D` | Split horizontal |
| `Super+Shift+D` | Split vertical |
| `Super+1-9` | Aller à l'onglet N |
| `Super+=` | Augmenter la taille de police |
| `Super+-` | Diminuer la taille de police |
| `Super+0` | Réinitialiser la taille |

### Waybar

Configuration de la barre d'état avec :
- Horloge et date
- Utilisation CPU/RAM
- Volume et luminosité
- Contrôle du son
- Statut WiFi/Ethernet

### Hyprland

Configuration du gestionnaire de fenêtres avec :
- Animations fluides
- Thème cohérent avec Ghostty
- Bindings optimisés
- Gestion intelligente des fenêtres

## 🔄 Mise à jour

Pour mettre à jour votre installation avec les dernières configurations :

```bash
cd ~/dotfiles
git pull origin main
./install.sh
```

## 💾 Sauvegarde automatique

Le script d'installation crée automatiquement une sauvegarde de vos fichiers existants dans :
```
~/.config/dotfiles-backup-YYYYMMDD-HHMMSS/
```

Vous pouvez les restaurer à tout moment si nécessaire.

## 🎨 Personnalisation

### Changer la police

Modifiez `~/.config/ghostty/config` :
```bash
font-family = Fira Code  # Au lieu de JetBrains Mono
```

### Changer le thème de couleur

La palette de couleurs est entièrement configurable dans le fichier de config Ghostty. Recherchez la section `PALETTE DRACULA`.

### Ajouter vos propres configurations

1. Créez le répertoire approprié : `.config/votre-app/`
2. Ajoutez votre fichier de config
3. Committez : `git add -A && git commit -m "Add votre-app config"`

## 📝 Structure du dépôt

```
dotfiles/
├── README.md                 # Ce fichier
├── install.sh               # Script d'installation
├── .gitignore              # Fichiers à ignorer
├── .config/
│   ├── ghostty/
│   │   └── config          # Configuration Ghostty
│   ├── waybar/
│   │   ├── config          # Configuration Waybar
│   │   └── style.css       # Thème CSS
│   └── hypr/
│       ├── hyprland.conf   # Configuration Hyprland
│       └── hyprlock.conf   # Configuration locker
└── .local/
    └── bin/                 # Scripts utilitaires
```

## 🐛 Dépannage

### Les configurations ne s'appliquent pas

1. Vérifiez que les fichiers sont au bon endroit : `ls -la ~/.config/ghostty/`
2. Redémarrez l'application
3. Vérifiez les permissions : `chmod 644 ~/.config/ghostty/config`

### Erreurs de script d'installation

```bash
# Si le script n'est pas exécutable
chmod +x install.sh

# Si le script échoue, consultez les logs
bash -x install.sh
```

### Restaurer une sauvegarde

```bash
# Lister les sauvegardes
ls -la ~/.config/ | grep dotfiles-backup

# Restaurer une sauvegarde spécifique
cp -r ~/.config/dotfiles-backup-YYYYMMDD-HHMMSS/ghostty/* ~/.config/ghostty/
```

## 📚 Ressources

- [Ghostty Documentation](https://ghostty.org/)
- [Hyprland Documentation](https://wiki.hyprland.org/)
- [Dracula Theme](https://draculatheme.com/)
- [JetBrains Mono](https://www.jetbrains.com/lp/mono/)

## 📄 Licence

Ce projet est sous licence MIT. Vous êtes libre d'utiliser, modifier et distribuer ces configurations.

## 🤝 Contribution

Les contributions sont bienvenues ! N'hésitez pas à :
1. Forker le dépôt
2. Créer une branche pour votre feature
3. Soumettre une pull request

## 📞 Support

Pour toute question ou problème, ouvrez une issue sur le dépôt.

---

**Dernière mise à jour** : 2025-11-07
**Maintenu par** : glecomte
