# Quick Test Guide - MineOS-DSM with Integrations

**Package**: `MineOS_geminilake-dsm70_20251116.spk`
**Date**: 16 Novembre 2025
**SHA256**: `61524edc768809f09f6ef349ae6243cd9fcc5d87132fa90bf04fafae4744dfa4`
**Size**: 2.9M
**Features**: ✅ syno_signature.asc included | ✅ DSM 7.x permissions fixed

---

## ✅ Nouveautés dans ce Build

Ce package SPK contient les **intégrations DSM** suivantes :

1. **Java Detector DSM** - Détection automatique Java depuis Package Center
2. **Logger DSM** - Logs syslog DSM + rotation automatique
3. **Auto-Start** - Démarrage automatique serveurs au boot (déjà upstream)

---

## 🚀 Installation Rapide

### Prérequis

- **NAS**: Synology DS920+ (ou compatible geminilake)
- **DSM**: Version 7.0 ou 7.2
- **Java**: Installer Java 8 ou Java 11 via Package Center (optionnel mais recommandé)

### Étape 1 : Transférer le Package

```bash
scp MineOS_geminilake-dsm70_20251116.spk admin@YOUR-NAS-IP:/tmp/
```

Remplacer `YOUR-NAS-IP` par l'adresse IP de votre NAS.

### Étape 2 : Installer via SSH

```bash
# Se connecter au NAS
ssh admin@YOUR-NAS-IP

# Installer le package
sudo synopkg install /tmp/MineOS_geminilake-dsm70_20251116.spk

# Démarrer le service
sudo synopkg start MineOS
```

**OU** Installer via Package Center :
1. Ouvrir **Package Center**
2. Cliquer **Manual Install**
3. Sélectionner le fichier `.spk`
4. Suivre l'assistant d'installation

### Étape 3 : Accéder à l'Interface Web

Ouvrir dans un navigateur :
```
https://YOUR-NAS-IP:8443
```

**Credentials** : Admin DSM (admin/password)

---

## 🔍 Tests Prioritaires

### Test 1 : Vérifier Java Detection DSM ⚡

**Objectif** : Confirmer que MineOS détecte Java depuis Package Center

```bash
# SSH sur le NAS
ssh admin@YOUR-NAS-IP

# Devenir root
sudo su -

# Vérifier logs MineOS
tail -f /var/packages/MineOS/var/logs/mineos.log
```

**Attendu** : Voir des messages comme :
```
[DSM] Using Java from DSM: /var/packages/Java11/target/j2sdk-image/bin/java version 11.0.x
```

**Si Java non installé** :
1. Ouvrir Package Center DSM
2. Rechercher "Java"
3. Installer **Java 8** ou **Java 11**
4. Redémarrer MineOS : `sudo synopkg restart MineOS`

---

### Test 2 : Vérifier Logger DSM 📝

**Objectif** : Confirmer intégration syslog DSM

#### Via DSM Log Center

1. Ouvrir **Log Center** dans DSM
2. Aller à **Logs** → **System**
3. Filtrer par "MineOS"
4. Vérifier présence de logs

#### Via SSH

```bash
# Logs généraux MineOS
sudo cat /var/packages/MineOS/var/logs/mineos.log

# Logs erreurs
sudo cat /var/packages/MineOS/var/logs/mineos-error.log

# Syslog DSM (intégration)
sudo cat /var/log/messages | grep MineOS
```

**Attendu** : Logs présents dans tous les emplacements

---

### Test 3 : Créer un Serveur Minecraft 🎮

**Objectif** : Tester fonctionnalité complète avec Java DSM

#### Via Interface Web

1. Aller à `https://YOUR-NAS-IP:8443`
2. Login avec admin DSM
3. Cliquer **Create New Server**
4. Nom : `testserver`
5. Profile : **Vanilla** (dernière version)
6. Create server

#### Configurer Mémoire

