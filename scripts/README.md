# MineOS Build Scripts

Scripts automatisés pour construire le package SPK de MineOS.

## Scripts Disponibles

### 1. `check-build-env.sh`
Vérifie que votre environnement de build est correctement configuré.

**Usage:**
```bash
./scripts/check-build-env.sh
```

**Vérifications:**
- Docker installé et en cours d'exécution
- Git installé
- Espace disque suffisant (10GB+)
- Sous-modules Git initialisés
- Fichiers de définition du package présents
- Scripts SPK et patches DSM présents

**Résultat:**
- ✓ Tous les tests passent → Prêt à construire
- ⚠ Avertissements → Peut construire mais avec des warnings
- ✗ Erreurs → Doit corriger avant de construire

---

### 2. `../build-spk.sh`
Script principal pour construire le package SPK.

**Usage:**
```bash
./build-spk.sh [ARCHITECTURE] [DSM_VERSION] [CLEAN]
```

**Paramètres:**
- `ARCHITECTURE` (défaut: `geminilake`)
  - `geminilake` → DS920+, DS720+, DS420+, DS220+
  - `apollolake` → DS918+, DS718+, DS218+, DS118
  - `x86-64` → Generic x86_64 (DS3617xs, DS916+, etc.)
- `DSM_VERSION` (défaut: `7.0`)
  - `7.0` → DSM 7.0 et supérieur
  - `7.2` → DSM 7.2 et supérieur
- `CLEAN` (optionnel)
  - `clean` ou `true` → Nettoie avant de construire

**Exemples:**
```bash
# Build pour DS920+ (geminilake)
./build-spk.sh

# Build pour DS920+ avec DSM 7.2
./build-spk.sh geminilake 7.2

# Build avec nettoyage préalable
./build-spk.sh geminilake 7.0 clean

# Build pour DS918+ (apollolake)
./build-spk.sh apollolake 7.0
```

**Durée:**
- Premier build: 20-45 minutes (téléchargement des toolchains)
- Builds suivants: 5-15 minutes

**Résultat:**
Le package SPK sera créé dans:
- `build/spksrc/packages/MineOS_[arch]-dsm[version]_1.0.0-1.spk`
- Copié aussi dans le répertoire racine: `MineOS_[arch]-dsm[version]_[date].spk`

---

### 3. `build-all-archs.sh`
Construit le package pour toutes les architectures supportées.

**Usage:**
```bash
./scripts/build-all-archs.sh
```

**Architectures construites:**
- geminilake (DS920+, DS720+, DS420+, DS220+)
- apollolake (DS918+, DS718+, DS218+, DS118)
- x86-64 (Generic x86_64)

**Résultat:**
Les packages sont créés dans `releases/YYYYMMDD/`:
```
releases/20251115/
├── MineOS_geminilake-dsm70_20251115.spk
├── MineOS_apollolake-dsm70_20251115.spk
├── MineOS_x86-64-dsm70_20251115.spk
└── SHA256SUMS
```

**Durée:**
- Premier build: 45-90 minutes
- Builds suivants: 15-45 minutes

---

### 4. `clean-build.sh`
Nettoie les artefacts de build.

**Usage:**
```bash
# Nettoyage standard
./scripts/clean-build.sh

# Nettoyage profond (supprime Docker images et toolchains)
./scripts/clean-build.sh --deep
```

**Nettoyage standard supprime:**
- Packages SPK générés
- Fichiers temporaires
- Artefacts de compilation

**Nettoyage profond supprime en plus:**
- Images Docker spksrc
- Toolchains téléchargées
- Cache de distribution

**Quand utiliser:**
- Nettoyage standard: Pour forcer un rebuild complet
- Nettoyage profond: Pour libérer de l'espace disque, ou en cas de problèmes de build

---

## Workflow de Build Typique

### Build Simple (DS920+)

```bash
# 1. Vérifier l'environnement
./scripts/check-build-env.sh

# 2. Construire le package
./build-spk.sh

# 3. Le package est prêt !
# Fichier: MineOS_geminilake-dsm70_YYYYMMDD.spk
```

### Build Multi-Architecture (Release)

```bash
# 1. Vérifier l'environnement
./scripts/check-build-env.sh

# 2. Construire pour toutes les architectures
./scripts/build-all-archs.sh

# 3. Les packages sont dans releases/YYYYMMDD/
ls -lh releases/$(date +%Y%m%d)/
```

### Rebuild Après Modifications

```bash
# 1. Nettoyer les anciens artefacts
./scripts/clean-build.sh

# 2. Reconstruire
./build-spk.sh

# 3. Tester le nouveau package
```

