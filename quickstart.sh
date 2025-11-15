#!/bin/bash
#
# MineOS Quick Start
# Interactive guide for building and deploying MineOS
#

set -e

# Colors
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
CYAN='\033[0;36m'
NC='\033[0m'

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

# Clear screen
clear

# Banner
echo -e "${CYAN}"
cat << "EOF"
╔════════════════════════════════════════════════════════════╗
║                                                            ║
║   ███╗   ███╗██╗███╗   ██╗███████╗ ██████╗ ███████╗      ║
║   ████╗ ████║██║████╗  ██║██╔════╝██╔═══██╗██╔════╝      ║
║   ██╔████╔██║██║██╔██╗ ██║█████╗  ██║   ██║███████╗      ║
║   ██║╚██╔╝██║██║██║╚██╗██║██╔══╝  ██║   ██║╚════██║      ║
║   ██║ ╚═╝ ██║██║██║ ╚████║███████╗╚██████╔╝███████║      ║
║   ╚═╝     ╚═╝╚═╝╚═╝  ╚═══╝╚══════╝ ╚═════╝ ╚══════╝      ║
║                                                            ║
║        Minecraft Server Management for Synology DSM        ║
║                    Quick Start Guide                       ║
║                                                            ║
╚════════════════════════════════════════════════════════════╝
EOF
echo -e "${NC}"

echo ""
echo -e "${BLUE}Bienvenue dans le guide de démarrage rapide MineOS-DSM !${NC}"
echo ""
echo "Ce script va vous guider à travers les étapes pour:"
echo "  1. Vérifier votre environnement de build"
echo "  2. Construire le package SPK"
echo "  3. Déployer sur votre NAS Synology"
echo ""

# Pause
read -p "Appuyez sur Entrée pour continuer..."
clear

# Step 1: Environment Check
echo -e "${CYAN}╔════════════════════════════════════════════╗${NC}"
echo -e "${CYAN}║  ÉTAPE 1: Vérification de l'environnement  ║${NC}"
echo -e "${CYAN}╚════════════════════════════════════════════╝${NC}"
echo ""

if [ -f "${SCRIPT_DIR}/scripts/check-build-env.sh" ]; then
    echo "Lancement de la vérification de l'environnement..."
    echo ""

    if bash "${SCRIPT_DIR}/scripts/check-build-env.sh"; then
        echo ""
        echo -e "${GREEN}✓ Environnement prêt pour le build !${NC}"
    else
        echo ""
        echo -e "${RED}✗ Problèmes détectés dans l'environnement${NC}"
        echo ""
        echo "Veuillez corriger les erreurs ci-dessus avant de continuer."
        echo ""
        echo "Aide:"
        echo "  - Installer Docker: https://docs.docker.com/get-docker/"
        echo "  - Initialiser submodules: git submodule update --init --recursive"
        echo ""
        exit 1
    fi
else
    echo -e "${YELLOW}⚠ Script de vérification non trouvé, on continue...${NC}"
fi

echo ""
read -p "Appuyez sur Entrée pour continuer..."
clear

# Step 2: Architecture Selection
echo -e "${CYAN}╔════════════════════════════════════════════╗${NC}"
echo -e "${CYAN}║  ÉTAPE 2: Sélection de l'architecture      ║${NC}"
echo -e "${CYAN}╚════════════════════════════════════════════╝${NC}"
echo ""

echo "Sélectionnez l'architecture de votre NAS Synology:"
echo ""
echo "  1) DS920+ / DS720+ / DS420+ / DS220+  (geminilake)"
echo "  2) DS918+ / DS718+ / DS218+ / DS118   (apollolake)"
echo "  3) DS3617xs / DS916+ / Generic x86_64 (x86-64)"
echo "  4) Toutes les architectures           (build multiple)"
echo ""
read -p "Votre choix (1-4): " ARCH_CHOICE

