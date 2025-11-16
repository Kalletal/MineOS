# MineOS DSM Modules Documentation

Documentation des modules DSM-specific pour MineOS

## Vue d'ensemble

Les modules DSM fournissent une couche d'intégration entre MineOS-node (upstream) et l'environnement Synology DSM. Ils permettent au code original de fonctionner de manière transparente sur DSM sans modifications invasives.

## Modules Disponibles

### 1. auth-dsm.js - Authentification DSM

**Emplacement**: `mineos-node/dsm-patches/auth-dsm.js`

**Fonction**: Remplace l'authentification `/etc/shadow` par l'authentification DSM via `synouser`.

**Fonctionnalités**:
- `authenticate_dsm(username, password, callback)` - Authentifie un utilisateur DSM
- `checkGroupMembership(username, callback)` - Vérifie l'appartenance aux groupes `administrators` ou `mineos`
- `testDSMAuth(callback)` - Test de disponibilité de synouser

**Sécurité**:
- Sanitization des noms d'utilisateur (prévention injection de commandes)
- Encodage Base64 des mots de passe
- Contrôle d'accès basé sur les groupes DSM

**Utilisation**:
```javascript
const authDSM = require('./dsm-patches/auth-dsm');

authDSM.authenticate_dsm('admin', 'password', (result) => {
    if (result) {
        console.log('Authentication successful for:', result);
    } else {
        console.log('Authentication failed');
    }
});
```

---

### 2. paths-dsm.js - Chemins DSM

**Emplacement**: `mineos-node/dsm-patches/paths-dsm.js`

**Fonction**: Mappe les chemins MineOS vers les emplacements DSM standard.

**Chemins DSM**:
```javascript
{
    PACKAGE_ROOT: '/var/packages/MineOS',
    BASE_DIRECTORY: '/volume1/minecraft',
    SERVERS_DIRECTORY: '/volume1/minecraft/servers',
    BACKUP_DIRECTORY: '/volume1/minecraft-backups',
    CONFIG_FILE: '/var/packages/MineOS/etc/mineos.conf',
    LOG_DIRECTORY: '/var/packages/MineOS/var/logs',
    ...
}
```

**Fonctions clés**:
- `getPath(key)` - Récupère un chemin spécifique
- `getAllPaths()` - Récupère tous les chemins
- `getServerPath(serverName)` - Chemin d'un serveur
- `getBackupPath(serverName)` - Chemin des sauvegardes d'un serveur
- `isDSMEnvironment()` - Détecte si on est sur DSM
- `applyDSMPaths(config)` - Applique les chemins DSM à la config

**Utilisation**:
```javascript
const pathsDSM = require('./dsm-patches/paths-dsm');

const serverPath = pathsDSM.getServerPath('my-server');
// Returns: /volume1/minecraft/servers/my-server

const config = pathsDSM.applyDSMPaths({});
// Returns config with DSM paths applied
```

---

### 3. config-loader-dsm.js - Chargement Configuration

**Emplacement**: `mineos-node/dsm-patches/config-loader-dsm.js`

**Fonction**: Charge la configuration depuis l'emplacement DSM avec valeurs par défaut.

**Fonctions**:
- `loadConfig()` - Charge `/var/packages/MineOS/etc/mineos.conf`
- `saveConfig(config)` - Sauvegarde la configuration
- `getDefaultConfig()` - Configuration par défaut DSM

**Utilisation**:
```javascript
const configDSM = require('./dsm-patches/config-loader-dsm');

const config = configDSM.loadConfig();
console.log('Base directory:', config.base_directory);
// /volume1/minecraft
```

---

### 4. auth-patch.js - Patching Runtime

**Emplacement**: `mineos-node/dsm-patches/auth-patch.js`

**Fonction**: Patche le module `auth.js` original à l'exécution pour utiliser l'authentification DSM.

**Comment ça fonctionne**:
```javascript
// Intercepte require() pour le module auth
const originalAuth = require('../auth');

// Remplace la fonction authenticate_shadow
originalAuth.authenticate_shadow = authDSM.authenticate_dsm;
```

**Utilisation**: Automatique via `dsm-init.js`

---

### 5. dsm-init.js - Initialisation DSM

**Emplacement**: `mineos-node/dsm-patches/dsm-init.js`

**Fonction**: Orchestrateur central pour l'initialisation DSM.

