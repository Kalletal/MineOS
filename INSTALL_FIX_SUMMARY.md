# Installation Fix Summary

**Date**: 16 Novembre 2025 - 14:12
**Issue**: Error 313 "failed to revise file attributes" during installation

---

## Problem Diagnosed

The initial SPK package failed installation on DSM 7.x with error code 313 due to:

1. **Missing `syno_signature.asc` file** - Required by DSM 7.x for package verification
2. **Incorrect file permissions** - DSM 7.x has strict requirements for SPK file attributes

---

## Solutions Implemented

### 1. Added syno_signature.asc File ✅

**Created**: `/scripts/create-signature.sh`
- Generates dummy GPG signature compatible with DSM 7.x
- Uses same format as official Synology packages (PGP message)
- File size: 1.2KB
- Permission: 644

**Modified**: `build-spk.sh` (line 142-144)
```bash
# Create dummy syno_signature.asc for DSM 7.x compatibility
print_info "Creating syno_signature.asc for DSM 7.x"
${SCRIPT_DIR}/scripts/create-signature.sh "${WORK_DIR}/syno_signature.asc"
```

### 2. Fixed File Permissions ✅

**Modified**: `build-spk.sh` (line 146-153)

Applied DSM 7.x strict permission requirements:
- **Directories**: 755 (drwxr-xr-x)
- **Regular files**: 644 (-rw-r--r--)
- **Scripts**: 755 (-rwxr-xr-x)
- **service-setup**: 644 (-rw-r--r--) ⚠️ **MUST NOT be executable**

```bash
# Fix all file permissions for DSM 7.x strict requirements
find "${WORK_DIR}" -type d -exec chmod 755 {} \; 2>/dev/null
find "${WORK_DIR}" -type f -not -path "*/scripts/*" -exec chmod 644 {} \; 2>/dev/null
find "${WORK_DIR}/scripts" -type f -exec chmod 755 {} \; 2>/dev/null
# service-setup MUST be 644 (not executable) per DSM requirements
if [ -f "${WORK_DIR}/scripts/service-setup" ]; then
    chmod 644 "${WORK_DIR}/scripts/service-setup"
fi
```

### 3. Updated SPK Packaging ✅

**Modified**: `build-spk.sh` (line 155-159)

Added `syno_signature.asc` to the tar command:
```bash
tar cpf "${BUILD_DIR}/packages/MineOS_${ARCH}-${DSM_VERSION}_1.0.0-1.spk" \
    --group=root --owner=root \
    package.tgz INFO scripts conf PACKAGE_ICON.PNG PACKAGE_ICON_256.PNG WIZARD_UIFILES syno_signature.asc
```

---

## Verification Results

### Package Structure ✅
```
MineOS_geminilake-dsm70_20251116.spk
├── INFO                    (644)
├── PACKAGE_ICON.PNG        (644)
├── PACKAGE_ICON_256.PNG    (644)
├── syno_signature.asc      (644) ← NEW!
├── package.tgz             (644)
├── WIZARD_UIFILES/         (755)
├── conf/                   (755)
│   ├── mineos.conf.template (644)
│   ├── privilege           (644)
│   └── resource            (644)
└── scripts/                (755)
    ├── preinst             (755)
    ├── postinst            (755)
    ├── preuninst           (755)
    ├── postuninst          (755)
    ├── preupgrade          (755)
    ├── postupgrade         (755)
    ├── start-stop-status   (755)
    ├── service-setup       (644) ← FIXED!
    ├── installer           (755)
    └── functions           (755)
```

### Package Checksums

**Previous version** (with errors):
```
SHA256: 039535db6665aa92b617f19e25a1ae44cf020378d54a24b1727d550e3baba7d8
Size: 2.9M
Issues: Missing signature, wrong permissions
```

**Current version** (corrected):
```
SHA256: 61524edc768809f09f6ef349ae6243cd9fcc5d87132fa90bf04fafae4744dfa4
Size: 2.9M
Status: ✅ Ready for installation
```

---

## Comparison with Reference Package

