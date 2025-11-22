# Integration Node.js 14.21.3 dans MineOS SPK - 2025-11-16

## Problème identifié

Le package MineOS SPK précédent (2.9M) ne contenait pas Node.js, causant l'échec du démarrage du service car le script `start-stop-status` cherche Node.js dans `/var/packages/mineos/target/bin/node`.

### Diagnostic initial
```bash
# Sur le NAS après installation
root@ServeurNAS:/tmp# ls -la /var/packages/mineos/target/bin/ 2>/dev/null
No bin directory

root@ServeurNAS:/tmp# which node
/usr/local/bin/node

root@ServeurNAS:/tmp# node --version
v20.19.5
```

Le système avait Node.js v20 installé globalement, mais MineOS nécessite Node.js 14.x selon les spécifications du projet.

## Solution mise en œuvre

### 1. Téléchargement de Node.js 14.21.3

Création du script `scripts/download-nodejs.sh` qui :
- Télécharge Node.js v14.21.3 (dernière version LTS de la branche 14.x)
- URL: https://nodejs.org/dist/v14.21.3/node-v14.21.3-linux-x64.tar.gz
- Extrait les binaires dans `build/nodejs_bin/`
- Vérifie l'exécutabilité et la version

### 2. Modification du Makefile spksrc

Fichier: `build/spksrc/spk/mineos/Makefile`

**Modifications principales:**
- Désactivation de `DEPENDS = cross/node-v14` (ligne 48) pour éviter la compilation via spksrc
- Création des répertoires `bin/` et `lib/` dans `STAGING_DIR` (lignes 72-73)
- Copie de Node.js pré-téléchargé dans la cible `mineos_install` (lignes 100-107):
  ```makefile
  @$(MSG) "Copying Node.js 14.21.3 binaries"
  @cp -r $(CURDIR)/../../../../build/nodejs_bin/bin/* $(STAGING_DIR)/bin/
  @cp -r $(CURDIR)/../../../../build/nodejs_bin/lib/* $(STAGING_DIR)/lib/ 2>/dev/null || true
  @chmod 755 $(STAGING_DIR)/bin/node
  @chmod 755 $(STAGING_DIR)/bin/npm 2>/dev/null || true
  @chmod 755 $(STAGING_DIR)/bin/npx 2>/dev/null || true
  ```
- Ajustement des permissions dans `mineos_post_copy` (ligne 123):
  - Exclusion de `/bin/*` lors de la réinitialisation des permissions à 644
  - Correction explicite des permissions de tous les binaires à 755

### 3. Modification du script build-spk.sh

**Ajouts:**
- Vérification et téléchargement automatique de Node.js (lignes 87-94):
  ```bash
  if [ ! -f "${SCRIPT_DIR}/build/nodejs_bin/bin/node" ]; then
      print_step "Downloading Node.js 14.21.3..."
      "${SCRIPT_DIR}/scripts/download-nodejs.sh"
  else
      print_info "Node.js 14.21.3 already downloaded"
      "${SCRIPT_DIR}/build/nodejs_bin/bin/node" --version
  fi
  ```

- Correction des permissions APRÈS le build spksrc (lignes 158-169):
  ```bash
  # Fix all files to 644 (excluding bin/ directory)
  find "${STAGING_DIR}" -type f ! -path "*/bin/*" -exec chmod 644 {} \; 2>/dev/null

  # Fix Node.js binaries to 755
  if [ -d "${STAGING_DIR}/bin" ]; then
      print_info "Setting Node.js binaries to executable (755)..."
      find "${STAGING_DIR}/bin" -type f -exec chmod 755 {} \; 2>/dev/null
  fi
  ```

## Résultats

### Nouveau package SPK

**Fichier:** `MineOS_geminilake-dsm70_20251116.spk`
- **Taille:** 35M (était 2.9M)
- **SHA256:** `f6a479c2d31b314e41696d5399f59f3a5fd6a210360fe7a93a2a1b52d6381250`

### Contenu vérifié

```bash
$ tar -xf MineOS_geminilake-dsm70_20251116.spk package.tgz
$ tar -tzf package.tgz | grep "^./bin"
./bin/
./bin/npx
./bin/node
./bin/npm

$ tar -xzf package.tgz ./bin/node && ls -lh bin/node
-rwxr-xr-x 1 gilles gilles 72M Nov 16 21:36 bin/node
```

