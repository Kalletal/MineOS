#!/bin/bash
#
# Build MineOS for Multiple Architectures
# Builds SPK packages for all supported Synology platforms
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

echo -e "${BLUE}╔════════════════════════════════════════════╗${NC}"
echo -e "${BLUE}║   MineOS Multi-Architecture Build         ║${NC}"
echo -e "${BLUE}╚════════════════════════════════════════════╝${NC}"
echo ""

# Supported architectures
# geminilake: DS920+, DS720+, DS420+, DS220+
# apollolake: DS918+, DS718+, DS218+, DS118
# x86-64: Generic x86_64 (DS3617xs, DS916+, etc.)
ARCHITECTURES=("geminilake" "apollolake" "x86-64")
DSM_VERSION="7.0"

# Output directory
OUTPUT_DIR="${PROJECT_DIR}/releases/$(date +%Y%m%d)"
mkdir -p "$OUTPUT_DIR"

echo "Building for architectures: ${ARCHITECTURES[*]}"
echo "DSM Version: ${DSM_VERSION}"
echo "Output directory: ${OUTPUT_DIR}"
echo ""

# Build counter
SUCCESSFUL=0
FAILED=0
FAILED_ARCHS=()

# Build each architecture
for ARCH in "${ARCHITECTURES[@]}"; do
    echo ""
    echo -e "${BLUE}╔════════════════════════════════════════════╗${NC}"
    echo -e "${BLUE}║   Building for ${ARCH}${NC}"
    echo -e "${BLUE}╚════════════════════════════════════════════╝${NC}"
    echo ""

    if "${PROJECT_DIR}/build-spk.sh" "$ARCH" "$DSM_VERSION"; then
        echo -e "${GREEN}✓ Build successful for ${ARCH}${NC}"
        ((SUCCESSFUL++))

        # Move built package to output directory
        SPK_FILE=$(find "${PROJECT_DIR}" -maxdepth 1 -name "MineOS_${ARCH}*.spk" -type f | head -n 1)
        if [ -n "$SPK_FILE" ]; then
            mv "$SPK_FILE" "$OUTPUT_DIR/"
            echo "Moved to: ${OUTPUT_DIR}/$(basename "$SPK_FILE")"
        fi
    else
        echo -e "${RED}✗ Build failed for ${ARCH}${NC}"
        ((FAILED++))
        FAILED_ARCHS+=("$ARCH")
    fi
done

# Summary
echo ""
echo -e "${BLUE}╔════════════════════════════════════════════╗${NC}"
echo -e "${BLUE}║   BUILD SUMMARY                            ║${NC}"
echo -e "${BLUE}╚════════════════════════════════════════════╝${NC}"
echo ""
echo -e "Total architectures: ${#ARCHITECTURES[@]}"
echo -e "${GREEN}Successful builds: ${SUCCESSFUL}${NC}"
echo -e "${RED}Failed builds: ${FAILED}${NC}"
echo ""

if [ $FAILED -gt 0 ]; then
    echo -e "${RED}Failed architectures:${NC}"
    for ARCH in "${FAILED_ARCHS[@]}"; do
        echo "  - $ARCH"
    done
    echo ""
fi

# List built packages
if [ $SUCCESSFUL -gt 0 ]; then
    echo -e "${GREEN}Built packages:${NC}"
    ls -lh "$OUTPUT_DIR"/*.spk 2>/dev/null || echo "No packages found"
    echo ""
    echo "Packages saved to: ${OUTPUT_DIR}"
fi

# Create checksums
if [ $SUCCESSFUL -gt 0 ]; then
    echo ""
    echo "Generating checksums..."
    cd "$OUTPUT_DIR"
    sha256sum *.spk > SHA256SUMS 2>/dev/null || true
    echo "Checksums saved to: ${OUTPUT_DIR}/SHA256SUMS"
fi

# Exit code
if [ $FAILED -gt 0 ]; then
    exit 1
else
    exit 0
fi