case $ARCH_CHOICE in
    1)
        ARCH="geminilake"
        ARCH_NAME="DS920+ family (geminilake)"
        ;;
    2)
        ARCH="apollolake"
        ARCH_NAME="DS918+ family (apollolake)"
        ;;
    3)
        ARCH="x86-64"
        ARCH_NAME="Generic x86_64"
        ;;
    4)
        ARCH="all"
        ARCH_NAME="Toutes les architectures"
        ;;
    *)
        echo -e "${RED}Choix invalide${NC}"
        exit 1
        ;;
esac

echo ""
echo -e "Architecture sélectionnée: ${GREEN}${ARCH_NAME}${NC}"
echo ""
read -p "Appuyez sur Entrée pour continuer..."
clear

# Step 3: DSM Version
echo -e "${CYAN}╔════════════════════════════════════════════╗${NC}"
echo -e "${CYAN}║  ÉTAPE 3: Version DSM cible                ║${NC}"
echo -e "${CYAN}╚════════════════════════════════════════════╝${NC}"
echo ""

echo "Sélectionnez la version DSM minimale:"
echo ""
echo "  1) DSM 7.0 et supérieur  (recommandé)"
echo "  2) DSM 7.2 et supérieur"
echo ""
read -p "Votre choix (1-2): " DSM_CHOICE

case $DSM_CHOICE in
    1)
        DSM_VERSION="7.0"
        ;;
    2)
        DSM_VERSION="7.2"
        ;;
    *)
        echo -e "${RED}Choix invalide${NC}"
        exit 1
        ;;
esac

echo ""
echo -e "Version DSM: ${GREEN}${DSM_VERSION}+${NC}"
echo ""
read -p "Appuyez sur Entrée pour continuer..."
clear

# Step 4: Build
echo -e "${CYAN}╔════════════════════════════════════════════╗${NC}"
echo -e "${CYAN}║  ÉTAPE 4: Construction du package          ║${NC}"
echo -e "${CYAN}╚════════════════════════════════════════════╝${NC}"
echo ""

echo "Récapitulatif:"
echo "  Architecture: ${ARCH_NAME}"
echo "  DSM Version: ${DSM_VERSION}+"
echo ""
echo -e "${YELLOW}Attention:${NC} La première compilation peut prendre 20-45 minutes"
echo "(téléchargement des toolchains Docker)"
echo ""
read -p "Commencer la compilation ? (o/N): " -n 1 -r
echo
if [[ ! $REPLY =~ ^[OoYy]$ ]]; then
    echo "Annulé."
    exit 0
fi

echo ""
echo -e "${BLUE}Compilation en cours...${NC}"
echo ""

# Build
if [ "$ARCH" = "all" ]; then
    # Build all architectures
    if bash "${SCRIPT_DIR}/scripts/build-all-archs.sh"; then
        BUILD_SUCCESS=true
        SPK_LOCATION="${SCRIPT_DIR}/releases/$(date +%Y%m%d)/"
    else
        BUILD_SUCCESS=false
    fi
else
    # Build single architecture
    if bash "${SCRIPT_DIR}/build-spk.sh" "$ARCH" "$DSM_VERSION"; then
        BUILD_SUCCESS=true
        SPK_FILE=$(find "${SCRIPT_DIR}" -maxdepth 1 -name "MineOS_${ARCH}*.spk" -type f | head -n 1)
        SPK_LOCATION="$SPK_FILE"
    else
        BUILD_SUCCESS=false
    fi
fi

clear

if [ "$BUILD_SUCCESS" = true ]; then
    # Success
    echo -e "${GREEN}╔════════════════════════════════════════════╗${NC}"
    echo -e "${GREEN}║         COMPILATION RÉUSSIE ! ✓            ║${NC}"
    echo -e "${GREEN}╚════════════════════════════════════════════╝${NC}"
    echo ""
    echo -e "Package SPK créé avec succès !"
    echo ""
    echo -e "${BLUE}Emplacement:${NC}"
    echo "  ${SPK_LOCATION}"
    echo ""
