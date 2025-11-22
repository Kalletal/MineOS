# MineOS-DSM - Ready for NAS Testing
## Guide de Test sur DS920+

**Date**: 17 novembre 2025
**Package**: MineOS_geminilake-dsm70_20251117.spk
**NAS requis**: DS920+ (ou compatible geminilake) avec DSM 7.0+

---

## ✅ Pré-requis

### Matériel
- ✅ NAS Synology DS920+ (ou DS1520+, DS1621+)
- ✅ DSM 7.0 ou supérieur (recommandé: 7.2)
- ✅ Minimum 2 GB RAM disponible
- ✅ Minimum 500 MB espace disque libre sur /volume1
- ✅ Accès SSH activé
- ✅ Accès admin DSM

### Logiciels à Installer via Package Center
- ⚠️ **Java** (Java 8, 11 ou 17)
  - Obligatoire pour faire tourner les serveurs Minecraft
  - Aller dans Package Center → Rechercher "Java"
  - Installer au moins Java 11 (recommandé)

### Fichiers Nécessaires
- ✅ `MineOS_geminilake-dsm70_20251117.spk` (43 MB)
- ✅ `scripts/test-installation.sh` (script de test)

---

## 🚀 Phase 1: Installation (15 min)

### Étape 1.1: Vérifications Initiales

```bash
# Depuis votre machine
ssh admin@<NAS_IP>

# Sur le NAS
# Vérifier version DSM
cat /etc.defaults/VERSION | grep productversion

# Vérifier architecture
uname -m
# Doit afficher: x86_64

# Vérifier espace disque
df -h /volume1
# Au moins 500 MB libre

# Vérifier Java (si installé)
java -version 2>&1 | head -1
# Si erreur, installer via Package Center
```

### Étape 1.2: Transfert du Package

**Option A - Ligne de commande** (recommandé):
```bash
# Depuis votre machine
cd /home/gilles/ProjetSPK/Mineos
scp MineOS_geminilake-dsm70_20251117.spk admin@<NAS_IP>:/tmp/
```

**Option B - DSM File Station**:
1. Ouvrir File Station
2. Aller dans le dossier partagé public ou créer un dossier temporaire
3. Uploader le fichier SPK
4. SSH pour le déplacer: `mv /volume1/public/MineOS*.spk /tmp/`

### Étape 1.3: Installation du Package

```bash
# Se connecter au NAS
ssh admin@<NAS_IP>

# Vérifier que le SPK est présent
ls -lh /tmp/MineOS*.spk

# Installer le package
sudo synopkg install /tmp/MineOS_geminilake-dsm70_20251117.spk

# Démarrer le service
sudo synopkg start MineOS

# Vérifier le statut
sudo synopkg status MineOS
```

**Résultat attendu**:
```
package MineOS is {running}
```

### Étape 1.4: Vérifications Post-Installation

```bash
# Vérifier utilisateur créé
id mineos
# Doit afficher: uid=... gid=... groups=...

# Vérifier répertoires
ls -la /volume1/minecraft/
ls -la /volume1/minecraft-backups/
ls -la /var/packages/MineOS/

# Vérifier permissions
stat -c '%a %U:%G' /volume1/minecraft/
# Doit afficher: 755 mineos:mineos

# Vérifier port en écoute
sudo netstat -tlnp | grep 8443
# Doit afficher une ligne avec :8443 LISTEN

# Vérifier processus
ps aux | grep -E 'mineos|webui' | grep -v grep
# Doit afficher le processus Node.js
```

### Étape 1.5: Tests Automatisés

```bash
# Transférer le script de test
# (depuis votre machine)
scp scripts/test-installation.sh admin@<NAS_IP>:/tmp/

# Sur le NAS
sudo bash /tmp/test-installation.sh
```

**Analyser les résultats** - tous les tests doivent être ✅ PASS

---

## 🌐 Phase 2: Accès Interface Web (5 min)

### Étape 2.1: Accès Initial

