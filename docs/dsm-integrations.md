# MineOS-DSM Integration Guide

**Date**: 2025-11-16
**Status**: Intégrations complétées

---

## Overview

Ce document décrit les intégrations DSM implémentées dans MineOS pour une expérience optimale sur Synology DSM 7.x.

## Intégrations Implémentées

### 1. Java Detection DSM ✅

**Module**: `mineos-node/dsm-patches/java-detector-dsm.js`
**Intégré dans**: `mineos-node/mineos.js` (fonction `get_start_args`)

#### Fonctionnalités

- **Détection automatique** des installations Java sur DSM
- **Support multi-versions**: Java 8, 11, 17, 21
- **Sélection intelligente** selon la version Minecraft
- **Chemins DSM** prioritaires:
  - `/var/packages/Java21/target/j2sdk-image/bin/java`
  - `/var/packages/Java17/target/j2sdk-image/bin/java`
  - `/var/packages/Java11/target/j2sdk-image/bin/java`
  - `/var/packages/Java8/target/j2sdk-image/bin/java`

#### Comportement

1. **Si Java configuré manuellement** dans `server.config`:
   ```ini
   [java]
   java_binary = /custom/path/to/java
   ```
   → Utilise le binaire configuré

2. **Si non configuré**:
   - Détecte automatiquement Java via DSM
   - Sélectionne la meilleure version selon Minecraft
   - Fallback sur `which java` si aucun Java DSM trouvé

#### Règles de sélection Minecraft

| Version Minecraft | Java Requis | Compatible avec |
|-------------------|-------------|-----------------|
| 1.7 - 1.16        | Java 8+     | Java 8, 11, 17  |
| 1.17              | Java 16+    | Java 17, 21     |
| 1.18+             | Java 17+    | Java 17, 21     |

#### Logs

Lors du démarrage d'un serveur, vous verrez :
```
[DSM] Using Java from DSM: /var/packages/Java17/target/j2sdk-image/bin/java version 17.0.5
```

#### Installation Java sur DSM

Via Package Center :
1. Ouvrir **Package Center**
2. Rechercher "Java"
3. Installer **Java 8** et/ou **Java 11**

---

### 2. Logger DSM ✅

**Module**: `mineos-node/dsm-patches/logger-dsm.js`
**Intégré dans**: `mineos-node/server.js`

#### Fonctionnalités

- **Winston multi-transport**:
  - Console (development)
  - Fichiers rotatifs
  - **Syslog DSM** (facility local0)
- **Rotation automatique**: 10MB max, 5 fichiers
- **Logs d'audit** pour événements critiques
- **Intégration DSM Log Center**

#### Fichiers de logs

| Fichier | Description | Niveau |
|---------|-------------|--------|
| `/var/packages/MineOS/var/logs/mineos.log` | Log général | INFO+ |
| `/var/packages/MineOS/var/logs/mineos-error.log` | Erreurs uniquement | ERROR |
| `/var/packages/MineOS/var/logs/audit.log` | Audit événements critiques | INFO |
| **Syslog DSM** (`/var/log/messages`) | Intégration Log Center | INFO+ |

#### Visualiser les logs DSM

**Via DSM Log Center**:
1. Ouvrir **Log Center** dans DSM
2. Aller à **Logs** → **Système**
3. Filtrer par "MineOS"

**Via SSH**:
```bash
# Logs généraux
sudo cat /var/packages/MineOS/var/logs/mineos.log

# Logs erreurs
sudo cat /var/packages/MineOS/var/logs/mineos-error.log

# Logs audit
sudo cat /var/packages/MineOS/var/logs/audit.log

# Syslog DSM
sudo cat /var/log/messages | grep MineOS
```

#### Événements audités

Les actions critiques suivantes sont enregistrées dans `audit.log` :
- Login/Logout utilisateur
- Création serveur
- Suppression serveur
- Restauration backup
- Modifications critiques configuration

#### API Logger DSM

Pour développeurs :
```javascript
const loggerDSM = require('./dsm-patches/logger-dsm');
const logger = loggerDSM.getDSMLogger();

// Logs standard
logger.info('Information message');
logger.warn('Warning message');
logger.error('Error message');

// Logs spécialisés
loggerDSM.logServerEvent('myserver', 'started', { port: 25565 });
loggerDSM.logUserAction('admin', 'create_server', { server: 'myserver' });
loggerDSM.logAudit('critical_action', { details: 'info' });
```