**Responsabilités**:
1. Détection environnement DSM
2. Application patches d'authentification
3. Création répertoires requis
4. Initialisation logging
5. Détection Java et ressources système

**Fonctions**:
- `initializeDSM()` - Initialisation complète
- `loadDSMConfig(configFile)` - Charge config DSM
- `getDSMPaths()` - Récupère tous les chemins

**Utilisation**:
```javascript
// Dans webui-dsm.js (point d'entrée)
const dsmInit = require('./dsm-patches/dsm-init');
dsmInit.initializeDSM();
```

---

### 6. logger-dsm.js - Logging DSM ⭐ NOUVEAU

**Emplacement**: `mineos-node/dsm-patches/logger-dsm.js`

**Fonction**: Système de logging DSM-aware avec support syslog.

**Fonctionnalités**:
- Logs rotatifs dans `/var/packages/MineOS/var/logs/`
- Intégration syslog DSM (facility local0)
- Logs d'audit pour événements critiques
- Niveaux: error, warn, info, debug

**Fichiers de log**:
- `mineos.log` - Log général (10MB, 5 fichiers)
- `mineos-error.log` - Erreurs uniquement (10MB, 3 fichiers)
- `audit.log` - Audit des événements critiques

**Fonctions**:
- `getDSMLogger()` - Récupère l'instance logger Winston
- `logAudit(event, details)` - Log événement d'audit
- `logServerEvent(serverName, event, details)` - Log événement serveur
- `logUserAction(username, action, details)` - Log action utilisateur
- `logSystemEvent(event, details)` - Log événement système

**Utilisation**:
```javascript
const loggerDSM = require('./dsm-patches/logger-dsm');

const logger = loggerDSM.getDSMLogger();
logger.info('Server started successfully');
logger.error('Failed to start server:', error);

// Audit logging
loggerDSM.logAudit('server_created', { server: 'my-server', user: 'admin' });

// User action logging
loggerDSM.logUserAction('admin', 'create_server', { name: 'my-server' });

// Server event logging
loggerDSM.logServerEvent('my-server', 'started', { port: 25565 });
```

---

### 7. java-detector-dsm.js - Détection Java ⭐ NOUVEAU

**Emplacement**: `mineos-node/dsm-patches/java-detector-dsm.js`

**Fonction**: Détecte et gère les installations Java sur DSM.

**Fonctionnalités**:
- Détection automatique des installations Java DSM
- Sélection de la version Java appropriée pour Minecraft
- Validation des prérequis Java
- Génération de commandes Java optimisées

**Chemins Java recherchés**:
```
/var/packages/Java8/target/j2sdk-image/bin/java
/var/packages/Java11/target/j2sdk-image/bin/java
/usr/local/java/bin/java
/usr/bin/java
```

**Fonctions**:
- `detectJavaInstallations()` - Liste toutes les installations Java
- `getJavaVersion(javaPath)` - Récupère version d'une installation
- `getBestJavaForMinecraft(minecraftVersion)` - Meilleure version pour MC
- `getDefaultJava()` - Installation Java par défaut
- `validateJavaForServer(minecraftVersion)` - Valide compatibilité
- `getJavaCommand(minecraftVersion, options)` - Génère commande Java

**Recommandations Minecraft**:
- Minecraft 1.7-1.16 → Java 8
- Minecraft 1.17 → Java 16+
- Minecraft 1.18+ → Java 17+

**Utilisation**:
```javascript
const javaDSM = require('./dsm-patches/java-detector-dsm');

// Détecter toutes les installations
const javas = await javaDSM.detectJavaInstallations();
console.log('Java found:', javas.length);

// Trouver la meilleure version pour Minecraft 1.20.1
const java = await javaDSM.getBestJavaForMinecraft('1.20.1');
console.log('Using Java:', java.version, 'at', java.path);

// Valider avant de créer un serveur
const validation = await javaDSM.validateJavaForServer('1.20.1');
if (!validation.valid) {
    console.error(validation.error);
    console.log(validation.suggestion);
}

// Générer commande Java complète
const cmd = await javaDSM.getJavaCommand('1.20.1', {
    minMemory: 1024,
    maxMemory: 2048,
    jarFile: 'server.jar',
    javaArgs: '-XX:+UseG1GC'
});
// Returns: "/var/packages/Java11/target/j2sdk-image/bin/java -Xms1024M -Xmx2048M ..."
```

