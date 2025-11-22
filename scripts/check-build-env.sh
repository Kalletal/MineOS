#!/bin/bash
#
# Check Build Environment
# Verifies all prerequisites for building MineOS SPK
#

set -e

# Colors
GREEN='\033[0;32m'
RED='\033[0;31m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m'

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_DIR="$(dirname "$SCRIPT_DIR")"

echo -e "${BLUE}╔════════════════════════════════════════════╗${NC}"
echo -e "${BLUE}║   MineOS Build Environment Check          ║${NC}"
echo -e "${BLUE}╚════════════════════════════════════════════╝${NC}"
echo ""

ERRORS=0
WARNINGS=0

check_pass() {
    echo -e "${GREEN}✓${NC} $1"
}

check_fail() {
    echo -e "${RED}✗${NC} $1"
    ((ERRORS++))
}

check_warn() {
    echo -e "${YELLOW}⚠${NC} $1"
    ((WARNINGS++))
}

# Check Docker
echo -e "${BLUE}[1/10]${NC} Checking Docker..."
if command -v docker &> /dev/null; then
    DOCKER_VERSION=$(docker --version | cut -d' ' -f3 | tr -d ',')
    check_pass "Docker installed (version ${DOCKER_VERSION})"

    # Check Docker daemon
    if docker info &> /dev/null 2>&1; then
        check_pass "Docker daemon is running"
    else
        check_fail "Docker daemon is not running"
    fi
else
    check_fail "Docker is not installed"
fi

# Check Git
echo -e "${BLUE}[2/10]${NC} Checking Git..."
if command -v git &> /dev/null; then
    GIT_VERSION=$(git --version | cut -d' ' -f3)
    check_pass "Git installed (version ${GIT_VERSION})"
else
    check_fail "Git is not installed"
fi

# Check disk space
echo -e "${BLUE}[3/10]${NC} Checking disk space..."
AVAILABLE_GB=$(df -BG "$PROJECT_DIR" | tail -1 | awk '{print $4}' | tr -d 'G')
if [ "$AVAILABLE_GB" -gt 10 ]; then
    check_pass "Sufficient disk space (${AVAILABLE_GB}GB available)"
else
    check_warn "Low disk space (${AVAILABLE_GB}GB available, 10GB+ recommended)"
fi

# Check submodules
echo -e "${BLUE}[4/10]${NC} Checking Git submodules..."
cd "$PROJECT_DIR"

if [ -f "build/spksrc/Makefile" ]; then
    check_pass "spksrc submodule initialized"
else
    check_fail "spksrc submodule not initialized (run: git submodule update --init --recursive)"
fi

if [ -f "mineos-node/upstream/webui.js" ]; then
    check_pass "mineos-node submodule initialized"
else
    check_fail "mineos-node submodule not initialized (run: git submodule update --init --recursive)"
fi

# Check MineOS package definition
echo -e "${BLUE}[5/10]${NC} Checking MineOS package files..."
if [ -f "build/spksrc/spk/mineos/Makefile" ]; then
    check_pass "MineOS Makefile exists"
else
    check_fail "MineOS Makefile not found"
fi

# Note: INSTALLER_SCRIPT is not used in DSM 7.0+ (uses preinst/postinst instead)
if [ -L "build/spksrc/spk/mineos/src/preinst" ]; then
    check_pass "Installation scripts configured (preinst/postinst)"
else
    check_fail "Installation scripts not found"
fi

if [ -f "build/spksrc/spk/mineos/src/start-stop-status" ] || [ -L "build/spksrc/spk/mineos/src/start-stop-status" ]; then
    check_pass "Start-stop-status script exists"
else
    check_fail "Start-stop-status script not found"
fi

# Check DSM patches
echo -e "${BLUE}[6/10]${NC} Checking DSM patch files..."
PATCH_COUNT=0
for patch in auth-dsm.js paths-dsm.js config-loader-dsm.js auth-patch.js dsm-init.js; do
    if [ -f "mineos-node/dsm-patches/$patch" ]; then
        ((PATCH_COUNT++))
    fi
done

if [ "$PATCH_COUNT" -eq 5 ]; then
    check_pass "All DSM patch files present (${PATCH_COUNT}/5)"
else
    check_fail "Missing DSM patch files (${PATCH_COUNT}/5)"
fi

# Check SPK scripts
echo -e "${BLUE}[7/10]${NC} Checking SPK lifecycle scripts..."
SCRIPT_COUNT=0
for script in preinstall postinst preuninst postuninst preupgrade postupgrade start-stop-status; do
    if [ -f "spk/scripts/$script" ]; then
        ((SCRIPT_COUNT++))
    fi
done

if [ "$SCRIPT_COUNT" -eq 7 ]; then
    check_pass "All SPK scripts present (${SCRIPT_COUNT}/7)"
else
    check_warn "Some SPK scripts missing (${SCRIPT_COUNT}/7)"
fi

# Check configuration files
echo -e "${BLUE}[8/10]${NC} Checking configuration files..."
if [ -f "spk/INFO" ]; then
    check_pass "SPK INFO file exists"
else
    check_fail "SPK INFO file not found"
fi

if [ -f "spk/conf/mineos.conf.template" ]; then
    check_pass "Config template exists"
else
    check_warn "Config template not found"
fi

# Check Docker image
echo -e "${BLUE}[9/10]${NC} Checking Docker images..."
if docker images | grep -q "synocommunity/spksrc"; then
    check_pass "spksrc Docker image available locally"
else
    check_warn "spksrc Docker image not cached (will be downloaded on first build)"
fi

# Check build script
echo -e "${BLUE}[10/10]${NC} Checking build scripts..."
if [ -f "$PROJECT_DIR/build-spk.sh" ] && [ -x "$PROJECT_DIR/build-spk.sh" ]; then
    check_pass "Build script is executable"
else
    check_fail "Build script missing or not executable"
fi

# Summary
echo ""
echo -e "${BLUE}╔════════════════════════════════════════════╗${NC}"
echo -e "${BLUE}║           SUMMARY                          ║${NC}"
echo -e "${BLUE}╚════════════════════════════════════════════╝${NC}"
echo ""

if [ $ERRORS -eq 0 ] && [ $WARNINGS -eq 0 ]; then
    echo -e "${GREEN}✓ All checks passed!${NC}"
    echo ""
    echo "You are ready to build the SPK package:"
    echo -e "  ${YELLOW}./build-spk.sh${NC}"
    exit 0
elif [ $ERRORS -eq 0 ]; then
    echo -e "${YELLOW}⚠ ${WARNINGS} warning(s)${NC}"
    echo ""
    echo "You can proceed with the build, but some issues were detected."
    echo -e "  ${YELLOW}./build-spk.sh${NC}"
    exit 0
else
    echo -e "${RED}✗ ${ERRORS} error(s), ${WARNINGS} warning(s)${NC}"
    echo ""
    echo "Please fix the errors before building."
    exit 1
fi
