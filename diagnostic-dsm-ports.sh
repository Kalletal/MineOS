#!/bin/bash
echo "=== Diagnostic Ports DSM ==="
echo ""

echo "1. Contenu de /etc/synoinfo.conf (ports):"
grep -E "admin_port" /etc/synoinfo.conf 2>&1 || echo "Fichier non accessible"
echo ""

echo "2. Ports en écoute sur le système:"
netstat -tuln 2>/dev/null | grep -E ":(5000|5001|80|443|[0-9]{4})" | grep LISTEN || \
  ss -tuln 2>/dev/null | grep -E ":(5000|5001|80|443)" | grep LISTEN || \
  echo "Commande netstat/ss non disponible"
echo ""

echo "3. Test connexion HTTP 127.0.0.1:5000:"
timeout 2 bash -c "echo > /dev/tcp/127.0.0.1/5000" 2>&1 && echo "✓ Port 5000 ouvert" || echo "✗ Port 5000 fermé"
echo ""

echo "4. Test connexion HTTPS 127.0.0.1:5001:"
timeout 2 bash -c "echo > /dev/tcp/127.0.0.1/5001" 2>&1 && echo "✓ Port 5001 ouvert" || echo "✗ Port 5001 fermé"
echo ""

echo "5. Recherche des ports HTTP/HTTPS personnalisés:"
ps aux | grep nginx | grep -v grep || echo "nginx non trouvé"
echo ""

echo "6. Configuration nginx DSM:"
if [ -f /etc/nginx/app.d/server.webstation-vhost.conf ]; then
    grep "listen" /etc/nginx/app.d/server.webstation-vhost.conf 2>&1 | head -5
else
    echo "Fichier de config nginx non trouvé"
fi
echo ""

echo "7. Fichiers de configuration DSM disponibles:"
ls -la /etc/synoinfo.conf /usr/syno/etc/synoinfo.conf 2>&1
echo ""
