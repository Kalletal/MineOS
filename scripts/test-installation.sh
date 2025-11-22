#!/bin/bash
#
# MineOS Installation Test Script (T050-T057)
# Execute on Synology NAS after SPK installation
#

set -e

# Colors
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m'

# Test results
TESTS_PASSED=0
TESTS_FAILED=0
TESTS_TOTAL=0

# Print functions
print_header() {
    echo -e "${BLUE}╔══════════════════════════════════════════════════════╗${NC}"
    echo -e "${BLUE}║  MineOS Installation Test Suite (T050-T057)         ║${NC}"
    echo -e "${BLUE}╚══════════════════════════════════════════════════════╝${NC}"
    echo ""
}

print_test() {
    echo -e "${YELLOW}[TEST]${NC} $1"
    ((TESTS_TOTAL++))
}

print_pass() {
    echo -e "${GREEN}  ✓ PASS:${NC} $1"
    ((TESTS_PASSED++))
}

print_fail() {
    echo -e "${RED}  ✗ FAIL:${NC} $1"
    ((TESTS_FAILED++))
}

print_info() {
    echo -e "${BLUE}  [INFO]${NC} $1"
}

print_summary() {
    echo ""
    echo -e "${BLUE}╔══════════════════════════════════════════════════════╗${NC}"
    echo -e "${BLUE}║  Test Summary                                        ║${NC}"
    echo -e "${BLUE}╚══════════════════════════════════════════════════════╝${NC}"
    echo -e "Total Tests: ${TESTS_TOTAL}"
    echo -e "${GREEN}Passed: ${TESTS_PASSED}${NC}"
    echo -e "${RED}Failed: ${TESTS_FAILED}${NC}"
    echo ""
    
    if [ $TESTS_FAILED -eq 0 ]; then
        echo -e "${GREEN}╔══════════════════════════════════════════════════════╗${NC}"
        echo -e "${GREEN}║  ALL TESTS PASSED! ✓                                 ║${NC}"
        echo -e "${GREEN}╚══════════════════════════════════════════════════════╝${NC}"
        return 0
    else
        echo -e "${RED}╔══════════════════════════════════════════════════════╗${NC}"
        echo -e "${RED}║  SOME TESTS FAILED ✗                                 ║${NC}"
        echo -e "${RED}╚══════════════════════════════════════════════════════╝${NC}"
        return 1
    fi
}

# Check if running as root
check_root() {
    if [ "$EUID" -ne 0 ]; then
        echo -e "${RED}ERROR: This script must be run as root (use sudo)${NC}"
        exit 1
    fi
}

# T051: Verify mineos user and group created
test_user_group() {
    print_test "T051: Verify mineos user and group created"
    
    if id mineos &>/dev/null; then
        print_pass "User 'mineos' exists"
        print_info "$(id mineos)"
    else
        print_fail "User 'mineos' does not exist"
    fi
    
    if getent group mineos &>/dev/null; then
        print_pass "Group 'mineos' exists"
    else
        print_fail "Group 'mineos' does not exist"
    fi
}

# T052: Verify directory structure and permissions
test_directories() {
    print_test "T052: Verify directory structure and permissions"
    
    # Check /var/packages/MineOS/
    if [ -d "/var/packages/MineOS" ]; then
        print_pass "/var/packages/MineOS/ exists"
    else
        print_fail "/var/packages/MineOS/ does not exist"
    fi
    
    if [ -d "/var/packages/MineOS/var" ]; then
        print_pass "/var/packages/MineOS/var/ exists"
        perms=$(stat -c "%a" /var/packages/MineOS/var 2>/dev/null)
        print_info "Permissions: $perms"
    else
        print_fail "/var/packages/MineOS/var/ does not exist"
    fi
    
    if [ -d "/var/packages/MineOS/etc" ]; then
        print_pass "/var/packages/MineOS/etc/ exists"
    else
        print_fail "/var/packages/MineOS/etc/ does not exist"
    fi
    
    if [ -d "/var/packages/MineOS/target" ]; then
        print_pass "/var/packages/MineOS/target/ exists"
    else
        print_fail "/var/packages/MineOS/target/ does not exist"
    fi
    
    # Check volume directories
    if [ -d "/volume1/minecraft" ]; then
        print_pass "/volume1/minecraft/ exists"
        owner=$(stat -c "%U:%G" /volume1/minecraft 2>/dev/null)
        print_info "Owner: $owner"
    else
        print_fail "/volume1/minecraft/ does not exist"
    fi
    
    if [ -d "/volume1/minecraft-backups" ]; then
        print_pass "/volume1/minecraft-backups/ exists"
        owner=$(stat -c "%U:%G" /volume1/minecraft-backups 2>/dev/null)
        print_info "Owner: $owner"
    else
        print_fail "/volume1/minecraft-backups/ does not exist"
    fi
    
    # Check SSL certificate
    if [ -d "/var/packages/MineOS/etc/ssl" ]; then
        print_pass "SSL certificate directory exists"
        if [ -f "/var/packages/MineOS/etc/ssl/server.crt" ]; then
            print_pass "SSL certificate generated"
        else
            print_fail "SSL certificate NOT generated"
        fi
    else
        print_fail "SSL certificate directory does not exist"
    fi
}

# T053: Verify service starts and listens on port 8443
test_service() {
    print_test "T053: Verify service starts and listens on port 8443"
    
    # Check service status
    status=$(synopkg status MineOS 2>&1)
    if echo "$status" | grep -q "run"; then
        print_pass "Service is running"
    else
        print_fail "Service is NOT running"
        print_info "$status"
    fi
    
    # Check Node.js process
    if pgrep -f "node.*webui" > /dev/null; then
        print_pass "Node.js process is active"
        process=$(ps aux | grep "node.*webui" | grep -v grep | head -1)
        print_info "$process"
    else
        print_fail "Node.js process is NOT active"
    fi
    
    # Check port 8443
    if netstat -tln 2>/dev/null | grep -q ":8443" || ss -tln 2>/dev/null | grep -q ":8443"; then
        print_pass "Port 8443 is listening"
    else
        print_fail "Port 8443 is NOT listening"
    fi
    
    # Check PID file
    if [ -f "/var/packages/MineOS/var/mineos.pid" ]; then
        print_pass "PID file exists"
        pid=$(cat /var/packages/MineOS/var/mineos.pid 2>/dev/null)
        print_info "PID: $pid"
    else
        print_fail "PID file does not exist"
    fi
}

# T054: Verify web UI accessible
test_webui() {
    print_test "T054: Verify web UI accessible at https://localhost:8443"
    
    # Try to connect to the web UI
    if command -v curl &>/dev/null; then
        response=$(curl -k -s -o /dev/null -w "%{http_code}" https://localhost:8443 2>/dev/null || echo "000")
        if [ "$response" = "200" ] || [ "$response" = "302" ] || [ "$response" = "401" ]; then
            print_pass "Web UI is accessible (HTTP $response)"
        else
            print_fail "Web UI is NOT accessible (HTTP $response)"
        fi
    else
        print_info "curl not available, skipping HTTP test"
    fi
}

# Main test execution
main() {
    check_root
    print_header
    
    echo "Starting installation tests..."
    echo ""
    
    test_user_group
    echo ""
    
    test_directories
    echo ""
    
    test_service
    echo ""
    
    test_webui
    echo ""
    
    print_summary
}

main
