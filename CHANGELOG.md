# Changelog

Toutes les modifications notables de ce projet seront documentées dans ce fichier.

Le format est basé sur [Keep a Changelog](https://keepachangelog.com/fr/1.0.0/),
et ce projet adhère au [Semantic Versioning](https://semver.org/lang/fr/).

## [Non publié]

### Phase 3 - Build System & Documentation (2025-01-15)

#### Ajouté
- Scripts de build automatisés:
  - `build-spk.sh` - Build principal pour une architecture
  - `scripts/build-all-archs.sh` - Build multi-architecture
  - `scripts/check-build-env.sh` - Vérification de l'environnement
  - `scripts/clean-build.sh` - Nettoyage des artefacts
  - `quickstart.sh` - Guide interactif de démarrage
- Documentation complète:
  - `docs/installation-guide.md` - Guide d'installation utilisateur
  - `docs/build-instructions.md` - Instructions de build développeur
  - `docs/architecture.md` - Documentation technique de l'architecture
  - `tests/test-plan-installation.md` - Plan de tests d'installation
  - `scripts/README.md` - Documentation des scripts de build
- Support multi-architecture:
  - geminilake (DS920+, DS720+, DS420+, DS220+)
  - apollolake (DS918+, DS718+, DS218+, DS118)
  - x86-64 (DS3617xs, DS916+, modèles génériques)
- Intégration Docker pour cross-compilation
- Génération automatique de checksums SHA256
- Scripts colorisés avec bannières ASCII
- Gestion des erreurs et validation

#### Modifié
- README.md mis à jour avec Quick Start interactif
- Ajout des statuts de progression dans le README

### Phase 3 - DSM Integration (2025-01-15)

#### Ajouté
- Configuration DSM complète:
  - `mineos-node/dsm-patches/auth-dsm.js` - Authentification DSM via synouser
  - `mineos-node/dsm-patches/paths-dsm.js` - Mappings des chemins DSM
  - `mineos-node/dsm-patches/config-loader-dsm.js` - Chargement config DSM
  - `mineos-node/dsm-patches/auth-patch.js` - Patching runtime de auth.js
  - `mineos-node/dsm-patches/dsm-init.js` - Initialisation DSM centralisée
  - `mineos-node/webui-dsm.js` - Point d'entrée wrapper DSM
- Définition package spksrc:
  - `build/spksrc/spk/mineos/Makefile` - Configuration build spksrc
  - `build/spksrc/spk/mineos/src/installer` - Wrapper scripts d'installation
  - `build/spksrc/spk/mineos/src/service-setup.sh` - Configuration service
  - Liens symboliques vers scripts SPK et configuration
- Authentification sécurisée:
  - Vérification des groupes (administrators ou mineos)
  - Sanitization des entrées utilisateur
  - Protection contre injection de commandes
- Gestion des chemins DSM:
  - `/volume1/minecraft/` pour les serveurs
  - `/volume1/minecraft-backups/` pour les sauvegardes
  - `/var/packages/MineOS/etc/` pour la configuration
  - `/var/packages/MineOS/var/` pour les données runtime

### Phase 2 - Foundational Infrastructure (2025-01-14)

#### Ajouté
- Scripts de cycle de vie SPK:
  - `spk/scripts/preinstall` - Vérifications pré-installation
  - `spk/scripts/postinst` - Configuration post-installation
  - `spk/scripts/preuninst` - Nettoyage pré-désinstallation
  - `spk/scripts/postuninst` - Nettoyage post-désinstallation
  - `spk/scripts/preupgrade` - Sauvegarde pré-mise à jour
  - `spk/scripts/postupgrade` - Migration post-mise à jour
  - `spk/scripts/start-stop-status` - Gestion du service
- Fichiers de configuration:
  - `spk/INFO` - Métadonnées du package
  - `spk/conf/privilege` - Configuration des privilèges
  - `spk/conf/resource` - Configuration des ressources web
  - `spk/conf/mineos.conf.template` - Template de configuration
- Fonctionnalités:
  - Création automatique de l'utilisateur `mineos` non-privilégié
  - Génération de certificats SSL auto-signés
  - Détection de Java (plusieurs versions supportées)
  - Gestion PID pour le contrôle du service
  - Permissions et ownership sécurisés
  - Préservation des données lors des mises à jour

### Phase 1 - Initial Setup (2025-01-14)

#### Ajouté
- Structure du projet:
  - Répertoires: `spk/`, `mineos-node/`, `build/`, `tests/`, `docs/`, `specs/`
  - `.gitignore` pour artefacts de build et node_modules
  - `README.md` avec aperçu du projet
  - `.gitmodules` pour submodules Git
- Submodules Git:
  - `build/spksrc` - Framework SynoCommunity spksrc
  - `mineos-node/upstream` - MineOS-node original de hexparrot
- Documentation de spécification:
  - `specs/001-mineos-dsm-adaptation/spec.md` - Spécification fonctionnelle
  - `specs/001-mineos-dsm-adaptation/plan.md` - Plan technique
  - `specs/001-mineos-dsm-adaptation/tasks.md` - Liste des tâches
  - `specs/001-mineos-dsm-adaptation/research.md` - Recherche technique
  - `specs/001-mineos-dsm-adaptation/data-model.md` - Modèle de données
  - `specs/001-mineos-dsm-adaptation/contracts/api-spec.yaml` - Spécification API
- Constitution du projet:
  - `.specify/memory/constitution.md` - Principes de conception DSM

## [1.0.0-DSM1] - 2025-11-18

### 🎉 Release Initiale - Production Ready

Cette version marque la première release production de MineOS adapté pour Synology DSM 7.x. Toutes les user stories principales ont été complétées et testées sur NAS.

#### User Story 1: Installation de base (P1 - MVP) ✅ COMPLÉTÉ
- [x] Installation via Package Center
- [x] Authentification DSM (PAM + Web API)
- [x] Interface web HTTPS sur port 8443
- [x] Scripts de lifecycle complets (preinstall, postinst, preupgrade, postupgrade, preuninst, postuninst)
- [x] Tests d'installation sur DS920+ DSM 7.2
- [x] Génération automatique de certificats SSL
- [x] Détection de Java multi-versions
- [x] Support multi-architecture (geminilake, apollolake, x86_64)

#### User Story 2: Gestion des serveurs (P2) ✅ COMPLÉTÉ
- [x] Création de serveurs Minecraft (vanilla, modded, plugins)
- [x] Support de multiples profils: Vanilla, Forge, Paper, Spigot, FTB, Bungeecord, Bedrock, Mohist
- [x] Démarrage/arrêt/redémarrage des serveurs
- [x] Console en temps réel via Socket.io
- [x] Monitoring de statut (CPU, RAM, joueurs connectés)
- [x] Gestion des profils de serveurs avec auto-discovery Mojang API
- [x] Éditeur de server.properties intégré
- [x] Support multi-serveurs simultanés
- [x] Gestion des sessions screen
- [x] Validation des entrées utilisateur

#### User Story 3: Sauvegardes automatisées (P3) ✅ COMPLÉTÉ
- [x] Création manuelle de sauvegardes
- [x] Planification de sauvegardes via cron
- [x] Restauration depuis sauvegarde avec backup pré-restore
- [x] Politique de rétention automatique
- [x] Vérification d'intégrité SHA256
- [x] Sauvegardes incrémentales avec rdiff-backup
- [x] Métadonnées JSON pour chaque backup
- [x] Monitoring de l'espace disque
- [x] Compression tar.gz

#### User Story 4: Intégration DSM (P4) ✅ COMPLÉTÉ
- [x] Support reverse proxy DSM (Application Portal)
- [x] Intégration syslog DSM (facility local0)
- [x] Notifications dans DSM Log Center
- [x] Limites de ressources (-Xmx/-Xms configurables)
- [x] Auto-démarrage au boot du NAS
- [x] Gestion arrêt gracieux (shutdown servers avant arrêt)
- [x] Détection automatique Java DSM
- [x] Dashboard de monitoring système
- [x] Support WebSocket via reverse proxy
- [x] Détection de crash serveur

#### User Story 5: Mise à jour et désinstallation (P5) ✅ COMPLÉTÉ
- [x] Migration de version automatique
- [x] Préservation des données lors upgrade
- [x] Désinstallation propre avec préservation données optionnelle
- [x] Documentation de mise à jour complète
- [x] Détection de réinstallation
- [x] Backup config automatique avant upgrade
- [x] Framework de migration pour futures versions

### Fonctionnalités futures (après 1.0.0)

#### Version 1.1.0 (Planifiée)
- Interface web modernisée (React/Vue)
- Support Docker pour serveurs Minecraft
- Métriques et graphiques de performance
- API REST étendue
- Support multi-utilisateurs
- Intégration LDAP

#### Version 1.2.0 (Planifiée)
- Support des plugins Minecraft (Bukkit, Spigot, Paper)
- Marketplace de modpacks
- Gestion des mods automatisée
- Backup vers cloud (S3, B2, etc.)
- Notifications push (mobile)

## Informations de version

### Numérotation sémantique

Format: `MAJOR.MINOR.PATCH-DSMX`

- **MAJOR**: Changements incompatibles
- **MINOR**: Nouvelles fonctionnalités compatibles
- **PATCH**: Corrections de bugs
- **DSM**: Numéro de build DSM (ex: DSM1, DSM2)

Exemples:
- `1.0.0-DSM1` - Première release DSM
- `1.1.0-DSM1` - Nouvelles fonctionnalités
- `1.1.1-DSM1` - Correction de bugs
- `1.1.1-DSM2` - Rebuild DSM (même code, nouveau build)

### Support des versions

- **DSM 7.0+**: Entièrement supporté
- **DSM 7.2+**: Recommandé, fonctionnalités supplémentaires
- **DSM 6.x**: Non supporté (architecture différente)

### Architectures supportées

- ✅ **geminilake**: DS920+, DS720+, DS420+, DS220+
- ✅ **apollolake**: DS918+, DS718+, DS218+, DS118
- ✅ **x86-64**: DS3617xs, DS916+, modèles x86_64 génériques
- ❌ **ARM**: Non supporté (dépendances x86_64)

## Migration depuis MineOS upstream

Ce projet est une adaptation de MineOS-node pour DSM. Les différences principales:

### Changements par rapport à l'upstream

#### Ajouté
- Authentification DSM (synouser)
- Chemins DSM (`/volume1/minecraft/`)
- Scripts SPK pour DSM
- Configuration DSM-aware
- Build system spksrc
- Interface Package Center
- Auto-start/stop integration
- SSL automatique

#### Modifié
- Authentification: DSM au lieu de /etc/shadow
- Chemins: /volume1/ au lieu de /var/games/
- Configuration: /var/packages/ au lieu de /etc/
- Utilisateur: mineos (non-privilégié)

#### Supprimé
- Installation via npm (remplacé par SPK)
- Scripts systemd (remplacé par start-stop-status)
- Configuration /etc/mineos.conf par défaut

### Compatibilité des données

Les serveurs créés avec MineOS upstream **ne sont pas** directement compatibles.
Migration manuelle nécessaire:

1. Copier les serveurs depuis l'ancien emplacement
2. Ajuster les chemins dans la configuration
3. Recréer les profils de serveurs
4. Configurer les sauvegardes

## Liens

- [MineOS-node Upstream](https://github.com/hexparrot/mineos-node)
- [spksrc Framework](https://github.com/SynoCommunity/spksrc)
- [Synology Developer Guide](https://help.synology.com/developer-guide/)
- [Keep a Changelog](https://keepachangelog.com/)
- [Semantic Versioning](https://semver.org/)
