# MineOS-DSM Installation Test Plan

Test plan for Phase 3 User Story 1: Fresh installation on DS920+ DSM 7.2

## Test Environment

**Hardware**: Synology DS920+ (geminilake)
**DSM Version**: 7.2 (build 64570 or later)
**Required Packages**: Java 8 or Java 11 from Package Center
**Network**: LAN access to NAS on port 8443

## Pre-Test Setup

### Prerequisites Checklist

- [ ] DS920+ NAS running DSM 7.2
- [ ] Admin access to DSM
- [ ] SSH access enabled (for debugging)
- [ ] Java package installed via Package Center
- [ ] At least 10GB free space on volume1
- [ ] Built SPK file: `MineOS_geminilake-dsm7_1.0.0-1.spk`

### Test Data Preparation

Create test users for access control testing:
```bash
# SSH to NAS as admin
ssh admin@nas-ip

# Create test users
sudo synouser --add testuser1 "Test User 1" 0 testuser1@example.com 0
sudo synouser --add testuser2 "Test User 2" 0 testuser2@example.com 0

# Add testuser1 to administrators group
sudo synogroup --member administrators admin testuser1

# testuser2 remains as regular user (no special permissions)
```

## Test Cases

### T050: Fresh SPK Installation

**Objective**: Verify SPK can be installed successfully on clean DS920+ DSM 7.2

**Procedure**:
1. Log into DSM as admin
2. Open Package Center
3. Click "Manual Install"
4. Select `MineOS_geminilake-dsm7_1.0.0-1.spk`
5. Click "Next"
6. Review installation settings
7. Click "Install"
8. Wait for installation to complete

**Expected Results**:
- [ ] Installation completes without errors
- [ ] Package appears in Package Center as "Installed"
- [ ] Package status shows as "Running"
- [ ] No error messages in Package Center

**Validation**:
```bash
# SSH to NAS
ssh admin@nas-ip

# Check package is installed
sudo synopkg list | grep MineOS

# Check package status
sudo synopkg status MineOS
# Expected: package is {start}
```

**Test Result**: ⬜ PASS / ⬜ FAIL
**Notes**: _____________________________

---

### T051: User and Group Creation

**Objective**: Verify `mineos` system user and group are created correctly

**Procedure**:
1. After installation, SSH to NAS
2. Check if `mineos` user exists
3. Check if `mineos` group exists
4. Verify user properties

**Expected Results**:
- [ ] User `mineos` exists
- [ ] Group `mineos` exists
- [ ] User is non-privileged (no login shell)
- [ ] User home directory is appropriate

**Validation**:
```bash
# Check user exists
sudo synouser --get mineos
# Expected output: user information displayed

# Check group exists
sudo synogroup --get mineos
# Expected output: group information displayed

# Check user properties
grep "^mineos:" /etc/passwd
# Expected: mineos user with disabled shell or /bin/false

# Check group membership
id mineos
# Expected: uid and gid for mineos user
```

**Test Result**: ⬜ PASS / ⬜ FAIL
**Notes**: _____________________________

---

### T052: Directory Structure and Permissions

**Objective**: Verify all required directories are created with correct permissions

**Procedure**:
1. SSH to NAS
2. Check existence of all MineOS directories
3. Verify ownership and permissions
4. Test write access

**Expected Results**:
- [ ] `/var/packages/MineOS/` exists
- [ ] `/var/packages/MineOS/target/` exists (application files)
- [ ] `/var/packages/MineOS/var/` exists (runtime data)
- [ ] `/var/packages/MineOS/etc/` exists (configuration)
- [ ] `/volume1/minecraft/` exists (server data)
- [ ] `/volume1/minecraft-backups/` exists (backup storage)
- [ ] All directories owned by `mineos:mineos`
- [ ] Permissions are appropriate (750 for sensitive directories)