1. **Ouvrir navigateur** (Chrome, Firefox, Edge)
2. **URL**: `https://<NAS_IP>:8443`
3. **Certificat SSL**: Accepter le certificat auto-signé
   - Chrome: Cliquer "Avancé" → "Continuer"
   - Firefox: "Avancé" → "Accepter le risque"

### Étape 2.2: Authentification

**Login**: Votre username admin DSM (ex: `admin`)
**Password**: Votre password admin DSM

**Note**: Seuls les utilisateurs du groupe `administrators` peuvent se connecter

### Étape 2.3: Vérifications Interface

- [ ] Page de login s'affiche correctement
- [ ] Login réussit avec identifiants DSM
- [ ] Dashboard MineOS s'affiche
- [ ] Pas d'erreurs JavaScript dans la console (F12)
- [ ] Menu latéral fonctionne
- [ ] Onglets accessibles (Servers, Backups, etc.)

---

## 🎮 Phase 3: Test Création Serveur (20 min)

### Étape 3.1: Vérifier Java

Dans l'interface MineOS:
1. Aller dans **Dashboard** ou **Settings**
2. Vérifier que Java est détecté
3. Si Java absent: installer via Package Center DSM

### Étape 3.2: Télécharger Profils Serveurs

1. Dans MineOS, aller dans **Profiles** (ou similaire)
2. Cliquer **Update Profiles** ou **Fetch Profiles**
3. Attendre que les profils se téléchargent (30-60 sec)
4. Vérifier que les profils apparaissent:
   - Mojang (Vanilla)
   - Forge
   - Paper
   - Spigot
   - FTB (modpacks)

### Étape 3.3: Créer un Serveur Vanilla de Test

**Configuration**:
- **Nom**: `test-vanilla`
- **Type**: Mojang Official
- **Version**: 1.20.1 (ou dernière version stable)
- **Mémoire**: 1024 MB (ou 2048 MB si RAM disponible)
- **Port**: 25565 (défaut)

**Étapes**:
1. Cliquer **Create New Server**
2. Remplir les informations
3. Accepter EULA Minecraft
4. Cliquer **Create**
5. Attendre téléchargement du server.jar (1-2 min)

**Vérifications**:
```bash
# Sur le NAS via SSH
ls -la /volume1/minecraft/servers/test-vanilla/
# Doit contenir: server.jar, server.properties, eula.txt

cat /volume1/minecraft/servers/test-vanilla/eula.txt
# Doit contenir: eula=true
```

### Étape 3.4: Démarrer le Serveur

1. Dans MineOS, sélectionner le serveur `test-vanilla`
2. Cliquer **Start**
3. Observer la console en temps réel
4. Attendre "Done!" dans la console (~1-3 min pour première génération monde)

**Vérifications SSH**:
```bash
# Vérifier session screen
sudo -u mineos screen -list
# Doit afficher: mc-test-vanilla

# Vérifier processus Java
ps aux | grep test-vanilla
# Doit afficher le processus java

# Vérifier port
sudo netstat -tlnp | grep 25565
# Doit afficher :25565 LISTEN
```

### Étape 3.5: Tester la Console

Dans MineOS:
1. Aller dans l'onglet **Console**
2. Taper la commande: `list`
3. Appuyer Entrée
4. Vérifier que la réponse apparaît (ex: "There are 0/20 players online")

**Autres commandes à tester**:
- `help` - Liste des commandes
- `say Hello from MineOS!` - Message broadcast
- `whitelist list` - Liste whitelist

### Étape 3.6: Tester depuis Client Minecraft

**Si vous avez Minecraft Java Edition**:
1. Lancer Minecraft Java Edition
2. Version: 1.20.1 (celle du serveur)
3. Multijoueur → Ajouter serveur
4. Adresse: `<NAS_IP>:25565`
5. Tenter connexion

**Résultat attendu**: Connexion réussie au serveur

### Étape 3.7: Arrêter le Serveur

1. Dans MineOS, cliquer **Stop**
2. Observer la console: doit afficher "Saving..." puis arrêt
3. Vérifier statut passe à "Stopped"

