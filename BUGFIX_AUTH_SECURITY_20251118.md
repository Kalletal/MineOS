# Correction Critique de Sécurité - Authentification MineOS
**Date:** 2025-11-18
**Version SPK:** MineOS_geminilake-dsm70_20251118.spk
**Gravité:** CRITIQUE - Faille de sécurité permettant connexion sans mot de passe

## Problème Identifié

### Symptôme
L'authentification MineOS acceptait **n'importe quel mot de passe** pour les utilisateurs du groupe `administrators` ou `mineos`.

### Cause Racine
1. **Détection incorrecte des ports DSM** : Le code ne détectait pas les ports personnalisés DSM (ex: 5249 au lieu de 5001)
2. **Fallback non sécurisé** : Quand l'API DSM n'était pas accessible, le système tombait en mode "group-only" qui vérifiait seulement l'appartenance au groupe **sans vérifier le mot de passe**

### Logs Démontrant le Problème
```
[auth-dsm] DSM API request error: connect ECONNREFUSED 127.0.0.1:5000
[auth-dsm] Falling back to group-only authentication
[auth-dsm] WARNING: DSM API unavailable, using group-only check
[auth-dsm] User is in authorized group (administrators or mineos)
Successful login attempt for username: Gilles
```

## Corrections Apportées

### 1. Détection Améliorée des Ports DSM (`auth-dsm.js:24-113`)

**Avant:**
- Lecture simple de `/etc/synoinfo.conf`
- Utilisation des ports par défaut (5000/5001) en cas d'échec
- Aucun mécanisme de détection dynamique

**Après:**
- **Méthode 1:** Lecture directe de `/etc/synoinfo.conf`
- **Méthode 2:** Utilisation de `synogetkeyvalue` si permissions insuffisantes
- **Liste de ports candidats:** Scan automatique de tous les ports DSM courants
  - HTTPS: 5001, 5249, 5251, 443, 8443, 7443
  - HTTP: 5000, 80, 8080, 7000
- **Détection automatique du bon port** par tentatives successives

### 2. Authentification Multi-Ports (`auth-dsm.js:115-227`)

**Nouvelle fonction `tryMultiplePorts()`:**
- Essaie tous les ports candidats séquentiellement
- S'arrête dès qu'une connexion réussit (ou échoue de manière définitive)
- Détermine automatiquement le protocole (HTTP/HTTPS) selon le port
- Logs détaillés pour diagnostic

**Exemple de logs:**
```
[auth-dsm] Port detection complete - HTTP: 80 HTTPS: 443
[auth-dsm] Will try these ports in order: 5249, 443, 5001, 5251, 8443, 7443, 80, 5000, 8080, 7000
[auth-dsm] Starting authentication for user: Gilles
[auth-dsm] Trying HTTPS on port 5249 (attempt 1 of 10)
[auth-dsm] Successfully connected to DSM API on port 5249
```

### 3. Suppression du Fallback Non Sécurisé (`auth-dsm.js:314-322`)

**SUPPRIMÉ:** Fonction `fallbackGroupOnlyAuth()` qui permettait connexion sans vérification de mot de passe

**Nouveau comportement:**
- Si l'API DSM n'est pas accessible sur AUCUN port → **REFUS de l'authentification**
- Message clair dans les logs:
```
[auth-dsm] CRITICAL: DSM API completely unavailable
[auth-dsm] REFUSING authentication - cannot verify password without API
[auth-dsm] Please ensure DSM web services are running
```

## Impact Sécurité

### Avant (CRITIQUE)
- ❌ Connexion possible avec n'importe quel mot de passe
- ❌ Vérification uniquement basée sur l'appartenance au groupe
- ❌ Faille exploitable par n'importe qui connaissant un nom d'utilisateur valide

