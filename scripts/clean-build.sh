#!/bin/bash
#
# Clean Build Artifacts
# Removes all build artifacts and temporary files
#

set -e

# Colors
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m'

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_DIR="$(dirname "$SCRIPT_DIR")"
BUILD_DIR="${PROJECT_DIR}/build/spksrc"

echo -e "${BLUE}╔════════════════════════════════════════════╗${NC}"
echo -e "${BLUE}║   MineOS Build Artifact Cleanup            ║${NC}"
echo -e "${BLUE}╚════════════════════════════════════════════╝${NC}"
echo ""

# Parse arguments
DEEP_CLEAN=false
if [ "$1" = "--deep" ] || [ "$1" = "-d" ]; then
    DEEP_CLEAN=true
    echo -e "${YELLOW}⚠ Deep clean mode enabled${NC}"
    echo "This will remove Docker images and downloaded toolchains"
    echo ""
    read -p "Are you sure? (y/N): " -n 1 -r
    echo
    if [[ ! $REPLY =~ ^[Yy]$ ]]; then
        echo "Cancelled."
        exit 0
    fi
fi

clean_step() {
    echo -e "${GREEN}[CLEAN]${NC} $1"
}

# Clean spksrc build artifacts
if [ -d "$BUILD_DIR" ]; then
    clean_step "Cleaning spksrc build artifacts..."
    cd "$BUILD_DIR"

    # Clean packages
    if [ -d "packages" ]; then
        rm -rf packages/*.spk
        clean_step "Removed SPK packages"
    fi

    # Clean work directories
    if make clean &>/dev/null; then
        clean_step "Ran 'make clean'"
    fi
fi

# Clean project root SPK files
clean_step "Removing SPK files from project root..."
rm -f "${PROJECT_DIR}"/MineOS*.spk
clean_step "Removed project root SPK files"

# Clean temporary files
clean_step "Removing temporary files..."
find "$PROJECT_DIR" -type f -name "*.tmp" -delete
find "$PROJECT_DIR" -type f -name "*.log" ! -path "*/docs/*" -delete
clean_step "Removed temporary files"

# Clean node_modules if present (shouldn't be, but just in case)
if [ -d "${PROJECT_DIR}/mineos-node/upstream/node_modules" ]; then
    clean_step "Removing node_modules..."
    rm -rf "${PROJECT_DIR}/mineos-node/upstream/node_modules"
fi

# Deep clean
if [ "$DEEP_CLEAN" = true ]; then
    echo ""
    echo -e "${YELLOW}Performing deep clean...${NC}"

    # Remove downloaded toolchains and distrib
    if [ -d "${BUILD_DIR}/distrib" ]; then
        clean_step "Removing downloaded toolchains..."
        rm -rf "${BUILD_DIR}/distrib"
    fi

    if [ -d "${BUILD_DIR}/toolchains" ]; then
        rm -rf "${BUILD_DIR}/toolchains"
    fi

    # Clean Docker
    clean_step "Cleaning Docker images..."
    docker images | grep "synocommunity/spksrc" | awk '{print $3}' | xargs -r docker rmi -f 2>/dev/null || true

    # Docker system prune
    clean_step "Running Docker system prune..."
    docker system prune -f

    echo ""
    echo -e "${GREEN}✓ Deep clean completed${NC}"
else
    echo ""
    echo -e "${GREEN}✓ Clean completed${NC}"
    echo ""
    echo "For a deep clean (removes Docker images and toolchains):"
    echo -e "  ${YELLOW}$0 --deep${NC}"
fi

echo ""
echo "Build artifacts have been cleaned."
echo "Next build will be a fresh build."