**Permissions correctes:** 755 (rwxr-xr-x) pour le binaire Node.js

### Versions embarquées

- **Node.js:** v14.21.3
- **npm:** inclus avec Node.js 14.21.3
- **npx:** inclus avec Node.js 14.21.3

## Structure du package après installation

Après installation sur le NAS, la structure sera :

```
/var/packages/mineos/target/
├── bin/
│   ├── node (755)      # Node.js 14.21.3
│   ├── npm (755)
│   └── npx (755)
├── lib/                 # Bibliothèques Node.js
│   └── node_modules/
├── app/                 # Application MineOS
│   ├── webui-dsm.js    # Point d'entrée DSM
│   ├── mineos.js       # Application principale
│   └── ...
└── etc/
    └── mineos.conf.template
```

Le script `start-stop-status` trouvera maintenant Node.js à l'emplacement attendu :
```bash
NODE_BIN="${SYNOPKG_PKGDEST}/bin/node"  # /var/packages/mineos/target/bin/node
```

## Prochaines étapes

1. ✅ Package SPK reconstruit avec Node.js embarqué
2. ✅ Permissions vérifiées (755 pour binaires)
3. ✅ Checksum SHA256 généré
4. ⏳ **Test sur le NAS Synology**

### Pour tester sur le NAS

```bash
# 1. Transférer le package
scp MineOS_geminilake-dsm70_20251116.spk admin@your-nas-ip:/tmp/

# 2. Désinstaller l'ancienne version (si présente)
sudo synopkg stop MineOS
sudo synopkg uninstall MineOS

# 3. Installer la nouvelle version
sudo synopkg install /tmp/MineOS_geminilake-dsm70_20251116.spk
sudo synopkg start MineOS

# 4. Vérifier l'installation
ls -la /var/packages/mineos/target/bin/node
/var/packages/mineos/target/bin/node --version  # Devrait afficher: v14.21.3

# 5. Vérifier les logs
tail -f /var/packages/mineos/var/logs/service.log
```

## Notes techniques

### Pourquoi Node.js 14.21.3 ?

- Dernière version LTS de la branche 14.x
- Compatibilité maximale avec MineOS upstream
- Support étendu jusqu'en avril 2023
- Taille raisonnable (72M pour le binaire)

### Gestion des permissions DSM 7.x

DSM 7.x impose des règles strictes sur les permissions :
- **Répertoires:** 755
- **Fichiers réguliers:** 644
- **Scripts exécutables:** 755
- **Binaires:** 755
- **service-setup:** 644 (IMPORTANT: ne doit PAS être exécutable)

Le build applique ces permissions en plusieurs passes :
1. `mineos_install` : copie initiale avec permissions correctes
2. `mineos_post_copy` : normalisation des permissions
3. `mineos_post_strip` : finalisation (via spksrc)
4. `build-spk.sh` post-processing : correction finale avant empaquetage

### Optimisations possibles (futures)

- Minifier le binaire Node.js avec `upx` (peut réduire de 50%)
- Utiliser Node.js Alpine/musl pour une taille réduite
- Créer un package Node.js 14 séparé réutilisable
- Précompiler les node_modules pour éviter npm install au runtime

## Fichiers modifiés

1. `scripts/download-nodejs.sh` (NOUVEAU)
2. `build/spksrc/spk/mineos/Makefile`
3. `build-spk.sh`
4. `MineOS_geminilake-dsm70_20251116.spk.sha256` (NOUVEAU)

## Fichiers générés

- `build/nodejs_bin/` - Binaires Node.js extraits
- `build/nodejs_cache/` - Archive Node.js téléchargée (cache)
- `MineOS_geminilake-dsm70_20251116.spk` - Package final
- `MineOS_geminilake-dsm70_20251116.spk.sha256` - Checksum

---

**Résumé:** Le package MineOS SPK intègre maintenant Node.js 14.21.3 en mode autonome (72M), garantissant la compatibilité et l'indépendance vis-à-vis du système. Le package est prêt pour les tests sur le NAS.