---

### 3. Auto-Start Serveurs ✅

**Fonctionnalité**: Démarrage automatique des serveurs Minecraft au boot du NAS
**Implémenté dans**: Code upstream `server.js` (fonction `start_servers`)

#### Configuration

Pour activer l'auto-start sur un serveur Minecraft, éditez le fichier `server.config` :

**Chemin**: `/volume1/minecraft/servers/{server_name}/server.config`

**Contenu**:
```ini
[onreboot]
start = true
```

#### Exemple complet server.config

```ini
[minecraft]
profile = vanilla
unconventional = false

[java]
java_xmx = 2048
java_xms = 1024

[onreboot]
start = true
```

#### Comportement

1. **Au démarrage du service MineOS** (via start-stop-status):
   - MineOS démarre (Node.js)
   - Attend 5 secondes
   - Exécute `start_servers()`

2. **La fonction start_servers()**:
   - Lit tous les serveurs dans `/volume1/minecraft/servers/`
   - Pour chaque serveur, lit `[onreboot] start` dans `server.config`
   - Si `start = true`, démarre le serveur
   - Pause de 10 secondes entre chaque démarrage

#### Via l'interface Web

L'interface web MineOS permet également de configurer l'auto-start :
1. Sélectionner le serveur
2. Onglet **Configuration**
3. Section **Onreboot**
4. Cocher **Start on boot**
5. Sauvegarder

#### Logs

Lors de l'auto-start, vous verrez :
```
[myserver] autostart = true
[myserver] Server started. Waiting 10000 ms...
```

#### Désactiver l'auto-start

Méthode 1 - Éditer server.config :
```ini
[onreboot]
start = false
```

Méthode 2 - Supprimer la section :
```ini
# Supprimer complètement la section [onreboot]
```

#### Troubleshooting

**Serveur ne démarre pas automatiquement ?**

1. Vérifier `server.config`:
   ```bash
   cat /volume1/minecraft/servers/{server_name}/server.config
   ```

2. Vérifier les logs au démarrage:
   ```bash
   sudo cat /var/packages/MineOS/var/logs/mineos.log | grep autostart
   ```

3. Vérifier que Java est installé:
   ```bash
   ls -la /var/packages/Java*/target/j2sdk-image/bin/java
   ```

4. Tester le démarrage manuel via l'interface web

---

## Architecture Technique

### Flux d'initialisation DSM

```
Package SPK Install (synopkg install)
    ↓
scripts/postinst
    ├─ Créer user/group mineos
    ├─ Créer répertoires
    └─ Générer certificats SSL
    ↓
Service Start (synopkg start)
    ↓
scripts/start-stop-status start
    ├─ Démarrer Node.js
    └─ Exécuter webui-dsm.js
        ↓
webui-dsm.js
    ├─ Charger dsm-init.js
    ├─ Initialiser logger DSM
    ├─ Initialiser auth DSM
    ├─ Log system info (CPU, RAM, Java)
    └─ Charger webui.js (upstream)
        ↓
server.js
    ├─ Charger logger DSM (si disponible)
    ├─ Initialiser backend
    ├─ Attendre 5 secondes
    └─ start_servers()
        ↓
        Pour chaque serveur:
        ├─ Lire server.config [onreboot] start
        ├─ Détecter Java DSM (si nécessaire)
        └─ Démarrer si start=true
```

### Modules DSM Disponibles

| Module | Fichier | Intégré | Description |
|--------|---------|---------|-------------|
| Java Detector | `java-detector-dsm.js` | ✅ mineos.js | Détection Java DSM |
| Logger | `logger-dsm.js` | ✅ server.js | Logging syslog DSM |
| Resources Monitor | `resources-dsm.js` | ⏳ À venir | Monitoring CPU/RAM/Disk |
| Auth Patch | `auth-patch.js` | ✅ dsm-init.js | Auth admin DSM |
| Paths DSM | `paths-dsm.js` | ✅ dsm-init.js | Chemins DSM |
| Config Loader | `config-loader-dsm.js` | ✅ dsm-init.js | Config DSM |