**Validation**:
```bash
# Check package directories
ls -la /var/packages/MineOS/
ls -la /var/packages/MineOS/target/
ls -la /var/packages/MineOS/var/
ls -la /var/packages/MineOS/etc/

# Check data directories
ls -la /volume1/minecraft/
ls -la /volume1/minecraft-backups/

# Verify ownership
stat -c "%U:%G %a %n" /var/packages/MineOS/var
stat -c "%U:%G %a %n" /volume1/minecraft
stat -c "%U:%G %a %n" /volume1/minecraft-backups

# Expected: mineos:mineos 750 for all
```

**Test Result**: ⬜ PASS / ⬜ FAIL
**Notes**: _____________________________

---

### T053: Service Starts and Listens on Port 8443

**Objective**: Verify MineOS service starts successfully and listens on correct port

**Procedure**:
1. Check Package Center shows service as "Running"
2. SSH to NAS and verify process is running
3. Verify port 8443 is listening
4. Check PID file exists

**Expected Results**:
- [ ] Package Center shows "Running" status
- [ ] Node.js process is running as `mineos` user
- [ ] Process is listening on port 8443
- [ ] PID file exists at `/var/packages/MineOS/var/mineos.pid`
- [ ] No errors in logs

**Validation**:
```bash
# Check service status
sudo synopkg status MineOS
# Expected: package is {start}

# Check process is running
ps aux | grep "node.*webui-dsm"
# Expected: Node.js process running as mineos user

# Check port listening
sudo netstat -tlnp | grep 8443
# Expected: Node.js listening on 0.0.0.0:8443 or :::8443

# Check PID file
cat /var/packages/MineOS/var/mineos.pid
# Expected: Valid PID number

# Verify PID is running
sudo ps -p $(cat /var/packages/MineOS/var/mineos.pid)
# Expected: Process details displayed

# Check logs for startup
sudo cat /var/packages/MineOS/var/logs/mineos.log | tail -50
# Expected: No errors, successful startup messages
```

**Test Result**: ⬜ PASS / ⬜ FAIL
**Notes**: _____________________________

---

### T054: Web UI Accessible at https://nas-ip:8443

**Objective**: Verify web interface is accessible from a browser

**Procedure**:
1. Open web browser on test computer (same LAN as NAS)
2. Navigate to `https://nas-ip:8443`
3. Accept SSL certificate warning (self-signed)
4. Observe login page

**Expected Results**:
- [ ] Browser connects successfully
- [ ] SSL warning appears (expected for self-signed cert)
- [ ] Login page loads completely
- [ ] No JavaScript errors in browser console
- [ ] MineOS logo/branding appears
- [ ] Username and password fields are present
- [ ] "Login" button is present

**Validation**:
```bash
# Test from NAS itself
curl -k https://localhost:8443
# Expected: HTML content returned (login page)

# Check SSL certificate
openssl s_client -connect localhost:8443 -showcerts </dev/null 2>/dev/null | openssl x509 -text
# Expected: Certificate details displayed

# From browser console (F12):
# - No red errors (yellow warnings about self-signed cert are OK)
# - Network requests succeed (200 status codes)
```

**Test Result**: ⬜ PASS / ⬜ FAIL
**Notes**: _____________________________

---

### T055: DSM Admin Can Login

**Objective**: Verify DSM administrator can login with DSM credentials

**Test Users**:
- `admin` (DSM admin)
- `testuser1` (in administrators group)

**Procedure**:
1. Navigate to `https://nas-ip:8443`
2. Enter DSM admin username
3. Enter DSM admin password
4. Click "Login"

**Expected Results**:
- [ ] Login succeeds
- [ ] Redirected to MineOS dashboard
- [ ] No authentication errors
- [ ] User interface loads completely
- [ ] Server list is visible (empty on fresh install)

**Validation**:
```bash
# Check authentication logs
sudo cat /var/packages/MineOS/var/logs/mineos.log | grep -i auth
# Expected: Successful authentication messages

# Repeat test with testuser1 (also admin)
# Expected: Same successful login
```