---

### 8. resources-dsm.js - Ressources Système ⭐ NOUVEAU

**Emplacement**: `mineos-node/dsm-patches/resources-dsm.js`

**Fonction**: Monitore et gère les ressources système DSM.

**Fonctionnalités**:
- Monitoring mémoire via `/proc/meminfo`
- Monitoring CPU via `/proc/stat` et `/proc/cpuinfo`
- Monitoring disque via `df`
- Monitoring processus via `/proc/[pid]/`
- Validation ressources avant opérations

**Fonctions**:
- `getMemoryInfo()` - Infos mémoire (total, utilisé, libre, %)
- `getCPUInfo()` - Infos CPU (modèle, cores, temps)
- `getCPUUsage()` - Utilisation CPU en % (échantillonnage 1s)
- `getDiskUsage(path)` - Utilisation disque pour un chemin
- `getProcessResources(pid)` - Ressources d'un processus
- `getLoadAverage()` - Load average 1/5/15 min
- `getSystemInfo()` - Infos système complètes
- `validateResources(requirements)` - Valide ressources disponibles

**Utilisation**:
```javascript
const resourcesDSM = require('./dsm-patches/resources-dsm');

// Infos mémoire
const memory = await resourcesDSM.getMemoryInfo();
console.log(`RAM: ${memory.used}MB / ${memory.total}MB (${memory.usedPercent}%)`);

// Utilisation CPU
const cpuUsage = await resourcesDSM.getCPUUsage();
console.log('CPU Usage:', cpuUsage + '%');

// Espace disque
const disk = await resourcesDSM.getDiskUsage('/volume1');
console.log(`Disk: ${disk.used}GB / ${disk.total}GB (${disk.usedPercent}%)`);

// Infos système complètes
const system = await resourcesDSM.getSystemInfo();
console.log('System:', system);

// Valider ressources avant création serveur
const validation = await resourcesDSM.validateResources({
    memoryMB: 2048,  // Server needs 2GB RAM
    diskGB: 10       // Server needs 10GB disk
});

if (!validation.valid) {
    console.error('Insufficient resources:');
    validation.errors.forEach(err => console.error('  -', err));
}

if (validation.warnings.length > 0) {
    validation.warnings.forEach(warn => console.warn('  !', warn));
}

// Ressources d'un processus Minecraft
const pid = 12345;
const proc = await resourcesDSM.getProcessResources(pid);
console.log(`Server using ${proc.memory}MB RAM`);
```

---

## Architecture d'Intégration

### Flux d'Initialisation

```
webui-dsm.js (point d'entrée DSM)
    ↓
dsmInit.initializeDSM()
    ↓
    ├─ Détection environnement DSM
    ├─ Initialisation logger (logger-dsm.js)
    ├─ Log system info (resources-dsm.js + java-detector-dsm.js)
    ├─ Application patches auth (auth-patch.js)
    ├─ Création répertoires (paths-dsm.js)
    └─ Chargement configuration (config-loader-dsm.js)
    ↓
require('./webui.js') - Code upstream MineOS-node
```

### Patching Non-Invasif

Les modules DSM utilisent une approche de "patching runtime" qui préserve le code upstream:

1. **Wrapper Entry Point** (`webui-dsm.js`)
   - Point d'entrée DSM au lieu de `webui.js`
   - Initialise DSM avant de charger upstream

2. **Runtime Patching** (`auth-patch.js`)
   - Remplace fonctions à l'exécution
   - Pas de modification du code original

3. **Configuration Override** (`config-loader-dsm.js`, `paths-dsm.js`)
   - Injecte configuration DSM
   - Override paths dans process.argv

4. **Module Export** (`dsm-init.js`)
   - Expose tous les modules DSM
   - Accessible depuis code upstream si nécessaire

### Utilisation dans Code Upstream

Les modules DSM peuvent être utilisés depuis le code upstream MineOS-node si nécessaire:

```javascript
// Dans mineos.js ou server.js
const isDSM = require('./dsm-patches/paths-dsm').isDSMEnvironment();

if (isDSM) {
    const { loggerDSM, javaDSM, resourcesDSM } = require('./dsm-patches/dsm-init');

    // Utiliser les modules DSM
    const logger = loggerDSM.getDSMLogger();
    logger.info('Creating server in DSM environment');

    // Validation Java DSM-aware
    const validation = await javaDSM.validateJavaForServer(mcVersion);

    // Monitoring ressources DSM-aware
    const memory = await resourcesDSM.getMemoryInfo();
}
```