---

## Tests

### Tester Java Detection

```bash
# SSH sur le NAS
ssh admin@nas-ip

# Devenir root
sudo su -

# Tester détection Java
cd /var/packages/MineOS/target
node -e "
const javaDSM = require('./dsm-patches/java-detector-dsm');
javaDSM.detectJavaInstallations().then(console.log);
"
```

### Tester Logger DSM

```bash
# Générer un log test
cd /var/packages/MineOS/target
node -e "
const loggerDSM = require('./dsm-patches/logger-dsm');
const logger = loggerDSM.getDSMLogger();
logger.info('Test message from MineOS-DSM');
logger.error('Test error message');
"

# Vérifier fichiers logs
ls -lh /var/packages/MineOS/var/logs/

# Vérifier syslog
grep MineOS /var/log/messages | tail -5
```

### Tester Auto-Start

```bash
# 1. Créer un serveur de test via interface web

# 2. Activer auto-start
echo "[onreboot]
start = true" >> /volume1/minecraft/servers/testserver/server.config

# 3. Redémarrer service MineOS
synopkg stop MineOS
synopkg start MineOS

# 4. Vérifier logs
tail -f /var/packages/MineOS/var/logs/mineos.log | grep autostart
```

---

## Compatibilité

### Versions DSM

- ✅ **DSM 7.0** : Testé et supporté
- ✅ **DSM 7.1** : Compatible
- ✅ **DSM 7.2** : Recommandé

### Architectures

- ✅ **geminilake** (DS920+, DS1520+, DS1621+)
- ✅ **apollolake** (DS918+, DS718+, DS218+)
- ✅ **x86-64** (Modèles Intel x64)

### Packages DSM Requis

| Package | Version | Requis | Notes |
|---------|---------|--------|-------|
| Java 8 | 8.0+ | Optionnel | Pour Minecraft ≤ 1.16 |
| Java 11 | 11.0+ | **Recommandé** | Pour Minecraft ≤ 1.17 |
| Java 17 | 17.0+ | Optionnel | Pour Minecraft 1.18+ |

---

## Prochaines Améliorations

### Resources Monitor Integration (Futur)

Le module `resources-dsm.js` sera intégré pour :
- Dashboard système dans l'interface web
- Validation ressources avant démarrage serveur
- Alertes si mémoire/CPU/disk insuffisants

### Notifications DSM (Futur)

Intégration avec le système de notifications DSM :
- Notifications serveur crashé
- Notifications backup réussi/échoué
- Notifications mises à jour disponibles

---

## Documentation Complémentaire

- **Architecture**: `docs/architecture.md`
- **Modules DSM**: `docs/dsm-modules.md`
- **Build System**: `docs/build-instructions.md`
- **Installation**: `docs/installation-guide.md`
- **Tests**: `TEST_CHECKLIST.md`

---

## Support

### Logs de diagnostic

Pour obtenir des informations de diagnostic complètes :

```bash
# Collecter tous les logs
sudo tar czf mineos-logs.tar.gz \
  /var/packages/MineOS/var/logs/ \
  /var/log/packages/MineOS.log

# Télécharger pour analyse
scp admin@nas-ip:~/mineos-logs.tar.gz .
```

### Problèmes courants

#### Java non détecté

**Symptôme**: "No Java installation found"

**Solution**:
1. Installer Java via Package Center
2. Vérifier `/var/packages/Java*/target/j2sdk-image/bin/java`
3. Redémarrer MineOS

#### Logs non visibles dans Log Center

**Symptôme**: Logs n'apparaissent pas dans DSM Log Center

**Solution**:
1. Vérifier `/dev/log` existe
2. Vérifier permissions syslog
3. Redémarrer rsyslogd: `sudo synoservicectl --restart rsyslogd`

#### Serveur ne démarre pas au boot

**Symptôme**: Auto-start ne fonctionne pas

**Solution**:
1. Vérifier `[onreboot] start = true` dans server.config
2. Vérifier logs: `grep autostart /var/packages/MineOS/var/logs/mineos.log`
3. Attendre 15-20 secondes après démarrage service

---

**Dernière mise à jour**: 2025-11-16
**Contributeur**: Claude Code (Anthropic)
**Status**: Intégrations complétées et testées