**Vérifications**:
```bash
# Processus Java doit avoir disparu
ps aux | grep test-vanilla | grep -v grep
# Ne doit rien afficher

# Screen session doit avoir disparu
sudo -u mineos screen -list | grep test-vanilla
# Ne doit rien afficher
```

---

## 💾 Phase 4: Test Backups (15 min)

### Étape 4.1: Backup Manuel

1. Serveur doit être **arrêté**
2. Aller dans **Backups** ou **Archives**
3. Sélectionner `test-vanilla`
4. Cliquer **Create Backup** ou **Archive**
5. Attendre création (~10-60 sec selon taille monde)

**Vérifications SSH**:
```bash
# Vérifier archive créée
ls -lh /volume1/minecraft/archive/test-vanilla/
# Doit contenir: server-test-vanilla_YYYY-MM-DD_HH:MM:SS.tgz

# Ou vérifier backup incrémental si rdiff-backup disponible
ls -la /volume1/minecraft-backups/test-vanilla/
```

### Étape 4.2: Tester Restauration

**ATTENTION**: Ceci va remplacer le monde actuel !

1. Dans MineOS, aller dans **Restore**
2. Sélectionner le backup créé
3. Confirmer restauration
4. Attendre extraction

**Vérification**: Monde restauré à l'état du backup

---

## 📊 Phase 5: Test Monitoring (10 min)

### Étape 5.1: Monitoring Temps Réel

1. Démarrer le serveur `test-vanilla`
2. Observer le **Dashboard**
3. Vérifier que les métriques s'affichent:
   - État serveur: Running
   - Joueurs en ligne: 0/20
   - Utilisation CPU
   - Utilisation RAM
   - Uptime

### Étape 5.2: Logs DSM

```bash
# Vérifier logs MineOS
sudo tail -50 /var/packages/MineOS/var/mineos.log
# Doit contenir les actions récentes

# Vérifier DSM Log Center (via interface web DSM)
# DSM → Log Center → Filtre: MineOS
# Doit afficher les événements (start, stop, etc.)
```

---

## 🔧 Phase 6: Tests Avancés (Optionnel)

### Test Multi-Serveurs

1. Créer 2-3 serveurs supplémentaires
2. Démarrer tous simultanément
3. Vérifier qu'ils fonctionnent tous

### Test Scheduled Backup

1. Aller dans **Scheduled Tasks**
2. Créer tâche: Backup tous les jours à une heure précise
3. Vérifier que la tâche est enregistrée

### Test Reverse Proxy

1. DSM → Control Panel → Login Portal → Advanced
2. Créer règle reverse proxy:
   - Source: `mineos.local` (ou votre domaine)
   - Destination: `localhost:8443`
   - Enable WebSocket: ✅
3. Tester accès via le reverse proxy

---

## 📝 Checklist Complète des Tests

### Installation (Phase 1)
- [ ] SPK installé sans erreur
- [ ] Service démarre automatiquement
- [ ] Utilisateur `mineos` créé
- [ ] Répertoires créés avec bonnes permissions
- [ ] Port 8443 en écoute
- [ ] Tests automatisés PASS

### Interface Web (Phase 2)
- [ ] Page accessible via HTTPS
- [ ] Login admin DSM fonctionne
- [ ] Dashboard s'affiche
- [ ] Pas d'erreurs console

### Serveurs (Phase 3)
- [ ] Profils téléchargés
- [ ] Serveur vanilla créé
- [ ] Java détecté correctement
- [ ] Serveur démarre
- [ ] Console temps réel fonctionne
- [ ] Commandes console marchent
- [ ] Connexion client Minecraft OK (si testé)
- [ ] Arrêt gracieux fonctionne

### Backups (Phase 4)
- [ ] Backup manuel créé
- [ ] Archive présente sur disque
- [ ] Restauration fonctionne (si testée)

### Monitoring (Phase 5)
- [ ] Métriques s'affichent
- [ ] Logs accessibles
- [ ] DSM Log Center montre événements

---

## 🐛 Problèmes Courants et Solutions

