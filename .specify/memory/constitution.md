# MineOS-DSM Constitution

## Core Principles

### I. DSM-First Compatibility
Toutes les fonctionnalités doivent respecter les standards et contraintes de l'environnement DSM:
- Respect des chemins standards DSM (/var/packages, /volume1/@appstore, etc.)
- Utilisation des APIs DSM quand disponibles (authentification, permissions, notifications)
- Compatibilité avec l'architecture du DS920+ (x86_64)
- Respect des guidelines de sécurité Synology (utilisateurs non-privilégiés, sandboxing)

### II. Package SPK Standard
Le package doit suivre les standards SPK de Synology:
- Structure de package conforme (INFO, scripts, conf, ui)
- Scripts d'installation/désinstallation robustes (preinstall, postinst, etc.)
- Gestion propre des dépendances et privilèges
- Intégration native avec le Package Center
- Support de l'upgrade sans perte de données

### III. Conservation de MineOS Core
Maintenir la compatibilité avec les fonctionnalités essentielles de MineOS:
- Gestion multi-serveurs Minecraft
- Interface web de gestion
- Système de backups automatiques
- Support des différentes versions de Minecraft (vanilla, modded, etc.)
- Minimum de modifications au code upstream pour faciliter les mises à jour

### IV. Isolation et Sécurité
Respect strict des principes de sécurité pour un NAS:
- Exécution avec utilisateur dédié non-privilégié
- Isolation des serveurs Minecraft dans des environnements séparés
- Validation et sanitization de toutes les entrées utilisateur
- Logs d'audit pour les opérations critiques
- Pas d'exposition directe de services sans authentification

### V. Optimisation Ressources NAS
Adaptation pour l'environnement contraint d'un NAS domestique:
- Consommation mémoire optimisée (DS920+ a des ressources limitées)
- Utilisation efficace du stockage avec support des volumes DSM
- Arrêt/démarrage propre des services
- Intégration avec le système de monitoring DSM
- Configuration des limites ressources par serveur Minecraft

## Contraintes Techniques

### Stack Technologique
- Runtime: Node.js (version disponible sur DSM ou empaquetée)
- Interface web: Compatible avec reverse proxy DSM
- Base de données: SQLite ou solution légère compatible DSM
- Serveurs Minecraft: Java (OpenJDK disponible sur DSM)
- Scripts système: Bash compatible avec BusyBox de DSM

### Chemins et Structure
- Données application: /var/packages/MineOS/var/
- Configuration: /var/packages/MineOS/etc/
- Serveurs Minecraft: /volume1/minecraft/ (configurable)
- Backups: /volume1/minecraft-backups/ (configurable)
- Logs: /var/packages/MineOS/var/logs/

### Intégration DSM
- Port web configurable via Package Center
- Support du reverse proxy DSM avec sous-domaine
- Intégration avec le système d'utilisateurs DSM
- Notifications via DSM (optionnel)
- Respect du firewall DSM

## Processus de Développement

### Workflow
1. Tester d'abord sur environnement de développement DSM (VM ou NAS de test)
2. Valider la compatibilité avec MineOS upstream
3. Vérifier l'installation/désinstallation propre
4. Tester les upgrades sans perte de données
5. Documentation en français et anglais

### Tests Requis
- Installation propre sur DSM 7.x
- Upgrade depuis version précédente
- Désinstallation complète sans résidus
- Création/démarrage/arrêt de serveurs Minecraft
- Système de backup/restore
- Comportement après redémarrage du NAS

### Versioning
Format: MAJOR.MINOR.PATCH-DSM
- MAJOR: Changements incompatibles avec versions précédentes
- MINOR: Nouvelles fonctionnalités rétro-compatibles
- PATCH: Corrections de bugs
- DSM: Build spécifique pour DSM (ex: 1.0.0-DSM1)

## Contraintes Spécifiques Synology

### Limitations à Respecter
- Pas de modifications système en dehors de /var/packages/MineOS
- Pas d'installation de dépendances système globales
- Utilisation des binaires fournis par DSM quand possible
- Respect des quotas et permissions des volumes partagés

### Bonnes Pratiques SPK
- Fichier INFO complet et à jour
- Scripts d'installation idempotents
- Nettoyage complet lors de la désinstallation
- Support du mode privilege/non-privilege
- Messages d'erreur clairs en cas d'échec d'installation

## Governance

Cette constitution définit les règles fondamentales du projet MineOS-DSM.
Toute modification doit:
- Être documentée avec justification
- Être validée par test sur NAS réel
- Maintenir la compatibilité DSM
- Préserver la sécurité du système

En cas de conflit entre compatibilité MineOS upstream et contraintes DSM,
les contraintes DSM sont prioritaires pour garantir la stabilité du NAS.

**Version**: 1.0.0 | **Ratified**: 2025-11-15 | **Last Amended**: 2025-11-15