**Test Result (admin)**: ⬜ PASS / ⬜ FAIL
**Test Result (testuser1)**: ⬜ PASS / ⬜ FAIL
**Notes**: _____________________________

---

### T056: Non-Admin DSM User Cannot Login

**Objective**: Verify regular DSM users without proper permissions cannot login

**Test User**: `testuser2` (regular user, not in administrators or mineos groups)

**Procedure**:
1. Navigate to `https://nas-ip:8443`
2. Enter testuser2 username
3. Enter testuser2 password
4. Click "Login"

**Expected Results**:
- [ ] Login fails with appropriate error message
- [ ] Error message: "Not authorized" or "Permission denied"
- [ ] User is NOT granted access to MineOS
- [ ] No server information is leaked

**Validation**:
```bash
# Check authentication logs
sudo cat /var/packages/MineOS/var/logs/mineos.log | grep -i "testuser2"
# Expected: Authentication failed or not authorized

# Now add testuser2 to mineos group and retry
sudo synogroup --add mineos
sudo synogroup --member mineos testuser2

# Retry login via web UI
# Expected: Login now succeeds
```

**Test Result (before adding to group)**: ⬜ PASS / ⬜ FAIL
**Test Result (after adding to mineos group)**: ⬜ PASS / ⬜ FAIL
**Notes**: _____________________________

---

### T057: Installation Issues Documentation

**Objective**: Document any issues encountered and their resolutions

**Procedure**:
1. Review all test results from T050-T056
2. Identify any failures or unexpected behaviors
3. Investigate root causes
4. Document findings and solutions
5. Update installation guide if needed

**Issues Found**:

| Issue # | Severity | Description | Root Cause | Resolution | Docs Updated |
|---------|----------|-------------|------------|------------|--------------|
| 1       |          |             |            |            | ⬜           |
| 2       |          |             |            |            | ⬜           |
| 3       |          |             |            |            | ⬜           |

**Severity Levels**:
- **CRITICAL**: Installation fails completely
- **HIGH**: Major functionality broken
- **MEDIUM**: Feature works with workarounds
- **LOW**: Minor issue, cosmetic problem

**Test Result**: ⬜ PASS / ⬜ FAIL
**Notes**: _____________________________

---

## Post-Test Cleanup

### Remove Test Data

```bash
# Remove test users
sudo synouser --del testuser1
sudo synouser --del testuser2

# Remove mineos group if created for testing
# (Keep if MineOS created it during install)
# sudo synogroup --del mineos
```

### Uninstall (if needed for retesting)

```bash
# Via Package Center: MineOS → Uninstall

# Or via CLI:
sudo synopkg uninstall MineOS

# Clean data directories (if doing full reset):
sudo rm -rf /volume1/minecraft/*
sudo rm -rf /volume1/minecraft-backups/*
```

## Test Summary

**Date Tested**: ___________
**Tester**: ___________
**DS920+ Serial**: ___________
**DSM Version**: ___________

**Overall Result**:
- Total Tests: 8
- Passed: ___
- Failed: ___
- Blocked: ___

**Critical Issues**: ___________

**Sign-off**: ⬜ APPROVED FOR PRODUCTION / ⬜ NEEDS FIXES

---

## Checkpoint Validation

**✅ User Story 1 Completion Criteria**:

At this point, the following should be fully functional:

- [x] Users can install MineOS via Package Center
- [x] Service starts automatically after installation
- [x] Web interface is accessible via HTTPS
- [x] DSM administrators can login with their credentials
- [x] Non-authorized users cannot login
- [x] Installation is secure (non-privileged user, proper permissions)

If all tests pass, **Phase 3 (User Story 1 - MVP) is complete** ✅

Next phase: Implement server management features (Phase 4 - User Story 2)
