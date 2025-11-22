# Ajout du Support Mohist - MineOS
**Date:** 2025-11-18
**Version SPK:** MineOS_geminilake-dsm70_20251118.spk (v3)
**Type:** Nouvelle fonctionnalité

## Qu'est-ce que Mohist ?

**Mohist** est un serveur Minecraft hybride qui combine :
- ✅ **Forge** - Support des mods Minecraft Forge
- ✅ **Bukkit/Spigot** - Support des plugins Bukkit et Spigot

C'est la solution idéale pour les serveurs qui veulent utiliser **à la fois des mods ET des plugins** sur le même serveur.

### Avantages de Mohist

1. **Compatibilité Hybride**
   - Utilisez vos mods Forge favoris
   - Ajoutez des plugins Bukkit/Spigot pour la gestion
   - Un seul serveur pour tout

2. **Versions Supportées**
   - Minecraft 1.7.10
   - Minecraft 1.12.2
   - Minecraft 1.16.5
   - Minecraft 1.18.2
   - Minecraft 1.19.2
   - Minecraft 1.19.4
   - Minecraft 1.20.1
   - Minecraft 1.20.2
   - Minecraft 1.20.6
   - Minecraft 1.21.4

3. **Mises à Jour Automatiques**
   - Téléchargement des derniers builds via API
   - Builds stables et testés
   - Compatible avec MineOS

### Site Officiel
- **Web:** https://mohistmc.com/
- **Documentation:** https://docs.mohistmc.com/
- **Discord:** https://discord.gg/mohistmc

## Implémentation dans MineOS

### Nouveau Fichier de Profil

**Emplacement:** `mineos-node/profiles.d/mohist.js`

**Fonctionnalités:**
- Récupère automatiquement les versions disponibles depuis l'API Mohist v2
- Construit les URLs de téléchargement pour chaque version
- Vérifie si les fichiers sont déjà téléchargés
- Intégration complète avec l'interface web MineOS

### API Utilisée

**Endpoint API:**
```
GET https://mohistmc.com/api/v2/projects/mohist
```

**Réponse:**
```json
{
  "versions": [
    "1.7.10",
    "1.12.2",
    "1.16.5",
    "1.18.2",
    "1.19.2",
    "1.19.4",
    "1.20.1",
    "1.20.2",
    "1.20.6",
    "1.21.4"
  ]
}
```

**URL de Téléchargement:**
```
https://mohistmc.com/api/v2/projects/mohist/{version}/builds/latest/download
```

**Exemple:**
```
https://mohistmc.com/api/v2/projects/mohist/1.20.1/builds/latest/download
→ Télécharge: mohist-1.20.1-b562929a-server.jar
```

## Utilisation dans MineOS

### 1. Créer un Nouveau Serveur

Dans l'interface web MineOS :

1. **Aller à "Create New Server"**
2. **Sélectionner "Mohist" dans la liste des profils**
3. **Choisir la version Minecraft désirée**
   - Exemple: "Mohist for Minecraft 1.20.1 (Forge + Bukkit/Spigot)"
4. **Télécharger le JAR**
   - MineOS téléchargera automatiquement le dernier build
5. **Créer le serveur**

### 2. Ajouter des Mods et Plugins

**Structure des dossiers:**
```
/votre-serveur-mohist/
├── mohist-1.20.1-server.jar    # Le serveur Mohist
├── mods/                        # Placez vos mods Forge ici
│   ├── mod1.jar
│   └── mod2.jar
├── plugins/                     # Placez vos plugins Bukkit/Spigot ici
│   ├── plugin1.jar
│   └── plugin2.jar
├── world/                       # Votre monde
└── server.properties            # Configuration
```

**Important:**
- Les **mods Forge** vont dans `/mods/`
- Les **plugins Bukkit/Spigot** vont dans `/plugins/`
- Assurez-vous que les mods et plugins sont compatibles avec votre version de Minecraft

### 3. Démarrer le Serveur

1. Sélectionner votre serveur Mohist dans la liste
2. Cliquer sur "Start"
3. Surveiller les logs pour vérifier le chargement des mods et plugins

## Exemples de Configurations

### Serveur Modpack + Gestion

**Objectif:** Serveur avec mods + gestion administrative

**Mods Forge:**
- Biomes O' Plenty
- Tinkers' Construct
- Applied Energistics 2
- JourneyMap

**Plugins Bukkit/Spigot:**
- EssentialsX (commandes /home, /tpa, etc.)
- WorldEdit (édition de monde)
- CoreProtect (rollback/anti-griefing)
- LuckPerms (permissions)

### Serveur Aventure + Économie

**Objectif:** Serveur d'aventure avec économie

**Mods Forge:**
- Twilight Forest
- Ice and Fire: Dragons
- Mowzie's Mobs

**Plugins Bukkit/Spigot:**
- Vault (API économie)
- ChestShop (magasins)
- mcMMO (RPG skills)
- Dynmap (carte web)

## Fichiers Modifiés

```
mineos-node/profiles.d/
└── mohist.js  (NOUVEAU)  - Profil serveur Mohist
```

## Code du Profil

**Caractéristiques techniques:**

- **Group:** `mohist`
- **Type:** `release`
- **Request Method:** JSON API
- **User-Agent:** `MineOS-Node`
- **Download Method:** Direct download via API
- **Filename Pattern:** `mohist-{version}-server.jar`

