#!/bin/bash
#
# Download and extract Node.js 14.x LTS for embedding in SPK
#

set -e

# Configuration
NODE_VERSION="14.21.3"
NODE_ARCH="linux-x64"
NODE_FILENAME="node-v${NODE_VERSION}-${NODE_ARCH}"
NODE_URL="https://nodejs.org/dist/v${NODE_VERSION}/${NODE_FILENAME}.tar.gz"

# Directories
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_DIR="$(dirname "$SCRIPT_DIR")"
CACHE_DIR="${PROJECT_DIR}/build/nodejs_cache"
OUTPUT_DIR="${PROJECT_DIR}/build/nodejs_bin"

# Colors
GREEN='\033[0;32m'
BLUE='\033[0;34m'
RED='\033[0;31m'
NC='\033[0m'

echo -e "${BLUE}Node.js v${NODE_VERSION} Download Script${NC}"
echo "================================================"

# Create directories
mkdir -p "${CACHE_DIR}"
mkdir -p "${OUTPUT_DIR}"

# Download if not cached
if [ ! -f "${CACHE_DIR}/${NODE_FILENAME}.tar.gz" ]; then
    echo -e "${GREEN}Downloading Node.js v${NODE_VERSION}...${NC}"
    wget -O "${CACHE_DIR}/${NODE_FILENAME}.tar.gz" "${NODE_URL}"
    echo -e "${GREEN}Download complete!${NC}"
else
    echo -e "${BLUE}Using cached Node.js tarball${NC}"
fi

# Verify download
if [ ! -f "${CACHE_DIR}/${NODE_FILENAME}.tar.gz" ]; then
    echo -e "${RED}ERROR: Failed to download Node.js${NC}"
    exit 1
fi

# Clean output directory
rm -rf "${OUTPUT_DIR}"/*

# Extract
echo -e "${GREEN}Extracting Node.js...${NC}"
tar -xzf "${CACHE_DIR}/${NODE_FILENAME}.tar.gz" -C "${CACHE_DIR}"

# Copy only what we need (bin, lib, include)
echo -e "${GREEN}Copying Node.js binaries and libraries...${NC}"
mkdir -p "${OUTPUT_DIR}/bin"
mkdir -p "${OUTPUT_DIR}/lib"
mkdir -p "${OUTPUT_DIR}/include"

# Copy binaries
cp "${CACHE_DIR}/${NODE_FILENAME}/bin/node" "${OUTPUT_DIR}/bin/"
cp "${CACHE_DIR}/${NODE_FILENAME}/bin/npm" "${OUTPUT_DIR}/bin/" 2>/dev/null || true
cp "${CACHE_DIR}/${NODE_FILENAME}/bin/npx" "${OUTPUT_DIR}/bin/" 2>/dev/null || true

# Copy libraries
cp -r "${CACHE_DIR}/${NODE_FILENAME}/lib/"* "${OUTPUT_DIR}/lib/" 2>/dev/null || true

# Copy includes (needed for native modules)
cp -r "${CACHE_DIR}/${NODE_FILENAME}/include/"* "${OUTPUT_DIR}/include/" 2>/dev/null || true

# Set correct permissions
chmod 755 "${OUTPUT_DIR}/bin/node"
chmod 755 "${OUTPUT_DIR}/bin/npm" 2>/dev/null || true
chmod 755 "${OUTPUT_DIR}/bin/npx" 2>/dev/null || true

# Display info
echo ""
echo -e "${GREEN}Node.js extracted successfully!${NC}"
echo -e "${BLUE}Location: ${OUTPUT_DIR}${NC}"
echo ""
echo "Contents:"
ls -lh "${OUTPUT_DIR}/bin/"
echo ""

# Verify node binary
NODE_BIN="${OUTPUT_DIR}/bin/node"
if [ -x "${NODE_BIN}" ]; then
    echo -e "${GREEN}Node.js binary is executable${NC}"
    echo "Version check:"
    "${NODE_BIN}" --version
else
    echo -e "${RED}ERROR: Node.js binary is not executable${NC}"
    exit 1
fi

echo ""
echo -e "${GREEN}✓ Node.js v${NODE_VERSION} ready for embedding${NC}"
echo "================================================"