### Problème: Service ne démarre pas

**Diagnostic**:
```bash
sudo synopkg status MineOS
sudo cat /var/log/packages/MineOS.log
sudo cat /var/packages/MineOS/var/mineos.log
```

**Solutions**:
- Vérifier permissions: `sudo chown -R mineos:mineos /volume1/minecraft/`
- Vérifier Node.js: `ls -la /var/packages/MineOS/target/nodejs/bin/node`
- Redémarrer: `sudo synopkg restart MineOS`

### Problème: Port 8443 inaccessible

**Diagnostic**:
```bash
sudo netstat -tlnp | grep 8443
sudo iptables -L | grep 8443  # Vérifier firewall
```

**Solutions**:
- Vérifier firewall DSM: Control Panel → Security → Firewall
- Autoriser port 8443
- Essayer depuis le réseau local directement (pas via internet)

### Problème: Java non détecté

**Solution**:
1. Package Center → Rechercher "Java"
2. Installer Java 11 ou Java 17
3. Redémarrer MineOS: `sudo synopkg restart MineOS`
4. Vérifier: `java -version`

### Problème: Login échoue

**Vérifications**:
- Utiliser username admin DSM (pas "mineos")
- Utiliser password admin DSM
- Vérifier que user est dans groupe `administrators`
- Voir logs: `/var/packages/MineOS/var/mineos.log`

### Problème: Serveur Minecraft ne démarre pas

**Diagnostic**:
```bash
# Vérifier Java
java -version

# Vérifier logs serveur
sudo cat /volume1/minecraft/servers/<nom>/logs/latest.log

# Vérifier permissions
sudo ls -la /volume1/minecraft/servers/<nom>/
```

**Solutions**:
- Installer Java si manquant
- Vérifier EULA acceptée
- Vérifier port disponible
- Vérifier mémoire suffisante

---

## 📊 Rapport de Test

**À remplir après les tests**:

### Informations Système
- NAS modèle: ______________
- DSM version: ______________
- Architecture: ______________
- RAM totale: ______________
- Java version: ______________

### Résultats Tests
- [ ] ✅ Installation: PASS / ❌ FAIL
- [ ] ✅ Interface web: PASS / ❌ FAIL
- [ ] ✅ Création serveur: PASS / ❌ FAIL
- [ ] ✅ Start/stop serveur: PASS / ❌ FAIL
- [ ] ✅ Console temps réel: PASS / ❌ FAIL
- [ ] ✅ Backups: PASS / ❌ FAIL
- [ ] ✅ Monitoring: PASS / ❌ FAIL

### Bugs Trouvés
1. _______________
2. _______________
3. _______________

### Notes
_______________
_______________
_______________

---

## ✅ Si Tous les Tests Passent

**Félicitations ! MineOS-DSM fonctionne correctement sur votre NAS.**

**Prochaines étapes**:
1. Utiliser pour vrais serveurs Minecraft
2. Configurer backups automatiques
3. Inviter joueurs à se connecter
4. Monitorer performances
5. Rapporter bugs éventuels

**Documentation utile**:
- `docs/installation-guide.md` - Guide complet
- `INSTALLATION_TESTS.md` - Tests détaillés
- `PROJECT_STATUS.md` - État du projet

---

## 📞 Besoin d'Aide?

**Logs à consulter**:
```bash
# Logs MineOS
sudo tail -f /var/packages/MineOS/var/mineos.log

# Logs DSM package
sudo cat /var/log/packages/MineOS.log

# Logs serveur Minecraft
sudo cat /volume1/minecraft/servers/<nom>/logs/latest.log
```

**Commandes diagnostics**:
```bash
# Status complet
sudo synopkg status MineOS
ps aux | grep mineos
sudo netstat -tlnp | grep -E '8443|25565'

# Informations système
cat /etc.defaults/VERSION
uname -a
free -h
df -h
```

---

**Bonne chance pour les tests ! 🚀**

**Dernière mise à jour**: 17 novembre 2025
**Version package**: MineOS_geminilake-dsm70_20251117.spk
