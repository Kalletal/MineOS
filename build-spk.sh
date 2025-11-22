#!/bin/bash
#
# MineOS SPK Build Script
# Automated build using spksrc Docker environment
#

set -e  # Exit on error

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Script directory
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
BUILD_DIR="${SCRIPT_DIR}/build/spksrc"

# Default values
ARCH="${1:-geminilake}"
DSM_VERSION="${2:-7.0}"
CLEAN_BUILD="${3:-false}"

# Banner
echo -e "${BLUE}"
echo "╔════════════════════════════════════════════╗"
echo "║     MineOS SPK Package Builder             ║"
echo "║     Target: ${ARCH} DSM ${DSM_VERSION}                ║"
echo "╚════════════════════════════════════════════╝"
echo -e "${NC}"

# Function to print colored messages
print_step() {
    echo -e "${GREEN}[$(date +%H:%M:%S)]${NC} $1"
}

print_error() {
    echo -e "${RED}[ERROR]${NC} $1"
}

print_warning() {
    echo -e "${YELLOW}[WARNING]${NC} $1"
}

print_info() {
    echo -e "${BLUE}[INFO]${NC} $1"
}

# Check prerequisites
print_step "Checking prerequisites..."

# Check Docker
if ! command -v docker &> /dev/null; then
    print_error "Docker is not installed or not in PATH"
    echo "Please install Docker: https://docs.docker.com/get-docker/"
    exit 1
fi

# Check Docker is running
if ! docker info &> /dev/null; then
    print_error "Docker daemon is not running"
    echo "Please start Docker and try again"
    exit 1
fi

print_info "Docker is installed and running"

# Check if spksrc submodule is initialized
if [ ! -f "${BUILD_DIR}/Makefile" ]; then
    print_error "spksrc submodule not initialized"
    echo "Run: git submodule update --init --recursive"
    exit 1
fi

print_info "spksrc submodule is initialized"

# Check if mineos-node submodule is initialized
if [ ! -f "${SCRIPT_DIR}/mineos-node/upstream/webui.js" ]; then
    print_error "mineos-node submodule not initialized"
    echo "Run: git submodule update --init --recursive"
    exit 1
fi

print_info "mineos-node submodule is initialized"

# Download Node.js 14.x if not present
if [ ! -f "${SCRIPT_DIR}/build/nodejs_bin/bin/node" ]; then
    print_step "Downloading Node.js 14.21.3..."
    "${SCRIPT_DIR}/scripts/download-nodejs.sh"
else
    print_info "Node.js 14.21.3 already downloaded"
    "${SCRIPT_DIR}/build/nodejs_bin/bin/node" --version
fi

# Verify MineOS package exists in spksrc
if [ ! -f "${BUILD_DIR}/spk/mineos/Makefile" ]; then
    print_error "MineOS package definition not found in spksrc"
    echo "Expected: ${BUILD_DIR}/spk/mineos/Makefile"
    exit 1
fi

print_info "MineOS package definition found"

# Clean build if requested
if [ "$CLEAN_BUILD" = "true" ] || [ "$CLEAN_BUILD" = "clean" ]; then
    print_step "Cleaning previous build artifacts..."
    cd "$BUILD_DIR"
    make clean 2>/dev/null || true
    docker system prune -f 2>/dev/null || true
fi

# Pull latest spksrc Docker image
print_step "Pulling spksrc Docker image..."
docker pull synocommunity/spksrc || {
    print_warning "Failed to pull latest image, continuing with local version"
}

# Setup spksrc environment (first time only)
if [ ! -d "${BUILD_DIR}/distrib" ]; then
    print_step "Setting up spksrc build environment (first time setup, this may take a while)..."
    cd "$BUILD_DIR"
    make setup
fi

# Build the package
print_step "Building MineOS SPK for ${ARCH} DSM ${DSM_VERSION}..."
cd "${BUILD_DIR}/spk/mineos"

# Determine the build target
BUILD_TARGET="arch-${ARCH}-${DSM_VERSION}"

print_info "Build target: ${BUILD_TARGET}"
print_info "This may take 10-30 minutes depending on your system..."

# Run the build
if make "$BUILD_TARGET"; then
    print_step "Build completed successfully!"
else
    print_error "Build failed!"
    exit 1
fi

# Fix ALL permissions (package.tgz contents + SPK wrapper) and add signature
print_step "Fixing all permissions and adding signature for DSM 7.x..."
WORK_DIR="${BUILD_DIR}/spk/mineos/work-${ARCH}-${DSM_VERSION}"
STAGING_DIR="${WORK_DIR}/staging"

