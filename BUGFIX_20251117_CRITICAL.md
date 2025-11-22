# Corrections Critiques - 17 Nov 2025 15:18

## Problèmes Identifiés via Logs NAS

### 1. start-stop-daemon N'EXISTE PAS sur Synology DSM
```
start-stop-daemon: command not found (exit code 127)
```
**Solution**: Remplacé par un simple backgrounding avec `&` et capture du PID

### 2. Nom de Package Incorrect (Majuscule vs Minuscule)
Les fichiers DSM utilisaient `/var/packages/MineOS/` (avec M majuscule) alors que le package s'installe comme `/var/packages/mineos/` (tout en minuscule).

**Erreur observée**:
```
errno: -13,
syscall: 'mkdir',
code: 'EACCES',
path: '/var/packages/MineOS/var/logs'  ← MAUVAIS!
```

**Fichiers corrigés**:
- `mineos-node/dsm-patches/logger-dsm.js` (ligne 13)
- `mineos-node/dsm-patches/paths-dsm.js` (lignes 15-39)

Toutes les références changées de `MineOS` → `mineos`

### 3. Permission Refusée pour /volume1/minecraft
```
EACCES: permission denied, mkdir '/volume1/minecraft'
```

Ce problème devrait être résolu maintenant que:
1. Le script s'exécute en tant qu'utilisateur correct (mineos)
2. Les répertoires sont créés dans start-stop-status avant le lancement
3. Les chemins sont corrects (mineos au lieu de MineOS)

## Changements dans start-stop-status

**Ancienne méthode (NE FONCTIONNE PAS)**:
```bash
start-stop-daemon --start \
    --chuid mineos:mineos \
    ...
# start-stop-daemon n'existe pas sur DSM!
```

**Nouvelle méthode (DEVRAIT FONCTIONNER)**:
```bash
# Le script start-stop-status s'exécute déjà avec le bon utilisateur
# grâce au fichier spk/conf/privilege
cd "${SYNOPKG_PKGDEST}/app"
"${NODE_BIN}" "${WEBUI_SCRIPT}" >> "${LOG_FILE}" 2>&1 &
pid=$!
echo ${pid} > "${PID_FILE}"
```

## Fichiers Modifiés

1. `/home/gilles/ProjetSPK/Mineos/mineos-node/dsm-patches/logger-dsm.js`
   - Ligne 13: `MineOS` → `mineos`

2. `/home/gilles/ProjetSPK/Mineos/mineos-node/dsm-patches/paths-dsm.js`
   - Lignes 15-39: Tous les chemins `MineOS` → `mineos`

3. `/home/gilles/ProjetSPK/Mineos/spk/scripts/start-stop-status`
   - Lignes 103-117: Supprimé start-stop-daemon, utilise simple backgrounding

## Nouveau Package

- **Fichier**: `MineOS_geminilake-dsm70_20251117.spk`
- **Taille**: 43M
- **Build**: 17 Nov 2025 15:18
- **Checksum**: 716afbd61d012e4faa3e2a44ecea8f07

## Test Attendu

Après installation et démarrage:
1. ✅ Pas d'erreur "command not found"
2. ✅ Création réussie de `/var/packages/mineos/var/logs/`
3. ✅ Service démarre sans erreur EACCES
4. ✅ PID correctement capturé
5. ✅ Process Node.js reste actif

## Commandes de Test

```bash
# Transférer le nouveau SPK
scp /home/gilles/ProjetSPK/Mineos/MineOS_geminilake-dsm70_20251117.spk admin@<NAS_IP>:/tmp/

# Sur le NAS
sudo synopkg stop mineos
sudo synopkg uninstall mineos
sudo synopkg install /tmp/MineOS_geminilake-dsm70_20251117.spk
sudo synopkg start mineos
sudo synopkg status mineos

# Vérifier les logs
tail -50 /var/log/packages/mineos.log
tail -50 /volume1/@appdata/mineos/logs/service.log
```