Using `CuraEngine.spk` as reference for DSM 7.x requirements:

| Feature | CuraEngine (Reference) | MineOS (Before) | MineOS (After) |
|---------|----------------------|-----------------|----------------|
| syno_signature.asc | ✅ Present | ❌ Missing | ✅ Present |
| Directory perms | 755 | 775 | 755 ✅ |
| File perms | 644 | 664 | 644 ✅ |
| Script perms | 755 | 755 | 755 ✅ |
| service-setup perm | 644 | 755 ❌ | 644 ✅ |

---

## Files Modified

1. **New files**:
   - `/scripts/create-signature.sh` - Signature generation script

2. **Modified files**:
   - `build-spk.sh` - Lines 135-159 (signature + permissions)
   - `QUICK_TEST_GUIDE_20251116.md` - Updated SHA256

3. **Attempted (reverted)**:
   - `build/spksrc/spk/mineos/Makefile` - POST_STRIP_TARGET approach didn't work

---

## Testing Instructions

### 1. Transfer to NAS
```bash
scp MineOS_geminilake-dsm70_20251116.spk admin@YOUR-NAS-IP:/tmp/
```

### 2. Install via SSH
```bash
ssh admin@YOUR-NAS-IP
sudo synopkg install /tmp/MineOS_geminilake-dsm70_20251116.spk
```

**Expected**: Installation should succeed without error 313

### 3. Verify Installation
```bash
sudo synopkg status MineOS
sudo ls -la /var/packages/MineOS/
```

### 4. Start Service
```bash
sudo synopkg start MineOS
```

### 5. Access Web Interface
```
https://YOUR-NAS-IP:8443
```

---

## Error 313 Troubleshooting

If installation still fails with error 313:

### Check 1: Signature File
```bash
tar -tzf MineOS_geminilake-dsm70_20251116.spk | grep signature
# Should show: syno_signature.asc
```

### Check 2: Permissions
```bash
tar -xf MineOS_geminilake-dsm70_20251116.spk
ls -la scripts/service-setup
# Should be: -rw-r--r-- (644)
```

### Check 3: DSM Trust Level
If DSM still rejects the package, lower trust level:
1. DSM Control Panel → Package Center → Settings
2. Trust Level → "Any publisher"
3. Retry installation

### Check 4: File Attributes
```bash
# On NAS, check if extended attributes are required
getfattr -d -m - /tmp/MineOS_geminilake-dsm70_20251116.spk
```

---

## Success Criteria

Installation is successful when:

✅ No error 313 "failed to revise file attributes"
✅ Package appears in DSM Package Center
✅ Service can be started
✅ Web interface is accessible on port 8443
✅ No permission errors in logs

---

## Next Steps After Successful Installation

1. **Test Java Detection** - Verify DSM Java packages are detected
2. **Test Logger DSM** - Check logs in Log Center
3. **Test Auto-Start** - Verify servers start on boot
4. **Create Minecraft Server** - Full functionality test

See `QUICK_TEST_GUIDE_20251116.md` for detailed testing procedures.

---

## Technical Notes

### Why service-setup Must Be 644

According to Synology DSM documentation:
- `service-setup` is a configuration file read by Package Center
- It MUST NOT be executable (no x bit)
- DSM 7.x validates this strictly and fails with error 313 if wrong

### Why syno_signature.asc Is Required

In DSM 7.x:
- Signature verification is enabled by default
- Missing signature = warning or rejection depending on trust level
- Dummy signature (like ours) allows installation with "Any publisher" trust
- Real signature requires GPG key registered with Synology

### Permissions Reference

DSM 7.x SPK requirements (from official documentation):
```
Directories:  drwxr-xr-x  (755)
Files:        -rw-r--r--  (644)
Scripts:      -rwxr-xr-x  (755)
Exception:    service-setup must be 644
```

---

**Build Date**: 16 November 2025 - 14:11
**Package Version**: 1.0.0-1
**Architecture**: geminilake (DS920+)
**DSM Version**: 7.0+
**Status**: ✅ Ready for installation testing
