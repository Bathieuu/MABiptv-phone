# ABPlayer IPTV

Une application Flutter moderne de lecteur IPTV multi-plateforme avec interface TV-friendly et contrôle parental.

## 🎯 Fonctionnalités

### 📺 Lecteur IPTV
- Support des playlists M3U/M3U8 via URL ou fichier local
- Lecture vidéo en streaming avec contrôles personnalisés
- Navigation optimisée pour Android TV et télécommandes
- Support du décodage matériel pour de meilleures performances

### 🎨 Interface utilisateur
- Design moderne avec palette de couleurs personnalisée
- Logo MABiptv intégré dans l'interface
- Navigation par onglets (Chaînes / Configuration)
- Interface adaptée mobile et TV avec focus visuel
- Animations fluides et transitions élégantes

### 🔒 Contrôle parental
- Système de PIN configurable (défaut: 4321)
- Blocage par catégories de chaînes
- Interface sécurisée pour la configuration

### 📋 Gestion des chaînes
- Catégorisation automatique des chaînes
- Système de favoris avec persistance
- Historique des chaînes récemment regardées
- Recherche en temps réel dans les chaînes
- Affichage des logos de chaînes (si disponibles)

### ⚙️ Configuration avancée
- Chargement automatique de playlist au démarrage
- Réglages audio (volume, décodage matériel)
- Paramètres de lecture (arrière-plan, cache)
- Sauvegarde automatique des préférences
- Import/Export des paramètres

## 🛠️ Installation et configuration

### Prérequis
- Flutter 3.1.0 ou supérieur
- Dart 3.0 ou supérieur
- Flutter path: `C:\Users\Utilisateur\dev\flutter`

### Installation des dépendances

```bash
cd C:\Users\Utilisateur\OneDrive\Bureau\Dev\MABiptv-mobile
flutter pub get
```

### Structure du projet

```
lib/
├── main.dart                    # Point d'entrée de l'application
├── models/                      # Modèles de données
│   ├── app_settings.dart       # Configuration de l'application
│   ├── channel.dart            # Modèle de chaîne IPTV
│   └── playlist.dart           # Modèle de playlist M3U
├── providers/                   # Gestion d'état (Provider)
│   ├── playlist_provider.dart  # État des playlists et chaînes
│   └── settings_provider.dart  # État des paramètres
├── screens/                     # Écrans de l'application
│   ├── channels_screen.dart    # Liste des chaînes
│   ├── main_screen.dart        # Écran principal avec navigation
│   ├── settings_screen.dart    # Configuration
│   └── video_player_screen.dart # Lecteur vidéo plein écran
├── services/                    # Services et logique métier
│   ├── playlist_service.dart   # Parser M3U et gestion des playlists
│   └── storage_service.dart    # Stockage local (SharedPreferences)
├── theme/                       # Thème et styles
│   └── app_theme.dart          # Configuration des couleurs et styles
└── widgets/                     # Composants réutilisables
    ├── category_selector.dart  # Sélecteur de catégories
    ├── channel_tile.dart       # Tuile d'affichage de chaîne
    ├── empty_state.dart        # État vide avec actions
    ├── loading_indicator.dart  # Indicateur de chargement
    └── parental_control_dialog.dart # Dialog de contrôle parental
```

### Exécution

```bash
# Mode debug
flutter run

# Mode release
flutter run --release

# Pour Android TV
flutter run --target-platform android-arm64
```

## 🎨 Thème et design

### Palette de couleurs
- **Primary**: `#C2AE93` (beige)
- **Secondary**: `#A7D4E4` (bleu clair)
- **Tertiary**: `#064F6E` (bleu foncé - arrière-plans)
- **Texte principal**: `#FFFFFF` (blanc)
- **Texte secondaire**: `#BDE0ED` (bleu clair)

### Assets requis
- Logo MABiptv: `assets/logos/mabiptv_logo.png`
- Image de fond: `assets/images/background.jpg`
- Polices Roboto: `fonts/Roboto-Regular.ttf`, `fonts/Roboto-Bold.ttf`

## 📱 Utilisation

### 1. Première utilisation
- Ouvrir l'onglet "Configuration"
- Saisir l'URL de votre playlist M3U8 ou sélectionner un fichier local
- Cliquer sur "Charger la playlist"

### 2. Navigation des chaînes
- Utiliser le sélecteur de catégories pour filtrer
- Rechercher des chaînes par nom ou catégorie
- Marquer des chaînes comme favoris avec l'icône cœur
- Cliquer sur une chaîne pour lancer la lecture

### 3. Contrôle parental
- Activer dans "Configuration" > "Contrôle parental"
- Définir le PIN (défaut: 4321)
- Sélectionner les catégories à bloquer
- Le PIN sera demandé pour accéder aux chaînes bloquées

### 4. Navigation télécommande (Android TV)
- **OK/Entrée**: Lecture/Pause
- **Retour**: Fermer le lecteur
- **Flèches haut/bas**: Ajuster le volume
- **Menu**: Afficher/masquer les contrôles

## 🔧 Configuration avancée

### Paramètres de performance
- **Décodage matériel**: Utilise le GPU pour de meilleures performances
- **Taille du buffer**: Ajustable de 512KB à 4MB
- **Lecture en arrière-plan**: Permet la lecture continue

### Formats supportés
- **Playlists**: M3U, M3U8, TXT
- **Vidéo**: HLS, DASH, MP4, RTMP, UDP
- **Audio**: AAC, MP3, AC3

### Stockage local
- Configuration automatiquement sauvegardée
- Historique des chaînes persistant
- Cache des playlists pour utilisation hors ligne
- Favoris synchronisés entre sessions

## 🚀 Fonctionnalités avancées

### Parser M3U intelligent
- Support des attributs étendus (tvg-logo, group-title, etc.)
- Détection automatique des catégories
- Validation et nettoyage des URLs
- Gestion des erreurs de format

### Gestion d'état robuste
- Provider pattern pour la réactivité
- Persistance automatique des données
- Gestion des états de chargement et d'erreur
- Optimisations de performance

### Interface adaptative
- Support multi-résolutions
- Navigation optimisée pour TV et mobile
- Focus management pour télécommandes
- Animations et transitions fluides

## 🔍 Débogage

### Logs utiles
```bash
flutter logs
```

### Problèmes courants
1. **Playlist ne se charge pas**: Vérifier l'URL et la connexion
2. **Vidéo ne se lance pas**: Tester avec décodage matériel désactivé
3. **Focus navigation**: S'assurer que les FocusNode sont correctement configurés

## 📄 Licence

Ce projet est sous licence MIT. Voir le fichier LICENSE pour plus de détails.

## 🤝 Contribution

Les contributions sont les bienvenues ! Merci de :
1. Fork le projet
2. Créer une branche pour votre fonctionnalité
3. Commiter vos changements
4. Push vers la branche
5. Ouvrir une Pull Request

## 📞 Support

Pour toute question ou problème :
- Ouvrir une issue sur GitHub
- Consulter la documentation Flutter
- Vérifier les logs de l'application

---

**ABPlayer IPTV** - Lecteur IPTV moderne et performant pour tous vos besoins de streaming.