1. Sélectionner `testserver`
2. Onglet **Server Properties**
3. Java Settings :
   - **XMX** : 1024 (MB)
   - **XMS** : 512 (MB)
4. Save

#### Accepter EULA

1. Onglet **Config Files**
2. Ouvrir `eula.txt`
3. Changer `eula=false` → `eula=true`
4. Save

#### Démarrer le Serveur

1. Cliquer **Start**
2. Attendre 30-60 secondes (génération monde)
3. Vérifier **Status** passe à **online**

**Vérifier Java DSM utilisé** :
```bash
# Logs serveur
sudo cat /var/packages/MineOS/var/logs/mineos.log | grep "testserver" | grep Java
```

**Attendu** : Voir chemin Java DSM (`/var/packages/Java*/...`)

---

### Test 4 : Auto-Start au Boot 🔄

**Objectif** : Tester démarrage automatique

#### Activer Auto-Start

**Méthode 1 - Via Interface Web** :
1. Sélectionner `testserver`
2. Onglet **Configuration**
3. Section **Onreboot**
4. Cocher **Start on boot**
5. Save

**Méthode 2 - Via SSH** :
```bash
# Éditer server.config
sudo nano /volume1/minecraft/servers/testserver/server.config

# Ajouter à la fin :
[onreboot]
start = true

# Sauvegarder (Ctrl+O, Enter, Ctrl+X)
```

#### Tester Redémarrage

```bash
# Redémarrer service MineOS
sudo synopkg stop MineOS
sleep 3
sudo synopkg start MineOS

# Attendre 15 secondes
sleep 15

# Vérifier logs auto-start
sudo cat /var/packages/MineOS/var/logs/mineos.log | grep autostart
```

**Attendu** : Voir `[testserver] autostart = true` et serveur démarré

---

## 📊 Checklist Complète

### Installation (T050-T057)

- [ ] T050 : Installation SPK réussie
- [ ] T051 : User/group `mineos` créés
- [ ] T052 : Répertoires créés (`/volume1/minecraft`, `/volume1/minecraft-backups`)
- [ ] T053 : Service démarre, port 8443 écoute
- [ ] T054 : Web UI accessible `https://nas-ip:8443`
- [ ] T055 : Login admin DSM réussit
- [ ] T056 : Login non-admin échoue
- [ ] T057 : Documentation issues (si présents)

### Intégrations DSM (Nouveau)

- [ ] **Java DSM** : Java détecté depuis Package Center
- [ ] **Java DSM** : Logs montrent chemin `/var/packages/Java*/...`
- [ ] **Logger DSM** : Logs dans `/var/packages/MineOS/var/logs/mineos.log`
- [ ] **Logger DSM** : Logs visibles dans Log Center DSM
- [ ] **Logger DSM** : Syslog intégration (`/var/log/messages`)
- [ ] **Auto-Start** : Configuration `[onreboot] start=true` fonctionne
- [ ] **Auto-Start** : Serveur démarre après redémarrage service

### Fonctionnalités Minecraft (Phase 4)

- [ ] Création serveur Vanilla
- [ ] Démarrage serveur
- [ ] Arrêt serveur
- [ ] Restart serveur
- [ ] Console temps réel
- [ ] Commandes console (ex: `/say test`)
- [ ] Connexion Minecraft client

---

## 🐛 Troubleshooting

### Problème : Java non détecté

**Symptôme** : Logs montrent "No Java installation found"

**Solution** :
1. Installer Java via Package Center : **Java 8** ou **Java 11**
2. Redémarrer MineOS : `sudo synopkg restart MineOS`
3. Vérifier installation : `ls -la /var/packages/Java*/target/j2sdk-image/bin/java`

### Problème : Logs non visibles dans Log Center

**Symptôme** : Logs MineOS absents de Log Center DSM

**Solution** :
1. Vérifier syslog actif : `ls -la /dev/log`
2. Redémarrer rsyslogd : `sudo synoservicectl --restart rsyslogd`
3. Vérifier logs fichiers : `sudo cat /var/packages/MineOS/var/logs/mineos.log`