else
    # Failure
    echo -e "${RED}╔════════════════════════════════════════════╗${NC}"
    echo -e "${RED}║         COMPILATION ÉCHOUÉE ✗              ║${NC}"
    echo -e "${RED}╚════════════════════════════════════════════╝${NC}"
    echo ""
    echo "La compilation a échoué. Consultez les messages d'erreur ci-dessus."
    echo ""
    echo "Pour obtenir de l'aide:"
    echo "  - Consultez docs/build-instructions.md"
    echo "  - Exécutez: ./scripts/clean-build.sh --deep"
    echo "  - Puis réessayez"
    echo ""
    exit 1
fi

read -p "Appuyez sur Entrée pour continuer..."
clear

# Step 5: Deployment
echo -e "${CYAN}╔════════════════════════════════════════════╗${NC}"
echo -e "${CYAN}║  ÉTAPE 5: Déploiement sur le NAS           ║${NC}"
echo -e "${CYAN}╚════════════════════════════════════════════╝${NC}"
echo ""

echo "Pour installer MineOS sur votre NAS:"
echo ""
echo -e "${BLUE}Option 1: Via l'interface DSM (recommandé)${NC}"
echo "  1. Transférez le fichier SPK sur votre ordinateur"
echo "  2. Ouvrez DSM → Centre de paquets"
echo "  3. Cliquez sur 'Installation manuelle'"
echo "  4. Sélectionnez le fichier SPK"
echo "  5. Suivez l'assistant d'installation"
echo ""
echo -e "${BLUE}Option 2: Via SSH${NC}"
echo ""
read -p "Voulez-vous déployer via SSH maintenant ? (o/N): " -n 1 -r
echo

if [[ $REPLY =~ ^[OoYy]$ ]]; then
    echo ""
    read -p "Adresse IP de votre NAS: " NAS_IP
    read -p "Nom d'utilisateur admin: " NAS_USER

    echo ""
    echo "Transfert du fichier SPK..."

    if [ "$ARCH" = "all" ]; then
        echo "Transfert de tous les packages..."
        scp "${SCRIPT_DIR}"/releases/$(date +%Y%m%d)/*.spk ${NAS_USER}@${NAS_IP}:/tmp/
    else
        scp "$SPK_FILE" ${NAS_USER}@${NAS_IP}:/tmp/
    fi

    echo ""
    echo -e "${GREEN}✓ Fichier transféré${NC}"
    echo ""
    echo "Pour installer, connectez-vous en SSH et exécutez:"
    echo ""
    echo -e "${YELLOW}ssh ${NAS_USER}@${NAS_IP}${NC}"

    if [ "$ARCH" = "all" ]; then
        echo -e "${YELLOW}sudo synopkg install /tmp/MineOS_*.spk${NC}"
    else
        SPK_NAME=$(basename "$SPK_FILE")
        echo -e "${YELLOW}sudo synopkg install /tmp/${SPK_NAME}${NC}"
    fi

    echo -e "${YELLOW}sudo synopkg start MineOS${NC}"
    echo ""
fi

echo ""
echo -e "${CYAN}╔════════════════════════════════════════════╗${NC}"
echo -e "${CYAN}║  Prochaines étapes                         ║${NC}"
echo -e "${CYAN}╚════════════════════════════════════════════╝${NC}"
echo ""
echo "Une fois MineOS installé sur votre NAS:"
echo ""
echo "1. Accédez à l'interface web:"
echo -e "   ${BLUE}https://votre-nas-ip:8443${NC}"
echo ""
echo "2. Connectez-vous avec vos identifiants DSM"
echo ""
echo "3. Créez votre premier serveur Minecraft"
echo ""
echo "4. Consultez la documentation:"
echo "   - Guide d'installation: docs/installation-guide.md"
echo "   - Plan de tests: tests/test-plan-installation.md"
echo "   - Architecture: docs/architecture.md"
echo ""
echo -e "${GREEN}╔════════════════════════════════════════════╗${NC}"
echo -e "${GREEN}║     Installation terminée avec succès !    ║${NC}"
echo -e "${GREEN}╚════════════════════════════════════════════╝${NC}"
echo ""
echo "Merci d'avoir utilisé MineOS-DSM !"
echo ""
