# MineOS-DSM Build Instructions

This document describes how to build the MineOS SPK package for Synology DSM.

## Prerequisites

- Linux or macOS development environment
- Docker installed and running
- Git with submodules initialized
- At least 10GB free disk space for build environment

## Build System Overview

MineOS uses the **spksrc** framework from SynoCommunity to cross-compile and package the application for Synology DSM platforms.

### Directory Structure

```
Mineos/
├── build/
│   └── spksrc/           # spksrc framework (git submodule)
│       └── spk/
│           └── mineos/   # MineOS package definition
├── spk/                  # SPK metadata and scripts
├── mineos-node/
│   ├── upstream/         # Original mineos-node (git submodule)
│   └── dsm-patches/      # DSM-specific adaptations
└── docs/                 # Documentation
```

## Building the Package

### Step 1: Initialize Submodules

```bash
cd /home/gilles/ProjetSPK/Mineos
git submodule update --init --recursive
```

### Step 2: Set Up spksrc Docker Environment

The spksrc framework uses Docker containers for cross-compilation. Initialize the build environment:

```bash
cd build/spksrc
docker pull synocommunity/spksrc
```

### Step 3: Build for Geminilake (DS920+)

Build the SPK package for the geminilake architecture (DS920+):

```bash
cd build/spksrc
make setup  # First time only - downloads toolchains
cd spk/mineos
make arch-geminilake-7.0
```

This will:
1. Set up the cross-compilation toolchain for geminilake
2. Copy MineOS files to the staging directory
3. Run npm install for Node.js dependencies (if configured)
4. Package everything into an SPK file

### Step 4: Locate the Built Package

The SPK file will be created in:
```
build/spksrc/packages/MineOS_geminilake-dsm7_1.0.0-1.spk
```

## Building for Other Architectures

### For DS918+ / DS718+ / DS218+ (apollolake)

```bash
cd build/spksrc/spk/mineos
make arch-apollolake-7.0
```

### For Generic x86_64

```bash
cd build/spksrc/spk/mineos
make arch-x86-64-7.0
```

## Node.js Bundling

Currently, the build system expects Node.js 14 to be available on the target DSM system or bundled with the package.

### Option 1: System Node.js (Current Approach)

The package expects Node.js 14 to be installed on the DSM system. The start-stop-status script searches for Node.js in:
- `/var/packages/Node.js_v14/target/bin/node`
- `/usr/local/bin/node`
- `/usr/bin/node`

### Option 2: Bundle Node.js (Future Enhancement)

To bundle Node.js 14 with the package:

1. Add nodejs14 as a dependency in the Makefile:
   ```makefile
   DEPENDS = cross/nodejs14
   ```

2. Update the install target to include Node.js binaries

3. Modify start-stop-status to use bundled Node.js:
   ```bash
   NODE_BIN="${SYNOPKG_PKGDEST}/bin/node"
   ```

## Development Workflow

### Making Changes to DSM Patches

1. Edit files in `mineos-node/dsm-patches/`
2. Test locally if possible
3. Rebuild the package: `make arch-geminilake-7.0`
4. Install on test NAS

### Updating SPK Scripts

1. Edit files in `spk/scripts/`
2. Changes will be picked up automatically by installer wrapper
3. Rebuild the package

### Updating Package Metadata

Edit `spk/INFO` and `build/spksrc/spk/mineos/Makefile`:
- Version numbers
- Architecture support
- Dependencies
- Display name, description, etc.

## Troubleshooting

### Build Fails with "No rule to make target"

Ensure all submodules are initialized:
```bash
git submodule update --init --recursive
```

### Docker Permission Errors

Add your user to the docker group:
```bash
sudo usermod -aG docker $USER
newgrp docker
```

### Missing Dependencies

The spksrc framework will download required cross-compilation toolchains automatically on first build. This can take significant time and disk space.

### Icon Missing

Create proper PNG icons:
- `spk/PACKAGE_ICON.PNG` (256x256)
- `spk/PACKAGE_ICON_120.PNG` (120x120)

Then update the Makefile icon reference or create a symlink in `build/spksrc/spk/mineos/src/`

## Manual Package Creation (Alternative)

If you prefer to create the SPK manually without spksrc:

1. Create package.tgz with all files from `spk/`
2. Create INFO file with metadata
3. Create SPK archive: `tar -cf MineOS.spk INFO package.tgz [scripts]`

This is not recommended as it bypasses cross-compilation and dependency management.

## Next Steps

After building the package:
1. Copy SPK to your DS920+ NAS
2. Install via Package Center > Manual Install
3. Check installation in `/var/packages/MineOS/`
4. Access web interface at `https://your-nas-ip:8443`
5. Review logs in `/var/packages/MineOS/var/logs/`

## References

- [spksrc Documentation](https://github.com/SynoCommunity/spksrc/wiki)
- [DSM Package Structure](https://help.synology.com/developer-guide/)
- [MineOS-node Upstream](https://github.com/hexparrot/mineos-node)
