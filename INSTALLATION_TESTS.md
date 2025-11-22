# Tests d'Installation MineOS (T050-T057)

## État Actuel

✅ **SPK Package construit avec succès**
- Fichier: `MineOS_geminilake-dsm70_20251116_v2.spk` (43 MB)
- Checksum: Vérifié et valide
- Architecture: geminilake (DS920+ et compatibles)
- Version DSM: 7.0+

## Prérequis pour les Tests

### Matériel Requis
- **NAS Synology DS920+** (ou compatible geminilake)
- **DSM 7.0 ou supérieur** (recommandé: DSM 7.2)
- **Accès SSH** activé
- **Compte admin** DSM

### Préparation
1. Activer SSH sur le NAS (Panneau de configuration > Terminal & SNMP)
2. Récupérer l'adresse IP du NAS
3. Vérifier que le port 8443 est disponible

## Guide d'Installation

### Étape 1: Transfert du SPK sur le NAS

```bash
# Depuis votre machine de développement
scp MineOS_geminilake-dsm70_20251116_v2.spk admin@YOUR_NAS_IP:/tmp/
```

### Étape 2: Installation via SSH

```bash
# Se connecter au NAS
ssh admin@YOUR_NAS_IP

# Installer le package
sudo synopkg install /tmp/MineOS_geminilake-dsm70_20251116_v2.spk

# Démarrer le service
sudo synopkg start MineOS
```

### Alternative: Installation via Package Center

1. Ouvrir **Package Center** dans DSM
2. Cliquer **Installation manuelle**
3. Sélectionner le fichier SPK
4. Suivre l'assistant

## Exécution des Tests Automatisés

### Transfert du script de test

```bash
# Copier le script de test sur le NAS
scp test-installation.sh admin@YOUR_NAS_IP:/tmp/

# Se connecter et exécuter
ssh admin@YOUR_NAS_IP
sudo bash /tmp/test-installation.sh
```

### Tests couverts (T050-T057)

Le script vérifie automatiquement:

#### T051: Utilisateur et Groupe
- ✓ Utilisateur `mineos` créé
- ✓ Groupe `mineos` créé
- ✓ UID/GID valides

#### T052: Structure des Répertoires
- ✓ `/var/packages/MineOS/` et sous-répertoires
- ✓ `/volume1/minecraft/` (propriétaire: mineos:mineos)
- ✓ `/volume1/minecraft-backups/` (propriétaire: mineos:mineos)
- ✓ Certificat SSL généré dans `/var/packages/MineOS/etc/ssl/`

#### T053: Service et Port
- ✓ Service MineOS en cours d'exécution
- ✓ Processus Node.js actif (utilisateur: mineos)
- ✓ Port 8443 en écoute
- ✓ Fichier PID créé

#### T054: Interface Web
- ✓ Interface accessible sur `https://NAS_IP:8443`
- ✓ Réponse HTTP valide

## Tests Manuels Additionnels

### T055: Authentification Admin DSM

1. Ouvrir navigateur: `https://YOUR_NAS_IP:8443`
2. Accepter le certificat auto-signé
3. Se connecter avec identifiants admin DSM
4. **Attendu**: Accès au dashboard MineOS

```bash
# Vérifier logs d'authentification
sudo tail -f /var/packages/MineOS/var/mineos.log
```

### T056: Refus Utilisateur Non-Admin

1. Créer utilisateur test sans privilèges:
```bash
sudo synouser --add testuser "Test User" 0 test@example.com 0
sudo synouser --setpw testuser testpassword
```

2. Tenter connexion sur `https://YOUR_NAS_IP:8443`
3. **Attendu**: Refus d'accès avec message d'erreur

### T057: Documentation des Problèmes

Tous les problèmes rencontrés doivent être documentés dans:
- `SESSION_SUMMARY_*.md` (pour cette session)
- `docs/installation-guide.md` (documentation utilisateur)

## Vérifications Manuelles Complémentaires

### Logs à Consulter

