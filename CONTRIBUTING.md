# 🤝 Guide de Contribution

Merci d'avoir considéré la contribution à ce projet ! Ce guide vous aidera à comprendre comment contribuer efficacement.

## 📋 Code de Conduite

Soyez respectueux et constructif dans toutes vos interactions. Nous valorisons un environnement inclusif et accueillant.

## 🚀 Comment Contribuer

### 1. Signaler un Bug

Si vous trouvez un bug, créez une issue avec :
- Une description claire du problème
- Les étapes pour reproduire
- Le résultat attendu vs. le résultat actuel
- Votre environnement (OS, applications installées, etc.)

**Template :**
```markdown
**Description du bug**
[Description claire et concise]

**Étapes pour reproduire**
1. ...
2. ...
3. ...

**Résultat attendu**
[Décrire ce qui devrait se passer]

**Résultat actuel**
[Décrire ce qui se passe réellement]

**Environnement**
- OS : [ex. Arch Linux]
- Applications : [ex. Ghostty 1.0.0]
```

### 2. Suggérer une Amélioration

Créez une issue avec le label "enhancement" :
- Description claire de l'amélioration
- Justification de pourquoi c'est utile
- Exemples de cas d'usage

### 3. Soumettre du Code

#### Fork et Clone

```bash
# 1. Fork le dépôt sur GitHub
# 2. Clone votre fork
git clone https://github.com/votre-username/dotfiles.git
cd dotfiles

# 3. Créez une branche
git checkout -b feature/ma-fonctionnalite
```

#### Apporter vos modifications

1. **Modifiez les fichiers pertinents**
```bash
# Exemple : Améliorer la config Ghostty
nano .config/ghostty/config
```

2. **Testez vos changements**
```bash
# Testez le script d'installation
./install.sh

# Testez les configurations modifiées
# (relancez les applications concernées)
```

3. **Committez vos changements**
```bash
# Vérifiez ce qui a changé
git status

# Ajoutez les fichiers
git add .

# Committez avec un message clair
git commit -m "Add: nouvelle fonctionnalité dans Ghostty"
```

**Conventions de messages de commit :**
- `Add:` - Ajouter une nouvelle fonctionnalité
- `Fix:` - Corriger un bug
- `Update:` - Améliorer ou modifier une fonctionnalité existante
- `Refactor:` - Restructurer du code sans changer la fonctionnalité
- `Docs:` - Ajouter/améliorer la documentation
- `Style:` - Changer le style (indentation, formatage, etc.)

Exemples :
```bash
git commit -m "Add: raccourcis clavier personnalisés pour Ghostty"
git commit -m "Fix: problème d'affichage de la barre Waybar"
git commit -m "Update: amélioration des performances Hyprland"
```

#### Poussez et créez une Pull Request

```bash
# Poussez votre branche
git push origin feature/ma-fonctionnalite

# Allez sur GitHub et créez une Pull Request
```

**Template pour la Pull Request :**
```markdown
## Description
Brève description de vos changements

## Type de changement
- [ ] Bug fix
- [ ] Nouvelle fonctionnalité
- [ ] Amélioration
- [ ] Documentation

## Comment a été testé
Décrivez comment vous avez testé vos changements

## Checklist
- [ ] Mon code suit le style du projet
- [ ] J'ai testé les changements
- [ ] J'ai mis à jour la documentation
- [ ] Je n'ai pas introduit de régression
```

## 📋 Standards de Contribution

### Code Style

- **Bash** : Utilisez `shellcheck` pour valider
```bash
shellcheck install.sh
```

- **Configuration** : Gardez les commentaires clairs et organisés
- **Indentation** : Utilisez 4 espaces pour Bash, 2 pour les fichiers config

### Documentation

- Mettez à jour le README si vous ajoutez une nouvelle fonctionnalité
- Documentez les configurations complexes
- Utilisez le Markdown pour la formatage

### Structure

Ne modifiez que les fichiers pertinents. La structure doit rester :
```
.config/app-name/config
.local/bin/script-name
```

## 🧪 Testing

Avant de soumettre votre PR :

1. **Test le script d'installation**
```bash
cd ~/dotfiles
./install.sh
```

2. **Testez les configurations**
```bash
# Relancez les applications
ghostty
# etc.
```

3. **Vérifiez la syntaxe**
```bash
# Pour les scripts Bash
bash -n install.sh
shellcheck install.sh

# Pour les configs, vérifiez visuellement
cat .config/ghostty/config | head -20
```

## 📝 Ajouter une Nouvelle Implémentation

Si vous ajoutez un nouveau composant (ex. tmux, nvim) :

1. **Créez la structure**
```bash
mkdir -p .config/nouvelle-app
touch .config/nouvelle-app/config
```

2. **Ajoutez la documentation**
```bash
cat >> README.md << 'EOF'

### Nouvelle Application

Configuration pour [Nouvelle Application] avec :
- Feature 1
- Feature 2
EOF
```

3. **Mettez à jour le script d'installation**
```bash
# Modifiez install.sh pour inclure la nouvelle app
```

## 🎯 Priorités

Nous valorisons particulièrement :
1. Les corrections de bugs
2. Les améliorations de performance
3. L'amélioration de la documentation
4. Les nouvelles fonctionnalités bien testées

## 📞 Besoin d'Aide ?

- Consultez la documentation existante
- Ouvrez une discussion pour les questions générales
- N'hésitez pas à demander des clarifications dans les issues

## 🎉 Merci !

Votre contribution, grande ou petite, est précieuse pour ce projet. Merci de nous aider à améliorer les dotfiles !

---

**Heureux de contribuer !** 🚀