## Dépendances NPM

Les modules DSM nécessitent quelques packages NPM supplémentaires:

```json
{
    "dependencies": {
        "winston": "^3.8.0",
        "winston-syslog": "^2.6.0"
    }
}
```

Ces dépendances seront installées lors de `npm install --production` dans le script `postinst`.

## Logging et Debugging

### Activer Logs Détaillés

```bash
# Via variable d'environnement
export LOG_LEVEL=debug

# Redémarrer MineOS
sudo synopkg restart MineOS
```

### Consulter les Logs

```bash
# Log général
sudo cat /var/packages/MineOS/var/logs/mineos.log

# Erreurs seulement
sudo cat /var/packages/MineOS/var/logs/mineos-error.log

# Audit
sudo cat /var/packages/MineOS/var/logs/audit.log

# Logs temps réel
sudo tail -f /var/packages/MineOS/var/logs/mineos.log
```

### Logs Syslog DSM

Les événements importants sont également envoyés au syslog DSM:

```bash
# Via DSM Log Center
# Control Panel > Log Center > filter "MineOS"

# Via SSH
sudo cat /var/log/messages | grep MineOS
```

## Tests et Validation

### Tester Détection Java

```bash
cd /var/packages/MineOS/target
node -e "const java = require('./dsm-patches/java-detector-dsm'); java.detectJavaInstallations().then(j => console.log(JSON.stringify(j, null, 2)))"
```

### Tester Ressources Système

```bash
cd /var/packages/MineOS/target
node -e "const res = require('./dsm-patches/resources-dsm'); res.getSystemInfo().then(i => console.log(JSON.stringify(i, null, 2)))"
```

### Tester Authentification DSM

```bash
cd /var/packages/MineOS/target
node -e "const auth = require('./dsm-patches/auth-dsm'); auth.authenticate_dsm('admin', 'yourpassword', r => console.log('Result:', r))"
```

## Performance

### Impact sur les Performances

Les modules DSM sont conçus pour un impact minimal:

- **Initialisation**: ~100-200ms (une seule fois au démarrage)
- **Logging**: Asynchrone, négligeable
- **Détection Java**: Cache en mémoire après première détection
- **Monitoring ressources**: ~10-50ms par appel (utilisation ponctuelle)
- **Authentification**: ~50-100ms par login (équivalent à shadow)

### Optimisations

- Logs rotatifs automatiques (limite taille fichiers)
- Cache des détections Java
- Monitoring ressources à la demande (pas de polling constant)
- Syslog asynchrone (non-bloquant)

## Sécurité

### Bonnes Pratiques

1. **Permissions fichiers**: Les modules créent fichiers avec permissions 0640/0750
2. **Validation inputs**: Tous les inputs utilisateur sont sanitizés
3. **Audit logging**: Événements critiques loggés dans audit.log
4. **Isolation processus**: Exécution sous utilisateur non-privilégié `mineos`

### Événements Audités

Les événements suivants sont automatiquement audités:

- Authentification (login/logout)
- Création/suppression serveur
- Restauration depuis backup
- Modifications configuration critique

## Troubleshooting

### Logger ne fonctionne pas

```bash
# Vérifier permissions
ls -la /var/packages/MineOS/var/logs/

# Recréer répertoire si nécessaire
sudo mkdir -p /var/packages/MineOS/var/logs
sudo chown mineos:mineos /var/packages/MineOS/var/logs
sudo chmod 750 /var/packages/MineOS/var/logs
```

### Java non détecté

```bash
# Vérifier packages Java DSM
synopkg list | grep -i java

# Installer Java depuis Package Center
# Package Center > Search "Java" > Install Java 8 or Java 11
```

### Ressources incorrectes

```bash
# Vérifier /proc est accessible
ls -la /proc/meminfo /proc/stat /proc/cpuinfo

# Vérifier df fonctionne
df -h /volume1
```

## Références

- [Winston Logging](https://github.com/winstonjs/winston)
- [Synology DSM Developer Guide](https://help.synology.com/developer-guide/)
- [Node.js Process Module](https://nodejs.org/api/process.html)
- [Linux /proc Documentation](https://www.kernel.org/doc/Documentation/filesystems/proc.txt)
