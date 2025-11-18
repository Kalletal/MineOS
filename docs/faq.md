# MineOS pour Synology DSM - FAQ (Foire Aux Questions)

## Table des Matières

- [Installation](#installation)
- [Authentification et Accès](#authentification-et-accès)
- [Gestion des Serveurs](#gestion-des-serveurs)
- [Java et Dépendances](#java-et-dépendances)
- [Backups et Restauration](#backups-et-restauration)
- [Performance et Ressources](#performance-et-ressources)
- [Réseau et Sécurité](#réseau-et-sécurité)
- [Dépannage](#dépannage)
- [Mise à Jour et Maintenance](#mise-à-jour-et-maintenance)

---

## Installation

### Q: Sur quels modèles de Synology puis-je installer MineOS ?

**R:** MineOS supporte les architectures suivantes :
- **geminilake** : DS920+, DS720+, DS420+, DS220+
- **apollolake** : DS918+, DS718+, DS218+, DS118
- **x86_64** : DS3617xs, DS916+, et autres modèles x86_64

Les modèles ARM ne sont **pas supportés** en raison des dépendances x86_64.

### Q: Quelle version de DSM est requise ?

**R:** MineOS nécessite **DSM 7.0 ou supérieur**. DSM 7.2+ est recommandé pour les fonctionnalités les plus récentes. DSM 6.x n'est **pas supporté**.

### Q: Comment installer MineOS sur mon NAS ?

**R:** Deux méthodes :
1. **Package Center** (recommandé si disponible) : Ajoutez la source du dépôt puis installez MineOS
2. **Installation manuelle** : Téléchargez le fichier `.spk` correspondant à votre architecture et installez-le via Package Center > Installation manuelle

Consultez [docs/installation-guide.md](installation-guide.md) pour les instructions détaillées.

### Q: L'installation échoue avec "error 313" ou "error 314"

**R:** Ces erreurs indiquent un problème de permissions dans le package SPK :
- **Error 313** : Permissions incorrectes sur les fichiers du package
- **Error 314** : Fichier `syno_signature.asc` manquant

**Solution** : Téléchargez la version la plus récente du SPK. Les builds après le 2025-11-18 ont corrigé ces problèmes.

### Q: Puis-je installer MineOS sur un volume autre que volume1 ?

**R:** Par défaut, MineOS utilise `/volume1/minecraft/`. Vous pouvez modifier ceci dans `/var/packages/MineOS/etc/mineos.conf` en changeant le paramètre `base_directory`, mais cette fonctionnalité n'est pas officiellement supportée dans la v1.0.0.

---

## Authentification et Accès

### Q: Quels sont les identifiants de connexion par défaut ?

**R:** MineOS utilise **vos identifiants DSM**. Il n'y a pas d'identifiants séparés. Utilisez votre nom d'utilisateur et mot de passe Synology.

### Q: Qui peut se connecter à MineOS ?

**R:** Seuls les utilisateurs appartenant au groupe **administrators** de DSM peuvent se connecter. C'est une mesure de sécurité pour protéger la gestion des serveurs Minecraft.

### Q: Comment accéder à l'interface web ?

**R:** Connectez-vous à `https://VOTRE_IP_NAS:8443`

Exemple : `https://192.168.1.50:8443`

### Q: Je reçois un avertissement de certificat SSL

**R:** C'est normal. MineOS génère un certificat SSL auto-signé lors de l'installation. Vous pouvez :
1. Accepter l'exception dans votre navigateur (sûr sur réseau local)
2. Remplacer le certificat par votre propre certificat dans `/var/packages/MineOS/etc/ssl/`
3. Utiliser le reverse proxy DSM avec votre certificat Let's Encrypt

### Q: Puis-je utiliser un sous-domaine (ex: mineos.monnas.com) ?

**R:** Oui ! Utilisez le reverse proxy DSM :
1. Allez dans **Panneau de configuration** > **Portail d'application** > **Reverse Proxy**
2. Créez une nouvelle règle :
   - Source : `mineos.monnas.com` (port 443)
   - Destination : `localhost:8443`
3. Activez les WebSockets

Consultez la section Reverse Proxy dans [installation-guide.md](installation-guide.md).

---

## Gestion des Serveurs

### Q: Quels types de serveurs Minecraft puis-je créer ?

**R:** MineOS supporte de nombreux profils :
- **Vanilla** : Serveur officiel Mojang
- **Paper** : Serveur optimisé avec plugins
- **Spigot** : Serveur avec support plugins
- **Forge** : Serveur moddé
- **Mohist** : Hybride Forge + Paper (mods + plugins)
- **FTB** : Feed The Beast modpacks
- **Bungeecord** : Proxy multi-serveurs
- **Bedrock** : Minecraft Bedrock Edition

### Q: Combien de serveurs puis-je exécuter simultanément ?

**R:** Cela dépend des ressources de votre NAS. En théorie, illimité. En pratique :
- **DS220+** (2GB RAM) : 1-2 serveurs légers
- **DS920+** (4GB RAM) : 3-5 serveurs moyens
- **DS920+** (20GB RAM) : 10+ serveurs

Limitez la mémoire Java de chaque serveur pour éviter les problèmes.

### Q: Comment changer la RAM allouée à un serveur ?

**R:** Dans l'interface web :
1. Sélectionnez le serveur
2. Allez dans **Server Properties** ou **Configuration**
3. Modifiez `Memory Allocation (Java -Xmx)` et `Memory Minimum (Java -Xms)`
4. Redémarrez le serveur

Exemple : `-Xmx2G -Xms1G` alloue 2GB max, 1GB min.

### Q: Le serveur ne démarre pas

**R:** Vérifications :
1. **Java installé ?** MineOS détecte automatiquement Java DSM. Installez un package Java depuis Package Center
2. **EULA accepté ?** Le fichier `eula.txt` doit contenir `eula=true`
3. **Port disponible ?** Le port (défaut 25565) ne doit pas être utilisé par un autre serveur
4. **Permissions ?** Vérifiez les permissions sur `/volume1/minecraft/servers/NOM_SERVEUR/`
5. **Logs ?** Consultez les logs dans la console web ou `/volume1/minecraft/servers/NOM_SERVEUR/logs/`

### Q: Comment me connecter à mon serveur depuis Minecraft ?

**R:** Dans Minecraft, ajoutez un serveur avec :
- **Adresse** : `IP_PUBLIQUE_NAS:PORT` (ex: `monnas.example.com:25565`)
- **Port par défaut** : 25565

**Important** : Configurez le port forwarding sur votre routeur pour exposer le port du serveur.

### Q: Puis-je installer des mods ou plugins ?

**R:** Oui !
- **Mods** (Forge/Mohist) : Placez les fichiers `.jar` dans `/volume1/minecraft/servers/NOM_SERVEUR/mods/`
- **Plugins** (Paper/Spigot/Mohist) : Placez les fichiers `.jar` dans `/volume1/minecraft/servers/NOM_SERVEUR/plugins/`

Redémarrez le serveur après installation.

---

## Java et Dépendances

### Q: Dois-je installer Java manuellement ?

**R:** **Oui**. MineOS ne bundle pas Java. Options :
1. **Package Center** : Installez "Java 8", "Java 11" ou "Java 17" depuis Package Center
2. **Manuel** : Installez Java manuellement et MineOS le détectera automatiquement

### Q: Quelle version de Java dois-je utiliser ?

**R:** Dépend de la version Minecraft :
- **Minecraft 1.16.5 et antérieur** : Java 8
- **Minecraft 1.17 - 1.20.4** : Java 11 ou 17
- **Minecraft 1.20.5+** : Java 17 ou 21

**Recommandation** : Installez Java 17 pour la compatibilité maximale.

### Q: MineOS ne trouve pas Java

**R:** MineOS cherche Java dans plusieurs emplacements :
- `/usr/local/jdk-*/bin/java` (Java DSM Package Center)
- `/usr/bin/java`
- `/opt/bin/java`

**Debug** :
```bash
# Connectez-vous en SSH sur le NAS
which java
java -version
```

Si Java est installé ailleurs, créez un lien symbolique :
```bash
sudo ln -s /CHEMIN/VERS/JAVA/bin/java /usr/local/bin/java
```

### Q: Quelles autres dépendances sont requises ?

**R:** MineOS bundle toutes les dépendances nécessaires :
- Node.js 14.21.3 (inclus)
- rsync (système DSM)
- screen (système DSM)
- rdiff-backup (système DSM)

Aucune installation supplémentaire n'est nécessaire.

---

## Backups et Restauration

### Q: Où sont stockés les backups ?

**R:** `/volume1/minecraft-backups/NOM_SERVEUR/`

Chaque backup contient :
- Archive compressée du monde
- Fichier de métadonnées JSON
- Checksum SHA256

### Q: Comment créer un backup manuel ?

**R:** Dans l'interface web :
1. Sélectionnez le serveur
2. Allez dans l'onglet **Backups**
3. Cliquez sur **Create Backup Now**

### Q: Comment planifier des backups automatiques ?

**R:** Utilisez le planificateur de tâches :
1. Allez dans **Scheduling** ou **Cron Jobs**
2. Créez une nouvelle tâche
3. Sélectionnez le serveur et l'action "backup"
4. Définissez le calendrier (quotidien, hebdomadaire, etc.)

Exemple : Backup quotidien à 3h du matin.

### Q: Combien de temps un backup prend-il ?

**R:** Dépend de la taille du monde :
- **Monde petit** (< 500 MB) : 1-5 minutes
- **Monde moyen** (1-5 GB) : 5-15 minutes
- **Monde très grand** (> 10 GB) : 15-60 minutes

Les backups incrémentaux (rdiff-backup) sont plus rapides après le premier backup complet.

### Q: Comment restaurer un backup ?

**R:** Dans l'interface web :
1. **Arrêtez le serveur** (obligatoire)
2. Allez dans **Backups**
3. Sélectionnez le backup à restaurer
4. Cliquez sur **Restore**
5. Confirmez (un backup pré-restore sera créé automatiquement)

**Attention** : La restauration écrase le monde actuel !

### Q: Puis-je supprimer les vieux backups automatiquement ?

**R:** Oui, configurez une politique de rétention :
1. Dans le planificateur de tâches backup
2. Définissez **Retention** (ex: 7 jours, 30 jours)
3. Les backups plus anciens seront automatiquement supprimés

---

## Performance et Ressources

### Q: Combien de RAM mon NAS doit-il avoir ?

**R:** Recommandations minimales :
- **1 serveur vanilla** : 2GB RAM NAS (1GB pour serveur + 1GB pour DSM)
- **2-3 serveurs moyens** : 4GB RAM NAS
- **5+ serveurs** : 8GB+ RAM NAS

**Upgrade recommandé** : La plupart des NAS Synology acceptent des upgrades RAM.

### Q: Mon serveur lag ou crash

**R:** Solutions :
1. **Augmentez la RAM Java** : `-Xmx2G` → `-Xmx4G`
2. **Réduisez le nombre de joueurs** : Éditez `max-players` dans server.properties
3. **Optimisez les paramètres** : `view-distance=8` (au lieu de 10+)
4. **Utilisez Paper** : Plus optimisé que Vanilla
5. **Pré-générez le monde** : Utilisez des plugins de pre-gen
6. **Monitorer les ressources** : Dashboard MineOS > System Info

### Q: Puis-je limiter la RAM/CPU d'un serveur ?

**R:**
- **RAM** : Oui, via `-Xmx` dans la configuration serveur
- **CPU** : Limité dans v1.0.0, support cgroups prévu pour v1.1.0

### Q: Comment monitorer les performances ?

**R:** MineOS affiche en temps réel :
- Utilisation RAM du serveur
- CPU (système complet)
- Nombre de joueurs connectés
- Statut up/down

Dashboard système : CPU/RAM/Disque du NAS complet.

---

## Réseau et Sécurité

### Q: Quel port dois-je ouvrir sur mon routeur ?

**R:** Pour chaque serveur Minecraft :
- **Port serveur** : 25565 (défaut), ou le port défini dans server.properties
- **Protocole** : TCP et UDP

**MineOS Web UI** (optionnel, pour accès externe) :
- **Port** : 8443
- **Protocole** : TCP (HTTPS)

**Sécurité** : N'exposez que les ports serveurs Minecraft. Gardez 8443 en local ou derrière VPN.

### Q: Comment sécuriser mon installation ?

**R:** Bonnes pratiques :
1. **N'exposez pas le port 8443** à Internet (utilisez VPN ou réseau local uniquement)
2. **Utilisez des mots de passe forts** pour DSM
3. **Activez 2FA** sur DSM si disponible
4. **Mettez à jour DSM** régulièrement
5. **Activez le pare-feu DSM** et limitez l'accès SSH
6. **Utilisez whitelist** pour les serveurs Minecraft (`white-list=true`)

### Q: Mon serveur est DDoS / attaqué

**R:** Protection :
1. **Utilisez Bungeecord** avec protection anti-bot
2. **Plugins anti-DDoS** : Installe des plugins comme AntiBot (Paper/Spigot)
3. **Cloudflare Spectrum** : Protège votre IP
4. **Limits de connexion** : `max-players`, rate limiting
5. **IP Whitelisting** : Limitez les IPs autorisées au niveau firewall DSM

---

## Dépannage

### Q: L'interface web ne charge pas / ERR_CONNECTION_REFUSED

**R:** Vérifications :
1. **Service démarré ?** Package Center > MineOS > Vérifiez qu'il est en cours d'exécution
2. **Port 8443 libre ?** `netstat -tuln | grep 8443` en SSH
3. **Pare-feu DSM ?** Panneau de configuration > Sécurité > Firewall
4. **Logs** : Consultez `/var/packages/MineOS/var/webui.log`

Redémarrez le service : Package Center > MineOS > Arrêter > Démarrer

### Q: Erreur "Authentication failed" lors du login

**R:** Causes possibles :
1. **Mauvais identifiants** : Vérifiez nom d'utilisateur/mot de passe DSM
2. **Utilisateur pas administrateur** : Ajoutez l'utilisateur au groupe `administrators`
3. **Problème PAM** : Vérifiez les logs : `/var/log/auth.log` ou syslog DSM

### Q: Console serveur ne s'affiche pas / ne se met pas à jour

**R:** Solutions :
1. **Rafraîchissez la page** (F5)
2. **WebSocket bloqué ?** Vérifiez la console navigateur (F12) pour erreurs WebSocket
3. **Reverse proxy mal configuré** : Activez WebSocket dans la config reverse proxy
4. **Screen session morte** : Redémarrez le serveur

### Q: "Permission denied" lors de la création de serveur

**R:** Problème de permissions :
```bash
# En SSH sur le NAS
sudo chown -R mineos:mineos /volume1/minecraft/
sudo chmod -R 750 /volume1/minecraft/
```

### Q: Le service ne démarre pas après mise à jour DSM

**R:** Reconstruction des dépendances :
1. Arrêtez MineOS
2. Réinstallez le package SPK (réinstallation détecte les fichiers existants)
3. Ou :
```bash
sudo /var/packages/MineOS/scripts/start-stop-status start
# Consultez les logs
tail -f /var/packages/MineOS/var/webui.log
```

---

## Mise à Jour et Maintenance

### Q: Comment mettre à jour MineOS vers une nouvelle version ?

**R:** Via Package Center :
1. Téléchargez le nouveau fichier `.spk`
2. Package Center > MineOS > Action > Mettre à jour manuellement
3. Sélectionnez le nouveau `.spk`
4. La mise à jour préserve automatiquement vos serveurs et configuration

**Automatique** : Les serveurs seront arrêtés avant mise à jour, et redémarrés après.

### Q: Mes serveurs/backups seront-ils conservés lors d'une mise à jour ?

**R:** **Oui**, absolument ! Les données dans `/volume1/minecraft/` sont **toujours préservées** :
- Serveurs
- Backups
- Configuration cron
- Logs

Seuls les binaires dans `/var/packages/MineOS/` sont remplacés.

### Q: Comment désinstaller MineOS ?

**R:** Package Center > MineOS > Désinstaller

**Par défaut** : Les serveurs dans `/volume1/minecraft/` sont **préservés**.

**Suppression complète** : Supprimez manuellement `/volume1/minecraft/` et `/volume1/minecraft-backups/` après désinstallation.

### Q: Puis-je réinstaller MineOS après désinstallation ?

**R:** Oui ! MineOS détecte automatiquement les serveurs existants dans `/volume1/minecraft/` lors de la réinstallation.

### Q: Comment migrer vers un nouveau NAS ?

**R:** Méthode recommandée :
1. **Sauvegardez** `/volume1/minecraft/` et `/volume1/minecraft-backups/`
2. Sur le nouveau NAS :
   - Installez MineOS
   - Arrêtez le service
   - Copiez les répertoires sauvegardés vers `/volume1/`
   - Ajustez les permissions : `chown -R mineos:mineos /volume1/minecraft/`
   - Démarrez le service
3. Les serveurs apparaîtront automatiquement dans l'interface

---

## Questions Avancées

### Q: Puis-je modifier le code source de MineOS ?

**R:** Oui ! MineOS est open-source. Les fichiers sont dans :
- `/var/packages/MineOS/target/mineos-node/` (code backend)
- `/var/packages/MineOS/target/mineos-node/html/` (frontend)

**Attention** : Les modifications seront écrasées lors des mises à jour.

### Q: Comment accéder aux logs système ?

**R:** Plusieurs emplacements :
- **Web UI logs** : `/var/packages/MineOS/var/webui.log`
- **Serveur logs** : `/volume1/minecraft/servers/NOM_SERVEUR/logs/latest.log`
- **Syslog DSM** : Panneau de configuration > Centre de journalisation > filtre "MineOS"
- **Installation logs** : `/var/log/packages/MineOS.log`

### Q: Puis-je utiliser MineOS avec Docker ?

**R:** MineOS lui-même n'est **pas** containerisé dans v1.0.0 (package SPK natif). Support Docker prévu pour v1.1.0.

Les serveurs Minecraft peuvent potentiellement tourner dans des conteneurs, mais ce n'est pas supporté officiellement.

### Q: Comment contribuer au projet ?

**R:** MineOS-DSM est open-source :
1. Forkez le repository GitHub
2. Créez une branche feature
3. Soumettez une Pull Request

Consultez CONTRIBUTING.md pour les guidelines (si disponible).

---

## Support et Communauté

### Q: Où obtenir de l'aide ?

**R:** Ressources disponibles :
1. **Documentation** : [docs/installation-guide.md](installation-guide.md)
2. **GitHub Issues** : Rapportez les bugs sur le repository
3. **Logs** : Fournissez toujours les logs lors d'une demande d'aide

### Q: Comment reporter un bug ?

**R:** Sur GitHub Issues, incluez :
1. **Version** : MineOS version, DSM version, modèle NAS
2. **Description** : Problème exact et étapes pour reproduire
3. **Logs** : Copiez les logs pertinents (webui.log, serveur logs)
4. **Capture d'écran** : Si applicable

### Q: Ce projet est-il maintenu ?

**R:** Oui, actif à partir de novembre 2025. Consultez CHANGELOG.md pour l'historique des releases.

---

**Version FAQ** : 1.0.0 (2025-11-18)
**Correspond à** : MineOS v1.0.0-DSM1

Pour plus d'informations, consultez la [documentation complète](installation-guide.md).
