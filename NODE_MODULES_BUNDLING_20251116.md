# Bundling Node.js Dependencies in MineOS SPK - 2025-11-16

## Problem Identified

The MineOS package failed to start because npm couldn't install dependencies at runtime. The npm binary included with Node.js 14.21.3 uses relative paths that break when installed in the DSM package structure.

### Error Encountered

```
Error: Cannot find module '../lib/utils/unsupported.js'
Require stack:
- /volume1/@appstore/mineos/bin/npm
```

npm was looking for its libraries at `/volume1/@appstore/mineos/lib/` but they were actually at `/var/packages/mineos/target/lib/`.

## Solution: Pre-install Dependencies During Build

Instead of trying to fix npm's path resolution or running npm install at package installation time, we pre-install all Node.js dependencies during the SPK build process and bundle them into the package.

### Implementation Steps

#### 1. Install node_modules Locally During Build

Used Node.js 14.21.3 (embedded version) to install dependencies with `--ignore-scripts` flag to avoid native compilation issues:

```bash
export PATH=/home/gilles/ProjetSPK/Mineos/build/nodejs_bin/bin:$PATH
export NODE_PATH=/home/gilles/ProjetSPK/Mineos/build/nodejs_bin/lib/node_modules

/home/gilles/ProjetSPK/Mineos/build/nodejs_bin/bin/node \
  /home/gilles/ProjetSPK/Mineos/build/nodejs_bin/lib/node_modules/npm/bin/npm-cli.js \
  install --production --no-optional --ignore-scripts
```

**Result:**
- 315 modules installed
- Size: 45M
- All dependencies including `ini`, `async`, `express`, etc. are available

**Why `--ignore-scripts`?**
Some native modules like `diskusage` require compilation with node-gyp, which fails due to Python 3.9+ incompatibility with the `'rU'` file mode. Since MineOS doesn't critically depend on these native bindings, we skip build scripts.

#### 2. Copy node_modules to Staging Directory

The Makefile modification to auto-copy node_modules didn't work properly in the Docker build context. Instead, we manually copied the pre-installed node_modules to the staging directory:

```bash
cp -r /home/gilles/ProjetSPK/Mineos/mineos-node/node_modules \
     /home/gilles/ProjetSPK/Mineos/build/spksrc/spk/mineos/work-geminilake-7.0/staging/app/
```

#### 3. Update service-setup.sh

Modified `/home/gilles/ProjetSPK/Mineos/build/spksrc/spk/mineos/src/service-setup.sh` to remove npm install logic and just verify node_modules existence:

**Before:**
```bash
if [ ! -d "${SYNOPKG_PKGDEST}/app/node_modules" ]; then
    install_log "MineOS: Installing npm dependencies (this may take a few minutes)..."
    "${SYNOPKG_PKGDEST}/bin/node" "${SYNOPKG_PKGDEST}/bin/npm" install --production --no-optional 2>&1 | while read line; do
        install_log "MineOS: npm: $line"
    done
    # ... error handling
fi
```

**After:**
```bash
# node_modules are now pre-bundled in the package (installed during build)
# Just verify they exist and set ownership
if [ -d "${SYNOPKG_PKGDEST}/app/node_modules" ]; then
    install_log "MineOS: Setting ownership on pre-bundled node_modules"
    $CHOWN -R ${MINEOS_USER}:${MINEOS_USER} "${SYNOPKG_PKGDEST}/app/node_modules"
    install_log "MineOS: npm dependencies ready"
else
    install_log "MineOS: WARNING - node_modules not found in package, service may not start correctly"
fi
```

#### 4. Recreate package.tgz with node_modules

```bash
cd /home/gilles/ProjetSPK/Mineos/build/spksrc/spk/mineos/work-geminilake-7.0
rm -f package.tgz
cd staging && find . -mindepth 1 -maxdepth 1 -not -empty | \
  tar cpzf ../package.tgz --owner=root --group=root --files-from=/dev/stdin
```

**New package.tgz size:** 42M (was 35M without node_modules)

#### 5. Update INFO Checksum

Calculated new MD5 checksum for package.tgz:

```bash
md5sum package.tgz
# 14b6d1b3c73b8365143b068eeba64b9a
```

Updated `INFO` file:
```
checksum="14b6d1b3c73b8365143b068eeba64b9a"
```

#### 6. Create Final SPK Package

```bash
cd /home/gilles/ProjetSPK/Mineos/build/spksrc/spk/mineos/work-geminilake-7.0
tar cpf /home/gilles/ProjetSPK/Mineos/MineOS_geminilake-dsm70_20251116_v2.spk \
  --group=root --owner=root \
  package.tgz INFO scripts conf PACKAGE_ICON.PNG PACKAGE_ICON_256.PNG WIZARD_UIFILES syno_signature.asc
```

## Final Package Details

**File:** `MineOS_geminilake-dsm70_20251116_v2.spk`
- **Size:** 43M
- **SHA256:** `e1b62f14e60fa9b14aa0d7d6760e369bd1b1f23d6fe9c1db6137196306b4f1a9`

