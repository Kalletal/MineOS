#!/bin/bash
#
# Deploy MineOS SPK to Synology NAS
# Quick deployment script for testing
#

set -e

# Colors
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m'

# Script directory
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_DIR="$(dirname "$SCRIPT_DIR")"

# Print functions
print_header() {
    echo -e "${BLUE}╔════════════════════════════════════════════╗${NC}"
    echo -e "${BLUE}║  MineOS Deployment to Synology NAS        ║${NC}"
    echo -e "${BLUE}╚════════════════════════════════════════════╝${NC}"
    echo ""
}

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

# Check if SPK file exists
check_spk() {
    SPK_FILE=$(find "$PROJECT_DIR" -maxdepth 1 -name "MineOS*.spk" -type f | sort -r | head -n 1)

    if [ -z "$SPK_FILE" ]; then
        print_error "No SPK file found in project directory"
        echo "Please run ./build-spk.sh first"
        exit 1
    fi

    print_info "Found SPK: $(basename "$SPK_FILE")"
    echo "  Size: $(du -h "$SPK_FILE" | cut -f1)"
}

# Get NAS IP
get_nas_ip() {
    echo ""
    echo -e "${YELLOW}Enter your NAS IP address:${NC}"
    read -p "NAS IP: " NAS_IP

    if [ -z "$NAS_IP" ]; then
        print_error "NAS IP cannot be empty"
        exit 1
    fi

    # Test connectivity
    print_step "Testing connectivity to $NAS_IP..."
    if ping -c 1 -W 2 "$NAS_IP" &> /dev/null; then
        print_info "NAS is reachable"
    else
        print_warning "Cannot ping NAS (may be normal if ICMP is blocked)"
    fi
}

# Get credentials
get_credentials() {
    echo ""
    echo -e "${YELLOW}Enter DSM admin username (default: admin):${NC}"
    read -p "Username: " NAS_USER
    NAS_USER=${NAS_USER:-admin}

    print_info "Will connect as: $NAS_USER@$NAS_IP"
}

# Transfer SPK
transfer_spk() {
    print_step "Transferring SPK to NAS..."

    if scp "$SPK_FILE" "$NAS_USER@$NAS_IP:/tmp/$(basename "$SPK_FILE")"; then
        print_info "SPK transferred successfully"
    else
        print_error "Failed to transfer SPK"
        exit 1
    fi
}

# Transfer test script
transfer_test_script() {
    print_step "Transferring test script..."

    TEST_SCRIPT="$SCRIPT_DIR/test-installation.sh"
    if [ -f "$TEST_SCRIPT" ]; then
        if scp "$TEST_SCRIPT" "$NAS_USER@$NAS_IP:/tmp/test-installation.sh"; then
            print_info "Test script transferred"
        else
            print_warning "Failed to transfer test script (non-critical)"
        fi
    else
        print_warning "Test script not found"
    fi
}

# Install package
install_package() {
    echo ""
    echo -e "${YELLOW}Do you want to install the package now? (y/N)${NC}"
    read -p "Install: " INSTALL_NOW

    if [ "$INSTALL_NOW" = "y" ] || [ "$INSTALL_NOW" = "Y" ]; then
        print_step "Installing package on NAS..."

        ssh "$NAS_USER@$NAS_IP" "sudo synopkg install /tmp/$(basename "$SPK_FILE")"

        echo ""
        echo -e "${YELLOW}Do you want to start the service? (y/N)${NC}"
        read -p "Start: " START_NOW

        if [ "$START_NOW" = "y" ] || [ "$START_NOW" = "Y" ]; then
            print_step "Starting MineOS service..."
            ssh "$NAS_USER@$NAS_IP" "sudo synopkg start MineOS"

            # Check status
            print_step "Checking service status..."
            ssh "$NAS_USER@$NAS_IP" "sudo synopkg status MineOS"
        fi
    fi
}