### Après (SÉCURISÉ)
- ✅ Authentification **TOUJOURS** vérifiée via l'API DSM officielle
- ✅ Détection automatique du port DSM configuré
- ✅ Refus total si l'API n'est pas accessible (fail-secure)
- ✅ Vérification obligatoire du mot de passe

## Fichiers Modifiés

```
mineos-node/dsm-patches/auth-dsm.js
├── getDSMPorts()        : Détection multi-méthodes des ports DSM
├── authenticate_dsm()   : Utilisation de tryMultiplePorts()
├── tryMultiplePorts()   : NOUVEAU - Scan automatique des ports
└── fallbackGroupOnlyAuth() : SUPPRIMÉ - Faille de sécurité
```

## Installation de la Correction

### 1. Télécharger le Nouveau SPK
```bash
# Sur votre machine de développement
scp /home/gilles/ProjetSPK/Mineos/MineOS_geminilake-dsm70_20251118.spk admin@NAS:/tmp/
```

### 2. Désinstaller l'Ancienne Version
```bash
# Sur le NAS
sudo synopkg stop mineos
sudo synopkg uninstall mineos
```

### 3. Installer la Nouvelle Version
```bash
# Sur le NAS
sudo synopkg install /tmp/MineOS_geminilake-dsm70_20251118.spk
sudo synopkg start mineos
```

### 4. Vérifier les Logs
```bash
# Sur le NAS
sudo tail -f /var/packages/mineos/var/logs/service.log
```

**Vous devriez voir:**
```
[auth-dsm] Port detection complete - HTTP: 80 HTTPS: 443
[auth-dsm] Will try these ports in order: 5249, ...
[auth-dsm] Starting authentication for user: USERNAME
[auth-dsm] Trying HTTPS on port 5249 (attempt 1 of 10)
[auth-dsm] Successfully connected to DSM API on port 5249
[auth-dsm] DSM API authentication successful for user: USERNAME
```

## Tests de Validation

### Test 1: Mot de Passe Correct
- ✅ Devrait réussir
- ✅ Logs montrent connexion au bon port
- ✅ Vérification du mot de passe via API DSM

### Test 2: Mot de Passe Incorrect
- ✅ Devrait échouer
- ✅ Message: "DSM API authentication failed"
- ✅ Pas de fallback non sécurisé

### Test 3: Port DSM Personnalisé
- ✅ Détection automatique du port (ex: 5249)
- ✅ Connexion réussie sur le bon port
- ✅ Logs montrent le port détecté

### Test 4: API DSM Inaccessible
- ✅ Authentification refusée
- ✅ Message: "CRITICAL: DSM API completely unavailable"
- ✅ Pas de bypass de sécurité

## Checksums

**SPK Package:**
```
SHA256: 8e4a81ab8b31ee5f3947b2f0594ab98b095b6fc14bbca9413c3b0c9e49d761f7
File: MineOS_geminilake-dsm70_20251118.spk
Size: 43M
```

## Recommandations

1. **URGENT:** Mettre à jour immédiatement - faille de sécurité critique
2. **Vérifier** que le port DSM est bien détecté dans les logs
3. **Tester** l'authentification avec mot de passe correct/incorrect
4. **Surveiller** les logs après installation

## Notes Techniques

### Compatibilité
- ✅ DSM 7.x
- ✅ Tous ports DSM (standards et personnalisés)
- ✅ HTTP et HTTPS
- ✅ Permissions limitées (pas besoin de root pour lire la config)

### Détection de Ports Utilisée
1. Lecture directe `/etc/synoinfo.conf` (si permissions)
2. Commande `synogetkeyvalue` (si disponible)
3. Scan de ports candidats courants
4. Sélection automatique du premier port fonctionnel

### Comportement en Cas d'Échec
- **Avant:** Bypass de sécurité (group-only)
- **Après:** Refus d'authentification (fail-secure)

---

**Auteur:** Claude Code
**Environnement:** Synology DSM 7.x, MineOS, Node.js 14.21.3
**Architecture Cible:** geminilake