**Gestion des erreurs:**
- Try-catch pour parser les réponses API
- Validation de la structure de réponse
- Logs d'erreur détaillés
- Fallback gracieux si l'API est indisponible

## Compatibilité

### Versions Minecraft Supportées

| Version MC | Support Mohist | Forge | Plugins |
|-----------|----------------|-------|---------|
| 1.7.10    | ✅ Oui         | ✅    | ✅      |
| 1.12.2    | ✅ Oui         | ✅    | ✅      |
| 1.16.5    | ✅ Oui         | ✅    | ✅      |
| 1.18.2    | ✅ Oui         | ✅    | ✅      |
| 1.19.2    | ✅ Oui         | ✅    | ✅      |
| 1.19.4    | ✅ Oui         | ✅    | ✅      |
| 1.20.1    | ✅ Oui         | ✅    | ✅      |
| 1.20.2    | ✅ Oui         | ✅    | ✅      |
| 1.20.6    | ✅ Oui         | ✅    | ✅      |
| 1.21.4    | ✅ Oui         | ✅    | ✅      |

### DSM Compatibility

- ✅ Synology DSM 7.x
- ✅ Toutes architectures (geminilake, apollolake, etc.)
- ✅ MineOS Web UI
- ✅ Node.js 14.21.3

## Installation du SPK

### Nouveau Package
```
Fichier: MineOS_geminilake-dsm70_20251118.spk (v3)
SHA256: 22088c2d16ee1c9f796cc92f8e4d5a9cf07d0e11bfa82e9e274204c180752eaa
Taille: 43M
```

### Procédure d'Installation

```bash
# 1. Transférer le SPK
scp /home/gilles/ProjetSPK/Mineos/MineOS_geminilake-dsm70_20251118.spk Gilles@ServeurNAS:/tmp/

# 2. Désinstaller l'ancienne version (si installée)
sudo synopkg stop mineos
sudo synopkg uninstall mineos

# 3. Installer la nouvelle version
sudo synopkg install /tmp/MineOS_geminilake-dsm70_20251118.spk
sudo synopkg start mineos

# 4. Accéder à l'interface web
# https://votre-nas-ip:8443
```

### Vérification

Après installation, dans l'interface MineOS :

1. Aller à "Downloadable Profiles"
2. Vérifier que **"Mohist"** apparaît dans la liste
3. Cliquer sur "Mohist" pour voir les versions disponibles
4. Vous devriez voir toutes les versions Minecraft supportées

## Profils Serveurs Disponibles

Après cette mise à jour, MineOS supporte maintenant :

### Serveurs Vanilla/Modifiés
- ✅ **Mojang** - Serveur officiel Vanilla
- ✅ **Spigot** - Serveur optimisé avec plugins
- ✅ **Paper** - Spigot optimisé (performance)
- ✅ **BungeeCord** - Proxy multi-serveurs

### Serveurs avec Mods
- ✅ **Forge** - Mods Forge uniquement
- ✅ **Mohist** - **NOUVEAU** Forge + Plugins (hybride)
- ✅ **SpongeVanilla** - API Sponge pour mods/plugins

### Modpacks
- ✅ **FTB** - Feed The Beast modpacks
- ✅ **FTB Legacy** - Anciens modpacks FTB

### Serveurs Alternatifs
- ✅ **Cuberite** - Serveur C++ léger
- ✅ **Nukkit** - Serveur Bedrock Edition
- ✅ **Bedrock Server** - Serveur officiel Bedrock

## Avantages de Mohist vs Autres Solutions

### Mohist vs Forge Seul

| Fonctionnalité | Forge | Mohist |
|---------------|-------|--------|
| Mods Forge | ✅ | ✅ |
| Plugins Bukkit | ❌ | ✅ |
| Permissions (LuckPerms) | ❌ | ✅ |
| Économie (Vault) | ❌ | ✅ |
| Protection (WorldGuard) | ❌ | ✅ |
| Performance | Bonne | Bonne |

### Mohist vs Spigot Seul

| Fonctionnalité | Spigot | Mohist |
|---------------|--------|--------|
| Plugins Bukkit | ✅ | ✅ |
| Mods Forge | ❌ | ✅ |
| Contenu moddé | ❌ | ✅ |
| Optimisations | ✅ | ✅ |
| Performance | Excellente | Bonne |

**Conclusion:** Mohist est le choix parfait pour les serveurs qui veulent **le meilleur des deux mondes**.

## Ressources Additionnelles

### Documentation Mohist
- **Installation:** https://docs.mohistmc.com/getting-started/installation
- **Configuration:** https://docs.mohistmc.com/configuration
- **Compatibilité Mods:** https://docs.mohistmc.com/mods/compatibility
- **Compatibilité Plugins:** https://docs.mohistmc.com/plugins/compatibility

### Support
- **Discord Mohist:** https://discord.gg/mohistmc
- **GitHub Issues:** https://github.com/MohistMC/Mohist/issues
- **Wiki:** https://github.com/MohistMC/Mohist/wiki

### Avertissements

⚠️ **Important:**
1. Tous les mods Forge ne sont pas 100% compatibles avec Mohist
2. Tous les plugins Bukkit/Spigot ne sont pas 100% compatibles avec Mohist
3. Testez toujours vos mods et plugins avant de les utiliser en production
4. Consultez la liste de compatibilité sur https://docs.mohistmc.com/

---

**Auteur:** Claude Code
**Projet:** MineOS pour Synology DSM
**Site:** https://github.com/hexparrot/mineos-node