if [ -d "${STAGING_DIR}" ]; then
    print_info "Fixing permissions inside package.tgz contents..."

    # Fix staging directory permissions (will be in package.tgz root)
    chmod 755 "${STAGING_DIR}"

    # Fix all directories to 755
    find "${STAGING_DIR}" -type d -exec chmod 755 {} \; 2>/dev/null

    # Fix all files to 644 (excluding bin/ directory)
    find "${STAGING_DIR}" -type f ! -path "*/bin/*" -exec chmod 644 {} \; 2>/dev/null

    # Make shell scripts executable (755)
    find "${STAGING_DIR}" -type f -name "*.sh" -exec chmod 755 {} \; 2>/dev/null
    find "${STAGING_DIR}" -type f -name "webui*.js" -exec chmod 755 {} \; 2>/dev/null

    # Fix Node.js binaries to 755
    if [ -d "${STAGING_DIR}/bin" ]; then
        print_info "Setting Node.js binaries to executable (755)..."
        find "${STAGING_DIR}/bin" -type f -exec chmod 755 {} \; 2>/dev/null
    fi

    # Recreate package.tgz with fixed permissions
    print_info "Recreating package.tgz with correct permissions..."
    cd "${STAGING_DIR}" && \
    find . -mindepth 1 -maxdepth 1 -not -empty | \
    tar cpzf "${WORK_DIR}/package.tgz" --owner=root --group=root --files-from=/dev/stdin && \
    cd "${SCRIPT_DIR}"

    # Update checksum in INFO file
    print_info "Updating checksum in INFO file..."
    NEW_CHECKSUM=$(md5sum "${WORK_DIR}/package.tgz" | cut -d' ' -f1)
    sed -i "s/^checksum=.*/checksum=\"${NEW_CHECKSUM}\"/" "${WORK_DIR}/INFO"
    print_info "New checksum: ${NEW_CHECKSUM}"
fi

# Fix SPK wrapper files permissions
if [ -f "${WORK_DIR}/scripts/service-setup" ]; then
    chmod 644 "${WORK_DIR}/scripts/service-setup"
    print_info "Fixed service-setup permissions (664 -> 644)"
fi

# Create dummy syno_signature.asc for DSM 7.x compatibility
print_info "Creating syno_signature.asc for DSM 7.x"
${SCRIPT_DIR}/scripts/create-signature.sh "${WORK_DIR}/syno_signature.asc"

# Fix all SPK wrapper file permissions for DSM 7.x strict requirements
find "${WORK_DIR}" -type d -exec chmod 755 {} \; 2>/dev/null
find "${WORK_DIR}" -type f -not -path "*/scripts/*" -not -path "*/staging/*" -exec chmod 644 {} \; 2>/dev/null
find "${WORK_DIR}/scripts" -type f -exec chmod 755 {} \; 2>/dev/null
# service-setup MUST be 644 (not executable) per DSM requirements
if [ -f "${WORK_DIR}/scripts/service-setup" ]; then
    chmod 644 "${WORK_DIR}/scripts/service-setup"
fi

# Recreate final SPK with fixed permissions and signature
print_info "Creating final SPK package..."
cd "${WORK_DIR}" && \
tar cpf "${BUILD_DIR}/packages/mineos_${ARCH}-${DSM_VERSION}_1.0.0-1.spk" \
    --group=root --owner=root \
    package.tgz INFO scripts conf PACKAGE_ICON.PNG PACKAGE_ICON_256.PNG WIZARD_UIFILES syno_signature.asc && \
cd "${SCRIPT_DIR}"
print_info "SPK created with correct permissions and signature"

# Locate the built SPK file
print_step "Locating built SPK package..."
SPK_FILE=$(find "${BUILD_DIR}/packages" -name "mineos*.spk" -type f | head -n 1)

if [ -z "$SPK_FILE" ]; then
    print_error "Built SPK file not found in ${BUILD_DIR}/packages/"
    exit 1
fi

# Display results
echo ""
echo -e "${GREEN}╔════════════════════════════════════════════╗${NC}"
echo -e "${GREEN}║          BUILD SUCCESSFUL!                 ║${NC}"
echo -e "${GREEN}╚════════════════════════════════════════════╝${NC}"
echo ""
print_info "SPK package location:"
echo -e "  ${BLUE}${SPK_FILE}${NC}"
echo ""

# Get file size
FILE_SIZE=$(du -h "$SPK_FILE" | cut -f1)
print_info "Package size: ${FILE_SIZE}"

# Copy to project root for easy access
DEST_FILE="${SCRIPT_DIR}/MineOS_${ARCH}-dsm${DSM_VERSION//.}_$(date +%Y%m%d).spk"
cp "$SPK_FILE" "$DEST_FILE"
print_info "Copied to: ${DEST_FILE}"

# Display next steps
echo ""
echo -e "${BLUE}╔════════════════════════════════════════════╗${NC}"
echo -e "${BLUE}║          NEXT STEPS                        ║${NC}"
echo -e "${BLUE}╚════════════════════════════════════════════╝${NC}"
echo ""
echo "1. Transfer the SPK file to your Synology NAS:"
echo -e "   ${YELLOW}scp ${DEST_FILE} admin@your-nas-ip:/tmp/${NC}"
echo ""
echo "2. Install via DSM Package Center:"
echo "   - Open Package Center"
echo "   - Click 'Manual Install'"
echo "   - Select the uploaded SPK file"
echo ""
echo "3. Or install via SSH:"
echo -e "   ${YELLOW}sudo synopkg install /tmp/$(basename $DEST_FILE)${NC}"
echo -e "   ${YELLOW}sudo synopkg start MineOS${NC}"
echo ""
echo "4. Access MineOS web interface:"
echo -e "   ${YELLOW}https://your-nas-ip:8443${NC}"
echo ""

# Success
exit 0
