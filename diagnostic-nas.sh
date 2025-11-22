#!/bin/bash
echo "=== DIAGNOSTIC MINEOS ==="
echo ""
echo "1. Vérification utilisateur:"
id mineos 2>&1
echo ""
echo "2. Vérification répertoires package:"
ls -la /var/packages/mineos/ 2>&1 | head -20
echo ""
echo "3. Vérification target:"
ls -la /var/packages/mineos/target/ 2>&1 | head -10
echo ""
echo "4. Vérification var:"
ls -la /var/packages/mineos/var/ 2>&1
echo ""
echo "5. Vérification Node.js:"
ls -la /var/packages/mineos/target/bin/node 2>&1
/var/packages/mineos/target/bin/node --version 2>&1
echo ""
echo "6. Vérification webui-dsm.js:"
ls -la /var/packages/mineos/target/app/webui-dsm.js 2>&1
echo ""
echo "7. Vérification node_modules:"
ls -la /var/packages/mineos/target/app/node_modules/ 2>&1 | head -10
echo ""
echo "8. Logs de service:"
cat /var/packages/mineos/var/logs/service.log 2>&1 | tail -30
echo ""
echo "9. Logs système:"
cat /var/log/packages/mineos.log 2>&1 | tail -30
