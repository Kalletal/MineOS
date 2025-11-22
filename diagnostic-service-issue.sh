#!/bin/bash
# MineOS Service Diagnostic Script
# Run this on the NAS after installation to diagnose service startup issues

echo "=================================="
echo "MineOS Service Diagnostic Report"
echo "=================================="
echo ""

echo "1. Package Information"
echo "----------------------"
synopkg version mineos 2>/dev/null || echo "Package not installed"
synopkg status mineos 2>/dev/null || echo "Cannot get status"
echo ""

echo "2. Service User"
echo "---------------"
id mineos 2>/dev/null || echo "User 'mineos' not found"
id sc-mineos 2>/dev/null || echo "User 'sc-mineos' not found"
echo ""

echo "3. File Structure"
echo "-----------------"
echo "Node.js binary:"
ls -lh /var/packages/mineos/target/bin/node 2>/dev/null || echo "NOT FOUND"
echo ""
echo "WebUI script:"
ls -lh /var/packages/mineos/target/app/webui-dsm.js 2>/dev/null || echo "NOT FOUND"
echo ""
echo "Node modules:"
ls -ld /var/packages/mineos/target/app/node_modules 2>/dev/null || echo "NOT FOUND"
echo ""

echo "4. Directory Permissions"
echo "------------------------"
echo "Package var directory:"
ls -ld /var/packages/mineos/var 2>/dev/null || echo "NOT FOUND"
echo ""
echo "Logs directory:"
ls -ld /var/packages/mineos/var/logs 2>/dev/null || echo "NOT FOUND"
echo ""

echo "5. Installation Log (last 30 lines)"
echo "------------------------------------"
tail -30 /var/log/packages/mineos.log 2>/dev/null || echo "No installation log found"
echo ""

echo "6. Service Log (if exists)"
echo "--------------------------"
tail -20 /var/packages/mineos/var/logs/service.log 2>/dev/null || echo "No service log yet"
echo ""

echo "7. PID File"
echo "-----------"
if [ -f /var/packages/mineos/var/mineos.pid ]; then
    PID=$(cat /var/packages/mineos/var/mineos.pid)
    echo "PID file exists: $PID"
    if ps -p $PID > /dev/null 2>&1; then
        echo "Process is RUNNING"
        ps -fp $PID
    else
        echo "Process is NOT running (stale PID file)"
    fi
else
    echo "No PID file found"
fi
echo ""

echo "8. Test Commands"
echo "----------------"
echo "Testing runuser availability:"
command -v runuser >/dev/null 2>&1 && echo "runuser: AVAILABLE" || echo "runuser: NOT AVAILABLE"
echo ""
echo "Testing su availability:"
command -v su >/dev/null 2>&1 && echo "su: AVAILABLE" || echo "su: NOT AVAILABLE"
echo ""

echo "9. Manual Start Test (as mineos user)"
echo "--------------------------------------"
echo "Attempting to run Node.js as mineos user..."
if id mineos >/dev/null 2>&1; then
    if command -v runuser >/dev/null 2>&1; then
        timeout 5 runuser -u mineos -s /bin/sh -c "/var/packages/mineos/target/bin/node --version" 2>&1 || echo "Failed with runuser"
    else
        timeout 5 su -s /bin/sh mineos -c "/var/packages/mineos/target/bin/node --version" 2>&1 || echo "Failed with su"
    fi
else
    echo "Cannot test - mineos user doesn't exist"
fi
echo ""

echo "10. Java Detection"
echo "------------------"
for java_path in \
    "/var/packages/Java21/target/j2sdk-image/bin/java" \
    "/var/packages/Java17/target/j2sdk-image/bin/java" \
    "/var/packages/Java11/target/j2sdk-image/bin/java" \
    "/var/packages/Java8/target/j2sdk-image/bin/java"; do
    if [ -x "$java_path" ]; then
        echo "Found: $java_path"
        $java_path -version 2>&1 | head -1
    fi
done
echo ""

echo "=================================="
echo "Diagnostic Complete"
echo "=================================="