```bash
# Logs d'installation
sudo cat /var/log/packages/MineOS.log

# Logs de l'application
sudo cat /var/packages/MineOS/var/mineos.log
sudo cat /var/packages/MineOS/var/mineos-error.log

# Logs système
sudo grep -i mineos /var/log/messages
```

### Inspection des Fichiers

```bash
# Vérifier le contenu du package
ls -lah /var/packages/MineOS/target/

# Vérifier Node.js
/var/packages/MineOS/target/bin/node --version
# Attendu: v14.21.3

# Vérifier les modules npm
ls /var/packages/MineOS/target/app/node_modules/ | wc -l
# Attendu: ~50+ modules

# Vérifier configuration
cat /var/packages/MineOS/etc/mineos.conf

# Vérifier certificat SSL
openssl x509 -in /var/packages/MineOS/etc/ssl/server.crt -text -noout
```

### Test de Performance

```bash
# Vérifier utilisation mémoire
ps aux | grep -i node | grep webui

# Vérifier temps de démarrage
sudo synopkg stop MineOS
time sudo synopkg start MineOS
# Attendu: < 5 secondes
```

## Résultats Attendus

### ✅ Succès Complet
- Tous les tests automatisés passent
- Interface web accessible
- Authentification admin fonctionne
- Utilisateur non-admin refusé
- Logs sans erreurs

### ⚠️ Avertissements Acceptables
- Certificat auto-signé (normal)
- Avertissements npm peer dependencies (normal)
- Warnings de compatibilité Node.js (acceptables si fonctionnel)

### ❌ Échecs Critiques
- Service ne démarre pas
- Port 8443 non accessible
- Erreurs d'authentification DSM
- Permissions incorrectes

## Dépannage

### Service ne démarre pas

```bash
# Vérifier les erreurs
sudo cat /var/packages/MineOS/var/mineos-error.log

# Démarrage manuel pour debug
sudo su - mineos -s /bin/sh
cd /var/packages/MineOS/target
./bin/node app/webui-dsm.js
```

### Port 8443 occupé

```bash
# Identifier le processus
sudo netstat -tlnp | grep 8443

# Modifier le port si nécessaire
sudo vi /var/packages/MineOS/etc/mineos.conf
# Changer: https_port=8444
sudo synopkg restart MineOS
```

### Problèmes de permissions

```bash
# Réinitialiser les permissions
sudo chown -R mineos:mineos /volume1/minecraft/
sudo chown -R mineos:mineos /volume1/minecraft-backups/
sudo chmod 755 /volume1/minecraft/
sudo chmod 755 /volume1/minecraft-backups/
```

## Prochaines Étapes

Une fois T050-T057 validés avec succès:

### Phase 4: User Story 2 - Gestion Serveurs Minecraft (T058-T108)
- Création de serveurs (vanilla, Forge, Paper)
- Démarrage/arrêt de serveurs
- Console en temps réel
- Gestion des propriétés

### Phase 5: User Story 3 - Sauvegardes (T109-T151)
- Backups manuels
- Backups programmés (cron)
- Restauration
- Politique de rétention

### Phase 6-8: Fonctionnalités Avancées
- Intégration DSM (notifications, reverse proxy)
- Upgrade/Uninstall
- Polish et documentation finale

## Fichiers de Test

Scripts et documentation disponibles:
- `test-installation.sh` - Script de test automatisé
- `INSTALLATION_TESTS.md` - Ce fichier
- `TEST_CHECKLIST.md` - Checklist détaillée
- `docs/installation-guide.md` - Guide utilisateur

## Contact Support

Pour signaler des problèmes:
1. Sauvegarder tous les logs
2. Noter la configuration NAS (modèle, DSM version)
3. Décrire les étapes de reproduction
4. Consulter `SESSION_SUMMARY_*.md` pour contexte

---

**Note**: Ces tests nécessitent un accès physique ou SSH à un NAS Synology.
L'environnement de développement actuel ne peut pas exécuter DSM.