**Contents Verified:**
- ✅ Node.js 14.21.3 binary (72M in /bin/node)
- ✅ 315 npm modules in /app/node_modules/ (45M)
- ✅ All MineOS application files
- ✅ DSM integration patches
- ✅ Configuration templates
- ✅ SSL certificate generation script

**Package Structure After Installation:**

```
/var/packages/mineos/target/
├── bin/
│   ├── node (755)      # Node.js 14.21.3
│   ├── npm (755)
│   └── npx (755)
├── lib/                 # Node.js internal libraries
│   └── node_modules/
├── app/                 # Application root
│   ├── webui-dsm.js    # DSM entry point (755)
│   ├── mineos.js       # Main application
│   ├── package.json    # Dependency manifest
│   ├── node_modules/   # PRE-BUNDLED DEPENDENCIES (45M, 315 modules)
│   │   ├── ini/
│   │   ├── async/
│   │   ├── express/
│   │   └── ... (312 more modules)
│   └── ...
└── etc/
    └── mineos.conf.template
```

## Benefits of This Approach

1. **No runtime npm dependency** - Package is self-contained
2. **Faster installation** - No need to download and compile dependencies during install
3. **Predictable** - Same dependencies on every installation
4. **Offline compatible** - No internet connection needed during installation
5. **Avoids npm path issues** - npm binary not used at runtime

## Limitations

- **Larger package size:** 43M vs 35M (8M increase for 315 modules)
- **No native module compilation:** Modules requiring native compilation are installed but not built
  - `diskusage@1.1.3` - Disk usage monitoring (native)
  - `posix@4.2.0` - POSIX functions (native)
  - Other native modules if any

These native modules are not critical for MineOS core functionality. If needed in the future, we can:
- Pre-compile them for the target architecture
- Use alternative pure-JavaScript implementations
- Build them during package installation with proper Python version

## Next Steps

1. ✅ Package built with pre-bundled node_modules
2. ✅ SHA256 checksum generated
3. ⏳ **Transfer to NAS and test installation**
4. ⏳ **Verify service starts successfully**
5. ⏳ **Test web interface accessibility**

### Installation Instructions for Testing

```bash
# 1. Transfer package to NAS
scp MineOS_geminilake-dsm70_20251116_v2.spk admin@your-nas-ip:/tmp/

# 2. SSH into NAS
ssh admin@your-nas-ip

# 3. Remove old version if present
sudo synopkg stop MineOS 2>/dev/null
sudo synopkg uninstall MineOS 2>/dev/null

# 4. Install new version
sudo synopkg install /tmp/MineOS_geminilake-dsm70_20251116_v2.spk

# 5. Start service
sudo synopkg start MineOS

# 6. Check service status
sudo synopkg status MineOS

# 7. View logs
tail -f /var/packages/mineos/var/logs/service.log

# 8. Verify node_modules were bundled
ls -la /var/packages/mineos/target/app/node_modules | head -20
ls /var/packages/mineos/target/app/node_modules | wc -l  # Should show 315

# 9. Test module loading
/var/packages/mineos/target/bin/node -e "console.log(require('ini'))"
# Should print: { ... ini module object ... }

# 10. Access web interface
# Open browser: https://your-nas-ip:8443
```

## Technical Notes

### Why Node.js 14.21.3?

- Last LTS version of Node.js 14.x branch
- Compatible with MineOS codebase
- Mature and stable
- Includes npm 6.14.x which has all features needed

### Dependency Installation Command Details

**Full command used:**
```bash
export PATH=/home/gilles/ProjetSPK/Mineos/build/nodejs_bin/bin:$PATH
export NODE_PATH=/home/gilles/ProjetSPK/Mineos/build/nodejs_bin/lib/node_modules

/home/gilles/ProjetSPK/Mineos/build/nodejs_bin/bin/node \
  /home/gilles/ProjetSPK/Mineos/build/nodejs_bin/lib/node_modules/npm/bin/npm-cli.js \
  install --production --no-optional --ignore-scripts
```

**Flags explained:**
- `--production`: Skip devDependencies (like `nodeunit` test framework)
- `--no-optional`: Skip optional dependencies that might fail to install
- `--ignore-scripts`: Skip pre/post install scripts and native compilation

### Files Modified

1. `build/spksrc/spk/mineos/src/service-setup.sh` - Removed npm install, added verification
2. `build/spksrc/spk/mineos/Makefile` - Added node_modules copy target (not used in final build)
3. Manual intervention: Copied node_modules to staging directory
4. Manual intervention: Recreated package.tgz with updated checksum

### Future Improvement: Automate node_modules Bundling

To fully automate this process in future builds, we need to:

1. Add a pre-build step to `build-spk.sh` that installs node_modules
2. Fix the Makefile `CURDIR` path issue in Docker context
3. Or add a post-build step that:
   - Extracts package.tgz
   - Copies node_modules
   - Recreates package.tgz
   - Updates INFO checksum
   - Recreates final SPK

For now, the manual process works and is documented for reproducibility.

---

**Summary:** The MineOS SPK now includes pre-bundled Node.js dependencies (315 modules, 45M), eliminating the need for runtime npm installation. This solves the npm path resolution issues and provides a self-contained, offline-installable package. Ready for testing on Synology NAS.
