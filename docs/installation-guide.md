# Guide d'Installation MineOS pour Synology DSM 7.x

## Prérequis
- **NAS Synology** compatible: DS920+ (geminilake) ou similaire
- **DSM 7.0** ou supérieur (testé sur DSM 7.2)
- **Espace disque**: Minimum 500MB pour l'application + espace pour serveurs Minecraft
- **RAM**: Minimum 2GB recommandés (plus pour serveurs Minecraft)
- **Accès**: Compte admin DSM

## Étape 1: Transfert du Package SPK

### Option A: Via Interface Web DSM
1. Télécharger le fichier SPK sur votre ordinateur local
2. Ouvrir **Package Center** dans DSM
3. Cliquer sur **Installation manuelle**
4. Sélectionner le fichier `MineOS_geminilake-dsm70_*.spk`
5. Suivre l'assistant d'installation

### Option B: Via SSH/SCP
```bash
# Depuis votre machine de développement
scp MineOS_geminilake-dsm70_20251116_v2.spk admin@YOUR_NAS_IP:/tmp/

# Se connecter au NAS
ssh admin@YOUR_NAS_IP

# Installer le package
sudo synopkg install /tmp/MineOS_geminilake-dsm70_20251116_v2.spk

# Démarrer le service
sudo synopkg start MineOS
```

## Étape 2: Vérification de l'Installation

### Vérifier le statut du service
```bash
sudo synopkg status MineOS
# Attendu: package status: [run]
```

### Vérifier les répertoires créés
```bash
# Répertoires de l'application
ls -la /var/packages/MineOS/

# Répertoires de données
ls -la /volume1/minecraft/
ls -la /volume1/minecraft-backups/
```

### Vérifier l'utilisateur système
```bash
id mineos
# Attendu: uid=xxx(mineos) gid=xxx(mineos) groups=xxx(mineos)
```

### Vérifier le port
```bash
netstat -tlnp | grep 8443
# OU
ss -tlnp | grep 8443
# Attendu: Port 8443 en écoute
```

## Étape 3: Accès à l'Interface Web

1. Ouvrir un navigateur web
2. Accéder à: `https://YOUR_NAS_IP:8443`
3. Accepter le certificat auto-signé (avertissement normal pour certificat local)
4. Se connecter avec vos **identifiants admin DSM**

## Étape 4: Configuration Initiale

### Sécurité
- Seuls les utilisateurs du groupe `administrators` peuvent se connecter
- L'authentification utilise le système DSM (synouser)

### Répertoires par défaut
- **Serveurs Minecraft**: `/volume1/minecraft/servers/`
- **Sauvegardes**: `/volume1/minecraft-backups/`
- **Configuration**: `/var/packages/MineOS/etc/mineos.conf`

## Dépannage

### Le service ne démarre pas
```bash
# Vérifier les logs
sudo cat /var/log/packages/MineOS.log
sudo cat /var/packages/MineOS/var/mineos.log

# Vérifier les permissions
ls -la /var/packages/MineOS/target/
```

### Port 8443 déjà utilisé
```bash
# Vérifier quel processus utilise le port
sudo netstat -tlnp | grep 8443

# Modifier le port dans la configuration (si nécessaire)
sudo vim /var/packages/MineOS/etc/mineos.conf
# Redémarrer le service
sudo synopkg restart MineOS
```

### Problèmes d'authentification
```bash
# Vérifier que l'utilisateur est dans le groupe administrators
sudo synogroup --get administrators

# Vérifier que DSM accepte l'authentification
sudo synouser --auth admin VotreMotDePasse
```

### Interface web inaccessible
```bash
# Vérifier que Node.js fonctionne
ps aux | grep node | grep webui

# Vérifier les logs d'erreur
sudo tail -f /var/packages/MineOS/var/mineos-error.log
```

## Désinstallation

### Préserver les données (recommandé)
```bash
# Via Package Center: cliquer "Désinstaller"
# Les données dans /volume1/minecraft/ seront PRÉSERVÉES

# OU via SSH
sudo synopkg uninstall MineOS
```

### Suppression complète des données
```bash
# Désinstaller le package
sudo synopkg uninstall MineOS

# Supprimer manuellement les données (ATTENTION: irréversible!)
sudo rm -rf /volume1/minecraft/
sudo rm -rf /volume1/minecraft-backups/
```

## Prochaines Étapes

Une fois installé avec succès:

1. **Créer votre premier serveur Minecraft** (via l'interface web)
2. **Configurer les sauvegardes automatiques**
3. **Consulter la documentation** pour les fonctionnalités avancées

## Support

Pour signaler des problèmes ou obtenir de l'aide:
- Consulter les logs: `/var/log/packages/MineOS.log`
- Vérifier la documentation dans `/var/packages/MineOS/docs/`

## Informations Techniques

- **Version Node.js**: 14.21.3 (incluse)
- **Port par défaut**: 8443 (HTTPS)
- **Protocole**: HTTPS avec certificat auto-signé
- **Authentification**: Intégration DSM (synouser)
- **Utilisateur système**: mineos
- **Architecture**: geminilake, x86_64