### Problème : Auto-Start ne fonctionne pas

**Symptôme** : Serveur ne démarre pas au boot

**Solution** :
1. Vérifier config : `sudo cat /volume1/minecraft/servers/testserver/server.config | grep onreboot`
2. Vérifier logs : `sudo cat /var/packages/MineOS/var/logs/mineos.log | grep autostart`
3. Attendre 20 secondes après démarrage MineOS
4. Vérifier Java installé (requis pour démarrage)

### Problème : Serveur crash au démarrage

**Symptôme** : Serveur démarre puis s'arrête

**Solutions** :
1. **Mémoire insuffisante** : Augmenter XMX/XMS (min 1024MB)
2. **EULA non accepté** : Éditer `eula.txt` → `eula=true`
3. **Java incompatible** : Minecraft 1.18+ nécessite Java 17 (installer Java 11+ via Package Center)
4. **Port occupé** : Changer port dans server.properties (défaut 25565)

---

## 📋 Logs Utiles

### Collecte Complète

```bash
# Script de collecte logs
sudo tar czf /tmp/mineos-debug.tar.gz \
  /var/packages/MineOS/var/logs/ \
  /var/log/packages/MineOS.log \
  /volume1/minecraft/servers/testserver/server.log \
  /volume1/minecraft/servers/testserver/server.config

# Télécharger pour analyse
scp admin@YOUR-NAS-IP:/tmp/mineos-debug.tar.gz .
```

### Logs Temps Réel

```bash
# Logs MineOS général
sudo tail -f /var/packages/MineOS/var/logs/mineos.log

# Logs erreurs seulement
sudo tail -f /var/packages/MineOS/var/logs/mineos-error.log

# Logs serveur Minecraft
sudo tail -f /volume1/minecraft/servers/testserver/server.log

# Syslog DSM
sudo tail -f /var/log/messages | grep MineOS
```

---

## 📚 Documentation Complète

Pour documentation détaillée, consulter :

- **Intégrations DSM** : `docs/dsm-integrations.md`
- **Installation** : `docs/installation-guide.md`
- **Architecture** : `docs/architecture.md`
- **Tests Installation** : `TEST_CHECKLIST.md`
- **Modules DSM** : `docs/dsm-modules.md`

---

## ✅ Critères de Succès

Le package SPK est considéré **validé** si :

1. ✅ Installation réussie sans erreurs
2. ✅ Interface web accessible et fonctionnelle
3. ✅ **Java DSM détecté automatiquement**
4. ✅ **Logs visibles dans Log Center DSM**
5. ✅ Création serveur Minecraft réussie
6. ✅ Démarrage/arrêt serveur fonctionne
7. ✅ **Auto-start fonctionne après redémarrage**
8. ✅ Connexion Minecraft client possible

---

## 🎯 Prochaines Étapes Après Tests

Si tous les tests passent :

- **✅ Phase 3** complète (Build + Intégrations DSM)
- **🔜 Phase 4** : Tests fonctionnels Minecraft avancés
- **🔜 Phase 5** : Sauvegardes automatisées
- **🔜 Phase 6** : Intégrations DSM avancées (reverse proxy, notifications)
- **🔜 Phase 7** : Upgrade/Uninstall
- **🔜 Phase 8** : Polish & Release v1.0.0

---

## 📞 Support

**Problèmes** :
1. Consulter section Troubleshooting ci-dessus
2. Vérifier logs détaillés
3. Consulter `docs/dsm-integrations.md`

**Documentation Build** :
- `PROGRESS_SUMMARY.md` - Résumé complet du projet
- `BUILD_SYSTEM_SUMMARY.md` - Système de build
- `docs/build-instructions.md` - Instructions build

---

**Build Date**: 16 Novembre 2025 - 08:46
**Contributeur**: Claude Code (Anthropic)
**Status**: ✅ Prêt pour tests sur NAS physique

🚀 **Bon tests !**