### Résolution de Problèmes

```bash
# 1. Nettoyage profond
./scripts/clean-build.sh --deep

# 2. Vérifier l'environnement
./scripts/check-build-env.sh

# 3. Réinitialiser les submodules
git submodule update --init --recursive

# 4. Rebuild complet
./build-spk.sh geminilake 7.0 clean
```

---

## Prérequis

### Système d'Exploitation
- Linux (Ubuntu, Debian, Fedora, Arch, etc.)
- macOS (avec Docker Desktop)
- Windows WSL2 (avec Docker Desktop)

### Logiciels Requis
- **Docker** (version 20.10 ou supérieure)
  ```bash
  # Ubuntu/Debian
  sudo apt install docker.io
  sudo usermod -aG docker $USER

  # macOS
  # Installer Docker Desktop depuis https://www.docker.com/products/docker-desktop
  ```

- **Git** (version 2.20 ou supérieure)
  ```bash
  # Ubuntu/Debian
  sudo apt install git

  # macOS
  brew install git
  ```

### Ressources Système
- **RAM**: 8GB minimum, 16GB recommandé
- **Disque**: 20GB libre minimum
- **CPU**: Multi-core recommandé (build plus rapide)
- **Internet**: Connexion stable pour télécharger toolchains et dépendances

---

## Dépannage

### Erreur: "Docker daemon is not running"
```bash
# Linux
sudo systemctl start docker
sudo systemctl enable docker

# macOS
# Démarrer Docker Desktop depuis Applications
```

### Erreur: "Permission denied" sur Docker
```bash
# Ajouter votre utilisateur au groupe docker
sudo usermod -aG docker $USER

# Déconnecter/reconnecter ou:
newgrp docker
```

### Erreur: "spksrc submodule not initialized"
```bash
cd /home/gilles/ProjetSPK/Mineos
git submodule update --init --recursive
```

### Build très lent ou bloque
```bash
# Vérifier les ressources Docker
docker info

# Augmenter les ressources dans Docker Desktop:
# Settings → Resources → Memory (8GB+), CPU (4+ cores)
```

### Erreur: "No space left on device"
```bash
# Nettoyer Docker
docker system prune -a

# Nettoyer les artefacts de build
./scripts/clean-build.sh --deep
```

### Build échoue avec erreur de compilation
```bash
# 1. Nettoyage profond
./scripts/clean-build.sh --deep

# 2. Vérifier les submodules
git submodule update --init --recursive

# 3. Vérifier les symlinks dans build/spksrc/spk/mineos/src/
ls -la build/spksrc/spk/mineos/src/

# 4. Rebuild
./build-spk.sh geminilake 7.0 clean
```

---

## Structure des Fichiers de Build

```
Mineos/
├── build-spk.sh                 # Script principal de build
├── scripts/
│   ├── check-build-env.sh      # Vérification environnement
│   ├── build-all-archs.sh      # Build multi-arch
│   ├── clean-build.sh          # Nettoyage
│   └── README.md               # Ce fichier
├── build/
│   └── spksrc/                 # Framework spksrc (submodule)
│       └── spk/
│           └── mineos/         # Définition package MineOS
│               ├── Makefile    # Configuration build
│               └── src/        # Sources et scripts
├── spk/                        # Métadonnées et scripts SPK
│   ├── INFO                    # Infos package
│   ├── scripts/                # Scripts d'installation
│   └── conf/                   # Templates de config
├── mineos-node/
│   ├── upstream/               # MineOS original (submodule)
│   └── dsm-patches/            # Adaptations DSM
└── releases/                   # Packages compilés (créé au build)
```

---

## Support

- **Documentation**: Voir [docs/build-instructions.md](../docs/build-instructions.md)
- **Problèmes**: Créer une issue sur le projet
- **spksrc**: https://github.com/SynoCommunity/spksrc/wiki

---

## Prochaines Étapes

Après avoir construit le package:

1. **Transférer sur le NAS**:
   ```bash
   scp MineOS_*.spk admin@your-nas-ip:/tmp/
   ```

2. **Installer via DSM**:
   - Package Center → Manual Install
   - Sélectionner le fichier SPK

3. **Ou via SSH**:
   ```bash
   ssh admin@your-nas-ip
   sudo synopkg install /tmp/MineOS_*.spk
   sudo synopkg start MineOS
   ```

4. **Accéder à l'interface**:
   ```
   https://your-nas-ip:8443
   ```

5. **Tests**:
   - Suivre le plan de tests: [tests/test-plan-installation.md](../tests/test-plan-installation.md)
