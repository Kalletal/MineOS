# 🚀 MineOS-DSM - Démarrage Rapide

## 📍 Vous êtes ici

Le **MVP (Minimum Viable Product)** de MineOS-DSM est **COMPLET** et prêt pour installation sur votre NAS Synology.

## ⚡ Action Immédiate

### Option 1: Déploiement Automatisé (Recommandé)

```bash
./scripts/deploy-to-nas.sh
```

Ce script interactif va:
1. Vérifier le package SPK
2. Demander l'IP de votre NAS
3. Transférer le SPK
4. Optionnellement installer et démarrer
5. Optionnellement exécuter les tests

### Option 2: Installation Manuelle

```bash
# 1. Transférer le SPK
scp MineOS_geminilake-dsm70_20251116_v2.spk admin@YOUR_NAS_IP:/tmp/

# 2. Installer
ssh admin@YOUR_NAS_IP
sudo synopkg install /tmp/MineOS_geminilake-dsm70_20251116_v2.spk
sudo synopkg start MineOS

# 3. Accéder à l'interface
# Navigateur: https://YOUR_NAS_IP:8443
# Login: vos identifiants admin DSM
```

## 📚 Documentation - Où Aller?

### 🎯 Pour Installer et Tester (VOUS ÊTES ICI)

| Fichier | Description | Quand l'utiliser |
|---------|-------------|------------------|
| **[NEXT_STEPS.md](NEXT_STEPS.md)** | Prochaines étapes détaillées | LIRE EN PREMIER |
| **[INSTALLATION_TESTS.md](INSTALLATION_TESTS.md)** | Guide de test complet | Après installation |
| **[docs/installation-guide.md](docs/installation-guide.md)** | Guide utilisateur | Installation manuelle |

### 📊 Pour Comprendre le Projet

| Fichier | Description |
|---------|-------------|
| **[PROJECT_STATUS.md](PROJECT_STATUS.md)** | État complet du projet |
| **[README.md](README.md)** | Vue d'ensemble générale |
| **[SESSION_SUMMARY_20251117.md](SESSION_SUMMARY_20251117.md)** | Notes de la dernière session |

### 🛠️ Pour les Développeurs

| Fichier | Description |
|---------|-------------|
| **[specs/001-mineos-dsm-adaptation/tasks.md](specs/001-mineos-dsm-adaptation/tasks.md)** | Toutes les 264 tâches |
| **[build-spk.sh](build-spk.sh)** | Script de build |
| **[BUGFIX_20251116.md](BUGFIX_20251116.md)** | Problèmes résolus |

## ✅ Ce Qui Fonctionne (MVP)

- ✅ Installation via Package Center ou SSH
- ✅ Authentification avec identifiants DSM
- ✅ Interface web HTTPS (port 8443)
- ✅ Service start/stop via Package Center
- ✅ Répertoires et permissions automatiques
- ✅ Certificat SSL auto-signé

## 🚧 Ce Qui Vient Ensuite

**APRÈS avoir validé l'installation sur votre NAS**, vous pourrez ajouter:

1. **Gestion serveurs Minecraft** (Phase 4)
   - Création serveurs vanilla/Forge/Paper
   - Console temps réel
   - Monitoring joueurs

2. **Sauvegardes automatiques** (Phase 5)
   - Backups programmés
   - Restauration
   - Rétention automatique

3. **Intégration DSM avancée** (Phase 6)
   - Notifications DSM
   - Reverse proxy
   - Auto-start au boot

## 🆘 Problème?

### Le service ne démarre pas

```bash
# Vérifier les logs
ssh admin@YOUR_NAS
sudo cat /var/log/packages/MineOS.log
sudo cat /var/packages/MineOS/var/mineos.log
```

Consultez **[INSTALLATION_TESTS.md](INSTALLATION_TESTS.md)** section "Dépannage"

### Interface web inaccessible

1. Vérifier que le service est démarré:
   ```bash
   sudo synopkg status MineOS
   ```

2. Vérifier le port:
   ```bash
   sudo netstat -tlnp | grep 8443
   ```

3. Essayer avec l'IP exacte du NAS (pas localhost)

### Problèmes d'authentification

- Utiliser les **identifiants admin DSM** (même username/password que DSM)
- Seuls les utilisateurs du groupe `administrators` peuvent se connecter

## 📋 Checklist Avant de Continuer

Avant de passer à la Phase 4 (Gestion Serveurs), valider:

- [ ] SPK installé sans erreur
- [ ] Service démarre avec `synopkg status MineOS`
- [ ] Port 8443 accessible depuis navigateur
- [ ] Interface web s'affiche correctement
- [ ] Login admin DSM fonctionne
- [ ] Dashboard MineOS visible
- [ ] Logs sans erreurs critiques

**Si tout est ✅ → Continuer avec Phase 4**

**Si problèmes → Consulter INSTALLATION_TESTS.md**

## 🔗 Liens Rapides

### Scripts Utilitaires
- `./scripts/deploy-to-nas.sh` - Déploiement automatisé
- `./scripts/test-installation.sh` - Tests (à copier sur NAS)
- `./build-spk.sh` - Rebuild du package

### Commandes Fréquentes

```bash
# Status du service
ssh admin@NAS "sudo synopkg status MineOS"

# Restart
ssh admin@NAS "sudo synopkg restart MineOS"

# Logs en temps réel
ssh admin@NAS "sudo tail -f /var/packages/MineOS/var/mineos.log"

# Tests automatisés
ssh admin@NAS "sudo bash /tmp/test-installation.sh"
```

## 🎓 Points Importants

1. **NAS Physique Requis**: Ces tests nécessitent un vrai NAS Synology (DS920+ ou compatible)

2. **DSM 7.0+**: Le package est conçu pour DSM 7.x (testé sur 7.2)

3. **Architecture geminilake**: Compatible DS920+, DS1520+, DS1621+, etc.

4. **Port 8443**: Par défaut, peut être changé dans la config

5. **Données Préservées**: Désinstaller ne supprime PAS `/volume1/minecraft/`

## 🎯 Résumé en 3 Étapes

```
1. INSTALLER
   → ./scripts/deploy-to-nas.sh

2. TESTER
   → https://YOUR_NAS:8443
   → Login avec admin DSM

3. VALIDER
   → Tous les tests OK?
   → Continuer Phase 4 (Serveurs Minecraft)
```

---

**Dernière mise à jour**: 17 novembre 2025
**Version MVP**: 1.0.0-1
**Package**: MineOS_geminilake-dsm70_20251116_v2.spk (43 MB)
**Statut**: 🟢 Ready for Testing

---

## 📞 Besoin d'Aide?

1. Consulter **[NEXT_STEPS.md](NEXT_STEPS.md)** pour roadmap détaillée
2. Vérifier **[INSTALLATION_TESTS.md](INSTALLATION_TESTS.md)** pour tests
3. Lire **[PROJECT_STATUS.md](PROJECT_STATUS.md)** pour état complet

**Bonne installation! 🚀**