# Pre-installation diagnostics
run_pre_diagnostics() {
    print_step "Running pre-installation diagnostics..."
    echo ""

    # Check DSM version
    print_info "Checking DSM version..."
    DSM_VERSION=$(ssh "$NAS_USER@$NAS_IP" "cat /etc.defaults/VERSION | grep -E 'productversion|buildnumber' | cut -d'\"' -f2 | tr '\n' ' '")
    echo "  DSM Version: $DSM_VERSION"

    # Check architecture
    print_info "Checking system architecture..."
    ARCH=$(ssh "$NAS_USER@$NAS_IP" "uname -m")
    echo "  Architecture: $ARCH"

    # Check available disk space
    print_info "Checking disk space on /volume1..."
    DISK_SPACE=$(ssh "$NAS_USER@$NAS_IP" "df -h /volume1 2>/dev/null | tail -1 | awk '{print \$4}'" || echo "N/A")
    echo "  Available: $DISK_SPACE"

    # Check if port 8443 is already in use
    print_info "Checking if port 8443 is available..."
    PORT_CHECK=$(ssh "$NAS_USER@$NAS_IP" "sudo netstat -tlnp 2>/dev/null | grep :8443 || echo 'FREE'")
    if [ "$PORT_CHECK" = "FREE" ]; then
        echo -e "  ${GREEN}Port 8443: Available${NC}"
    else
        echo -e "  ${YELLOW}Port 8443: Already in use${NC}"
        echo "  $PORT_CHECK"
    fi

    # Check if MineOS is already installed
    print_info "Checking existing MineOS installation..."
    EXISTING=$(ssh "$NAS_USER@$NAS_IP" "sudo synopkg status MineOS 2>/dev/null || echo 'NOT_INSTALLED'")
    if [ "$EXISTING" = "NOT_INSTALLED" ]; then
        echo -e "  ${GREEN}MineOS: Not installed${NC}"
    else
        echo -e "  ${YELLOW}MineOS: Already installed${NC}"
        echo "  Status: $EXISTING"
        echo ""
        echo -e "${YELLOW}Do you want to uninstall the existing version first? (y/N)${NC}"
        read -p "Uninstall: " UNINSTALL
        if [ "$UNINSTALL" = "y" ] || [ "$UNINSTALL" = "Y" ]; then
            print_step "Uninstalling existing MineOS..."
            ssh "$NAS_USER@$NAS_IP" "sudo synopkg stop MineOS 2>/dev/null || true"
            ssh "$NAS_USER@$NAS_IP" "sudo synopkg uninstall MineOS"
        fi
    fi

    # Check Java availability (needed for Minecraft servers)
    print_info "Checking Java installation..."
    JAVA_VERSION=$(ssh "$NAS_USER@$NAS_IP" "java -version 2>&1 | head -1 || echo 'NOT_FOUND'")
    if [ "$JAVA_VERSION" = "NOT_FOUND" ]; then
        echo -e "  ${YELLOW}Java: Not installed (required for Minecraft servers)${NC}"
    else
        echo -e "  ${GREEN}Java: $JAVA_VERSION${NC}"
    fi

    echo ""
}

# Post-installation diagnostics
run_post_diagnostics() {
    print_step "Running post-installation diagnostics..."
    echo ""

    # Check package installation
    print_info "Verifying package installation..."
    PKG_STATUS=$(ssh "$NAS_USER@$NAS_IP" "sudo synopkg status MineOS 2>&1")
    echo "$PKG_STATUS"

    # Check user/group creation
    print_info "Checking mineos user/group..."
    USER_CHECK=$(ssh "$NAS_USER@$NAS_IP" "id mineos 2>/dev/null || echo 'NOT_FOUND'")
    if [ "$USER_CHECK" = "NOT_FOUND" ]; then
        echo -e "  ${RED}User mineos: NOT FOUND${NC}"
    else
        echo -e "  ${GREEN}User mineos: $USER_CHECK${NC}"
    fi

    # Check directory structure
    print_info "Checking directory structure..."
    ssh "$NAS_USER@$NAS_IP" "sudo ls -la /volume1/minecraft/ 2>/dev/null || echo 'Directory not found'"

    # Check permissions
    print_info "Checking permissions on /volume1/minecraft..."
    PERMS=$(ssh "$NAS_USER@$NAS_IP" "sudo stat -c '%a %U:%G' /volume1/minecraft/ 2>/dev/null || echo 'N/A'")
    echo "  Permissions: $PERMS"

    # Check process
    print_info "Checking MineOS process..."
    PROCESS=$(ssh "$NAS_USER@$NAS_IP" "sudo ps aux | grep -E 'mineos|webui' | grep -v grep || echo 'NOT_RUNNING'")
    if [ "$PROCESS" = "NOT_RUNNING" ]; then
        echo -e "  ${YELLOW}Process: Not running${NC}"
    else
        echo -e "  ${GREEN}Process: Running${NC}"
        echo "$PROCESS" | head -3
    fi

    # Check port listening
    print_info "Checking port 8443..."
    PORT_LISTEN=$(ssh "$NAS_USER@$NAS_IP" "sudo netstat -tlnp 2>/dev/null | grep :8443 || echo 'NOT_LISTENING'")
    if [ "$PORT_LISTEN" = "NOT_LISTENING" ]; then
        echo -e "  ${RED}Port 8443: Not listening${NC}"
    else
        echo -e "  ${GREEN}Port 8443: Listening${NC}"
        echo "  $PORT_LISTEN"
    fi

    # Check logs for errors
    print_info "Checking recent logs..."
    echo "Last 10 lines of MineOS.log:"
    ssh "$NAS_USER@$NAS_IP" "sudo tail -10 /var/log/packages/MineOS.log 2>/dev/null || echo 'Log file not found'"

    echo ""
    echo "Last 10 lines of mineos.log:"
    ssh "$NAS_USER@$NAS_IP" "sudo tail -10 /var/packages/MineOS/var/mineos.log 2>/dev/null || echo 'Log file not yet created'"

    # Test web interface connectivity
    print_info "Testing web interface connectivity..."
    HTTP_TEST=$(curl -k -s -o /dev/null -w "%{http_code}" "https://$NAS_IP:8443" --connect-timeout 5 || echo "000")
    if [ "$HTTP_TEST" = "200" ] || [ "$HTTP_TEST" = "302" ] || [ "$HTTP_TEST" = "401" ]; then
        echo -e "  ${GREEN}Web interface: Accessible (HTTP $HTTP_TEST)${NC}"
    else
        echo -e "  ${YELLOW}Web interface: Not accessible (HTTP $HTTP_TEST)${NC}"
    fi

    echo ""
}

