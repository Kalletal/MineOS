# MineOS-DSM Test Checklist (T050-T057)

**Package Built**: ✅ MineOS_geminilake-dsm70_20251115.spk (2.9 MB)
**Date**: 15 novembre 2025

## Tests à Effectuer sur DS920+ (DSM 7.2)

### ✅ T049: Build SPK Package - COMPLÉTÉ
- Package créé avec succès
- Taille: 2.9 MB
- Localisation: `/home/gilles/ProjetSPK/Mineos/MineOS_geminilake-dsm70_20251115.spk`

### 📋 T050: Test Fresh SPK Installation
**Requis**: NAS DS920+ physique avec DSM 7.2

**Procédure**:
```bash
# 1. Copier le SPK sur le NAS
scp MineOS_geminilake-dsm70_20251115.spk admin@nas-ip:/tmp/

# 2. Installer via Package Center (GUI)
# OU via SSH:
ssh admin@nas-ip
sudo synopkg install /tmp/MineOS_geminilake-dsm70_20251115.spk
```

**Vérification**:
- [ ] Installation réussie sans erreurs
- [ ] Package visible dans Package Center
- [ ] Service MineOS disponible

### 📋 T051: Verify mineos User and Group Created
```bash
# SSH sur le NAS
ssh admin@nas-ip

# Vérifier utilisateur mineos
id mineos
# Attendu: uid=xxx(mineos) gid=xxx(mineos) groups=xxx(mineos)

# Vérifier groupe mineos
cat /etc/group | grep mineos
```

**Vérification**:
- [ ] Utilisateur `mineos` existe
- [ ] Groupe `mineos` existe
- [ ] Bon UID/GID assignés

### 📋 T052: Verify Directory Structure and Permissions
```bash
# Vérifier structure répertoires
ls -la /var/packages/MineOS/
ls -la /volume1/minecraft/
ls -la /volume1/minecraft-backups/

# Vérifier permissions
stat -c "%a %U:%G %n" /var/packages/MineOS/var/
stat -c "%a %U:%G %n" /volume1/minecraft/
stat -c "%a %U:%G %n" /volume1/minecraft-backups/
```

**Vérification**:
- [ ] `/var/packages/MineOS/` existe
- [ ] `/var/packages/MineOS/var/` existe (permissions 750)
- [ ] `/var/packages/MineOS/etc/` existe
- [ ] `/var/packages/MineOS/target/` existe (app MineOS)
- [ ] `/volume1/minecraft/` existe (mineos:mineos)
- [ ] `/volume1/minecraft-backups/` existe (mineos:mineos)
- [ ] Certificat SSL généré dans `/var/packages/MineOS/etc/ssl/`

### 📋 T053: Verify Service Starts and Listens on Port 8443
```bash
# Démarrer service
sudo synopkg start MineOS

# Vérifier status
sudo synopkg status MineOS
# Attendu: package status: [run]

# Vérifier processus
ps aux | grep node | grep webui

# Vérifier port 8443
netstat -tlnp | grep 8443
# OU
ss -tlnp | grep 8443
```

**Vérification**:
- [ ] Service démarre sans erreurs
- [ ] Processus Node.js actif (utilisateur mineos)
- [ ] Port 8443 en écoute
- [ ] PID file créé dans `/var/packages/MineOS/var/mineos.pid`

### 📋 T054: Verify Web UI Accessible at https://nas-ip:8443
**Procédure**:
- Ouvrir navigateur web
- Aller à `https://nas-ip:8443`
- Accepter certificat auto-signé

**Vérification**:
- [ ] Page de login MineOS s'affiche
- [ ] Pas d'erreurs de connexion
- [ ] Interface web complète (CSS/JS chargés)

### 📋 T055: Verify DSM Admin Can Login
**Procédure**:
- Sur `https://nas-ip:8443`
- Utiliser credentials admin DSM
- Username: `admin`
- Password: `[mot de passe admin DSM]`

**Vérification**:
- [ ] Login réussit
- [ ] Redirection vers dashboard MineOS
- [ ] Aucune erreur d'authentification
- [ ] Session active visible

### 📋 T056: Verify Non-Admin DSM User Cannot Login
**Procédure**:
- Créer utilisateur test DSM (sans groupe admin)
```bash
sudo synouser --add testuser "Test User" 0 test@example.com 0
```
- Tenter login sur `https://nas-ip:8443`
- Username: `testuser`
- Password: `[password testuser]`

**Vérification**:
- [ ] Login échoue avec message d'erreur approprié
- [ ] Message indique permissions insuffisantes
- [ ] Pas d'accès au dashboard

### 📋 T057: Document Installation Issues and Resolutions
**Procédure**:
- Noter tous problèmes rencontrés durant T050-T056
- Documenter solutions/workarounds
- Mettre à jour `docs/installation-guide.md`

**À documenter**:
- [ ] Problèmes d'installation (si présents)
- [ ] Erreurs de permissions
- [ ] Problèmes de port/firewall
- [ ] Issues certificat SSL
- [ ] Toute configuration manuelle requise

---

## Logs à Vérifier en Cas de Problème

```bash
# Logs système DSM
sudo cat /var/log/packages/MineOS.log

# Logs MineOS application
sudo cat /var/packages/MineOS/var/logs/mineos.log
sudo cat /var/packages/MineOS/var/logs/mineos-error.log

# Logs syslog
sudo cat /var/log/messages | grep -i mineos

# Vérifier installation scripts
ls -la /var/packages/MineOS/scripts/
```

---

## Prochaines Étapes Après Tests

Une fois T050-T057 complétés avec succès:

1. **Phase 4**: Implémenter gestion serveurs Minecraft (T058-T108)
   - La plupart des fonctionnalités existent dans MineOS-node upstream
   - Intégrer modules DSM (java-detector, logger, resources)
   - Tester création/démarrage/arrêt serveurs

2. **Phase 5**: Sauvegardes automatisées (T109-T151)

3. **Phase 6**: Intégration DSM avancée (T152-T190)

4. **Phase 7**: Upgrade/Uninstall (T191-T231)

5. **Phase 8**: Polish et release (T232-T264)

---

**Note**: Ces tests nécessitent un NAS Synology DS920+ physique avec DSM 7.2.
Ils ne peuvent pas être exécutés dans l'environnement de développement actuel.
