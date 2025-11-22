# Fix Winston 1.x Compatibility - 17 Nov 2025 15:45

## Problème Identifié

L'erreur du NAS :
```
TypeError: Cannot read property 'combine' of undefined
at createDSMLogger (/volume1/@appstore/mineos/app/dsm-patches/logger-dsm.js:37:38)
```

**Cause**: Le code utilisait l'API de **Winston 3.x** (`winston.format.combine()`) mais MineOS a **Winston 1.1.2** installé.

## Changements d'API

### Winston 3.x (Ancien code - NE FONCTIONNE PAS):
```javascript
const logFormat = winston.format.combine(
    winston.format.timestamp({ format: 'YYYY-MM-DD HH:mm:ss' }),
    winston.format.errors({ stack: true }),
    winston.format.printf(({ timestamp, level, message, stack }) => {
        return `[${timestamp}] ${level.toUpperCase()}: ${msg}`;
    })
);

const logger = winston.createLogger({
    level: 'info',
    transports: transports
});
```

### Winston 1.x (Nouveau code - FONCTIONNE):
```javascript
// Pas de format.combine(), options directement dans les transports
new winston.transports.File({
    filename: LOG_FILE,
    level: 'info',
    maxsize: 10485760,
    maxFiles: 5,
    timestamp: function() {
        return new Date().toISOString();
    },
    json: false
});

// new winston.Logger() au lieu de winston.createLogger()
const logger = new winston.Logger({
    level: 'info',
    transports: transports
});
```

## Fichier Modifié

`mineos-node/dsm-patches/logger-dsm.js` (lignes 30-102)
- Supprimé `winston.format.*` (n'existe pas en 1.x)
- Changé `winston.createLogger()` → `new winston.Logger()`
- Options `timestamp` et `json` déplacées dans chaque transport

## Nouveau Package

- **Fichier**: `MineOS_geminilake-dsm70_20251117.spk` (43M)
- **Build**: 17 Nov 15:45
- **Commit**: 79ef049

## Test

```bash
# Transférer
scp /home/gilles/ProjetSPK/Mineos/MineOS_geminilake-dsm70_20251117.spk admin@<NAS_IP>:/tmp/

# Sur le NAS
sudo synopkg stop mineos
sudo synopkg uninstall mineos
sudo synopkg install /tmp/MineOS_geminilake-dsm70_20251117.spk
sudo synopkg start mineos
sudo synopkg status mineos

# Vérifier
sudo tail -50 /volume1/@appdata/mineos/logs/service.log
```

## Résultat Attendu

✅ Plus d'erreur "Cannot read property 'combine'"
✅ Logger démarre correctement
✅ Logs écrits dans `/volume1/@appdata/mineos/logs/`
⚠️ Peut encore nécessiter d'autres dépendances (screen est déjà installé)