# Run tests
run_tests() {
    echo ""
    echo -e "${YELLOW}Do you want to run installation tests? (y/N)${NC}"
    read -p "Run tests: " RUN_TESTS

    if [ "$RUN_TESTS" = "y" ] || [ "$RUN_TESTS" = "Y" ]; then
        print_step "Running installation tests..."
        ssh "$NAS_USER@$NAS_IP" "sudo bash /tmp/test-installation.sh"
    fi
}

# Collect diagnostic bundle
collect_diagnostics() {
    echo ""
    echo -e "${YELLOW}Do you want to collect a full diagnostic bundle? (y/N)${NC}"
    read -p "Collect: " COLLECT

    if [ "$COLLECT" = "y" ] || [ "$COLLECT" = "Y" ]; then
        print_step "Collecting diagnostic information..."

        DIAG_DIR="/tmp/mineos-diagnostics-$(date +%Y%m%d-%H%M%S)"

        ssh "$NAS_USER@$NAS_IP" << EOF
sudo mkdir -p $DIAG_DIR

# System info
uname -a > $DIAG_DIR/system-info.txt
cat /etc.defaults/VERSION >> $DIAG_DIR/system-info.txt
df -h >> $DIAG_DIR/system-info.txt

# Package info
sudo synopkg status MineOS > $DIAG_DIR/package-status.txt 2>&1 || true
sudo synopkg list > $DIAG_DIR/all-packages.txt 2>&1 || true

# Logs
sudo cp /var/log/packages/MineOS.log $DIAG_DIR/ 2>/dev/null || true
sudo cp /var/packages/MineOS/var/mineos.log $DIAG_DIR/ 2>/dev/null || true
sudo cp /var/packages/MineOS/var/mineos-error.log $DIAG_DIR/ 2>/dev/null || true

# Process and network
sudo ps aux | grep -E 'mineos|node|webui' > $DIAG_DIR/processes.txt
sudo netstat -tlnp > $DIAG_DIR/network.txt 2>&1

# Directory structure and permissions
sudo ls -laR /volume1/minecraft/ > $DIAG_DIR/minecraft-structure.txt 2>&1 || true
sudo ls -laR /var/packages/MineOS/ > $DIAG_DIR/package-structure.txt 2>&1 || true

# User/group info
id mineos > $DIAG_DIR/user-info.txt 2>&1 || true

# Create archive
cd /tmp
sudo tar -czf mineos-diagnostics.tar.gz $(basename $DIAG_DIR)
sudo chmod 644 mineos-diagnostics.tar.gz
EOF

        # Download diagnostic bundle
        print_step "Downloading diagnostic bundle..."
        scp "$NAS_USER@$NAS_IP:/tmp/mineos-diagnostics.tar.gz" "$PROJECT_DIR/"

        print_info "Diagnostic bundle saved to: $PROJECT_DIR/mineos-diagnostics.tar.gz"
    fi
}

# Show next steps
show_next_steps() {
    echo ""
    echo -e "${GREEN}╔════════════════════════════════════════════╗${NC}"
    echo -e "${GREEN}║  Deployment Complete!                      ║${NC}"
    echo -e "${GREEN}╚════════════════════════════════════════════╝${NC}"
    echo ""
    echo "Next steps:"
    echo ""
    echo "1. Access MineOS web interface:"
    echo -e "   ${BLUE}https://$NAS_IP:8443${NC}"
    echo ""
    echo "2. Login with your DSM admin credentials"
    echo -e "   Username: ${YELLOW}$NAS_USER${NC}"
    echo ""
    echo "3. Check logs if needed:"
    echo -e "   ${YELLOW}ssh $NAS_USER@$NAS_IP${NC}"
    echo -e "   ${YELLOW}sudo cat /var/log/packages/MineOS.log${NC}"
    echo ""
    echo "4. Run tests manually:"
    echo -e "   ${YELLOW}ssh $NAS_USER@$NAS_IP${NC}"
    echo -e "   ${YELLOW}sudo bash /tmp/test-installation.sh${NC}"
    echo ""
}

# Main
main() {
    print_header

    check_spk
    get_nas_ip
    get_credentials

    echo ""
    print_step "Ready to deploy!"
    echo ""

    # Pre-installation diagnostics
    run_pre_diagnostics

    transfer_spk
    transfer_test_script
    install_package

    # Post-installation diagnostics
    if [ "$INSTALL_NOW" = "y" ] || [ "$INSTALL_NOW" = "Y" ]; then
        run_post_diagnostics
    fi

    run_tests
    collect_diagnostics
    show_next_steps
}

main
