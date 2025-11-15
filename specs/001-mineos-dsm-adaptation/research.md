# Research: MineOS-DSM Adaptation

**Feature**: 001-mineos-dsm-adaptation
**Date**: 2025-11-15
**Phase**: 0 - Research & Technical Decisions

## Overview

This document consolidates research findings and technical decisions for adapting MineOS-node to run as a Synology SPK package on DSM 7.2. Research focuses on resolving unknowns identified in the Constitution Check.

## Research Areas

### 1. DSM Authentication Integration

**Decision**: Use DSM synouser/synogroup commands for authentication, fallback to PAM if available

**Rationale**:
- DSM provides `/usr/syno/bin/synouser` and `/usr/syno/bin/synogroup` commands for user management
- These commands work without root privileges when properly configured
- MineOS currently uses /etc/shadow authentication which requires root - incompatible with DSM security model
- PAM authentication may be available as fallback for DSM 7.x systems

**Implementation Approach**:
1. Replace auth.js authenticate_shadow function with DSM-specific authentication
2. Use child_process.exec to call synouser with provided credentials
3. Verify user belongs to administrators group or custom "mineos" group
4. Session management remains unchanged (Passport.js)

**Alternatives Considered**:
- **Direct PAM integration**: More portable but requires C bindings, may not work in non-privileged context
- **LDAP/AD integration**: Overkill for single-NAS deployment, adds complexity
- **Custom user database**: Violates DSM integration principle, creates duplicate user management

**Code Changes Required**:
- Modify `auth.js` to add `authenticate_dsm()` function
- Update webui.js to use DSM auth instead of shadow auth
- Add error handling for DSM-specific authentication failures

### 2. spksrc Package Structure

**Decision**: Use standard spksrc cross-compilation framework with custom service scripts

**Rationale**:
- spksrc is the official Synology 3rd-party package development framework
- Handles cross-compilation for multiple architectures (geminilake/x86_64 for DS920+)
- Provides dependency management (Node.js, Java can be specified as dependencies)
- Well-documented and actively maintained by Synology community

**SPK Package Structure**:

```
MineOS-x.x.x-DSM.spk (final package)
├── INFO                    # Package metadata (version, arch, deps, conflicts)
├── PACKAGE_ICON*.PNG       # Icons for Package Center
├── scripts/
│   ├── installer          # Main installation logic
│   ├── start-stop-status  # Service management (start/stop/status)
│   ├── preinstall         # Check dependencies, create user
│   ├── postinst           # Configure service, generate certs
│   ├── preuninst          # Stop service, backup config
│   ├── postuninst         # Remove user (optional)
│   ├── preupgrade         # Stop service, backup data
│   └── postupgrade        # Migrate config, restart service
├── conf/
│   ├── privilege          # Required system privileges
│   └── resource           # Web UI port configuration
└── package.tgz            # Compressed application files
    └── [MineOS-node files + Node.js runtime]
```

**INFO File Key Fields**:
```ini
package="MineOS"
version="1.0.0-DSM1"
arch="geminilake apollolake x86_64"
os_min_ver="7.0-40000"
description="Minecraft server management for Synology NAS"
maintainer="[Your Name]"
startable="yes"
ctl_stop="yes"
```

**Alternatives Considered**:
- **Manual SPK creation**: Error-prone, no dependency management, harder to maintain
- **Docker-based approach**: Requires Docker package, higher overhead, less integrated with DSM
- **Native compilation on DSM**: No cross-compilation, limited to single architecture

**Build Process**:
1. Clone spksrc repository
2. Create `spksrc/spk/mineos/` directory with Makefile
3. Define dependencies (Node.js 14, Java, rdiff-backup, screen, rsync)
4. Configure cross-compilation toolchain for geminilake
5. Build with `make arch-geminilake-7.0`
6. Test SPK installation on DS920+ DSM 7.2

### 3. Package Upgrade Strategy

**Decision**: Use DSM upgrade hooks with data preservation in /volume1/

**Rationale**:
- User data (servers, backups) must survive upgrades
- Application code in /var/packages/MineOS/ is ephemeral and replaced
- DSM provides preupgrade/postupgrade hooks for migration logic
- Config file migration handled separately from data files

**Upgrade Flow**:

1. **preupgrade script**:
   - Stop all running Minecraft servers gracefully
   - Back up /var/packages/MineOS/etc/mineos.conf to /tmp/mineos-upgrade/
   - Record current package version
   - Verify /volume1/minecraft/ data integrity

2. **Package replacement**:
   - DSM removes old /var/packages/MineOS/ contents
   - Installs new version

3. **postupgrade script**:
   - Restore config from /tmp/mineos-upgrade/ (merge with new defaults if needed)
   - Run any data migration scripts (e.g., server.properties format changes)
   - Update file permissions if needed
   - Restart MineOS service
   - Clean up /tmp/mineos-upgrade/

**Data Separation**:
- **Immutable during upgrade**: /volume1/minecraft/ (server data), /volume1/minecraft-backups/
- **Preserved and migrated**: /var/packages/MineOS/etc/ (config files)
- **Replaced**: /var/packages/MineOS/target/ (application code)

**Version Compatibility**:
- Use semantic versioning: MAJOR.MINOR.PATCH-DSMX
- MAJOR changes: Breaking config format, require manual intervention
- MINOR changes: New features, auto-migration
- PATCH changes: Bug fixes, no migration needed
- DSMX: DSM-specific build number

**Alternatives Considered**:
- **In-place updates**: Risk of partial failure leaving system in broken state
- **No upgrade support**: Forces uninstall/reinstall, user must manually backup
- **Database migrations**: N/A, MineOS uses file-based storage

**Testing Requirements**:
- Test upgrade from v1.0.0-DSM1 to v1.0.1-DSM1 (patch)
- Test upgrade from v1.0.0-DSM1 to v1.1.0-DSM1 (minor)
- Test upgrade with running servers
- Test upgrade with no servers
- Verify config merging doesn't lose custom settings

### 4. Audit Logging Implementation

**Decision**: Extend existing MineOS winston logging with DSM syslog integration

**Rationale**:
- MineOS already uses winston for logging
- DSM provides centralized logging via syslog
- Audit requirements: track server start/stop, backups, config changes, authentication
- Logs should be available in both MineOS UI and DSM Log Center

**Logging Architecture**:

```javascript
// logger-dsm.js - DSM-aware logging wrapper
const winston = require('winston');
const SyslogTransport = require('winston-syslog').Syslog;

const logger = winston.createLogger({
  transports: [
    // Local file logging (existing)
    new winston.transports.File({
      filename: '/var/packages/MineOS/var/logs/mineos.log',
      level: 'info'
    }),

    // DSM syslog integration
    new SyslogTransport({
      host: 'localhost',
      port: 514,
      protocol: 'unix',
      path: '/dev/log',
      facility: 'local0',
      app_name: 'MineOS',
      level: 'info'
    })
  ],
  format: winston.format.combine(
    winston.format.timestamp(),
    winston.format.json()
  )
});

// Audit-specific logging
logger.audit = (user, action, details) => {
  logger.info({
    type: 'audit',
    user: user,
    action: action,
    details: details,
    timestamp: new Date().toISOString()
  });
};
```

**Audit Events to Log**:
- User authentication (success/failure)
- Server lifecycle (create, delete, start, stop, restart)
- Backup operations (create, restore, delete)
- Configuration changes (server.properties, MineOS config)
- File operations (upload, delete large files)
- System errors (crash, out-of-memory)

**Log Rotation**:
- Use DSM's built-in log rotation for syslog
- Implement size-based rotation for local logs (max 50MB, keep 5 files)
- Retention: 30 days for audit logs, 7 days for debug logs

**Alternatives Considered**:
- **Database logging**: Overkill, adds dependency, file-based sufficient
- **External logging service**: Not suitable for NAS environment, network dependency
- **DSM only logging**: Loses local log access in MineOS UI, requires DSM admin access

**Security Considerations**:
- Log files owned by mineos user, read-only for mineos group
- Sensitive data (passwords, tokens) never logged
- Log injection protection (sanitize user input before logging)

### 5. Node.js 14 Dependency Management

**Decision**: Bundle Node.js 14 with SPK package using spksrc dependency system

**Rationale**:
- MineOS-node requires Node.js 14.x (specified by user)
- DSM 7.2 may have different Node.js version or none
- spksrc can cross-compile Node.js as a dependency
- Bundling ensures consistent runtime environment

**Dependency Declaration in Makefile**:
```makefile
SPK_NAME = mineos
SPK_VERS = 1.0.0
SPK_REV = 1

DEPENDS = cross/node-v14 cross/openjdk cross/rdiff-backup cross/screen cross/rsync

MAINTAINER = Your Name
DESCRIPTION = Minecraft server management for Synology NAS
HOMEPAGE = https://github.com/hexparrot/mineos-node
LICENSE = GPL-3.0

include ../../mk/spksrc.spk.mk
```

**Node.js Version Pinning**:
- Use Node.js 14.21.3 (latest 14.x LTS)
- Lock npm dependencies with package-lock.json
- Test compatibility with MineOS-node dependencies

**Runtime Path Configuration**:
- Node.js binary: /var/packages/MineOS/target/bin/node
- npm modules: /var/packages/MineOS/target/node_modules/
- Update start-stop-status script to use bundled Node.js

**Alternatives Considered**:
- **System Node.js**: Not guaranteed to be available or correct version
- **Docker**: Higher overhead, requires Docker package
- **Node Version Manager (nvm)**: Adds complexity, not suitable for SPK

### 6. Java Runtime for Minecraft Servers

**Decision**: Use DSM Java package as dependency, bundle OpenJDK 21 as fallback

**Rationale**:
- Minecraft servers require Java runtime
- DSM has Java package available in Package Center
- Different Minecraft versions need different Java versions (8, 11, 17, 21)
- Bundling all Java versions would create huge SPK

**Strategy**:
1. Declare optional dependency on Synology Java 8/11/17 packages
2. Provide guidance in installation wizard if Java not installed
3. For critical versions, bundle minimal JRE as last resort
4. Use update-alternatives pattern to select Java version per server

**Java Selection Logic**:
```bash
# In start-stop-status script
find_java() {
  # Check for DSM-installed Java
  if [ -x /var/packages/Java8/target/j2sdk-image/bin/java ]; then
    JAVA_HOME="/var/packages/Java8/target/j2sdk-image"
  elif [ -x /var/packages/Java11/target/j2sdk-image/bin/java ]; then
    JAVA_HOME="/var/packages/Java11/target/j2sdk-image"
  # Check for bundled Java
  elif [ -x /var/packages/MineOS/target/jre/bin/java ]; then
    JAVA_HOME="/var/packages/MineOS/target/jre"
  else
    echo "ERROR: Java runtime not found"
    exit 1
  fi
  export JAVA_HOME
  export PATH="$JAVA_HOME/bin:$PATH"
}
```

**Per-Server Java Version**:
- Store java_version preference in server config
- MineOS validates Java version before starting server
- Display warning if wrong Java version

**Alternatives Considered**:
- **Bundle all Java versions**: 500MB+ package size, unacceptable
- **Require manual Java install**: Poor user experience, defeats purpose
- **OpenJDK download on demand**: Network dependency, license concerns

## Technical Risks & Mitigations

| Risk | Impact | Likelihood | Mitigation |
|------|--------|------------|------------|
| spksrc build complexity | High - blocks package creation | Medium | Study existing spksrc packages, start with minimal config |
| DSM auth integration fails | High - no user login | Low | Fallback to local user database, test early |
| Node.js 14 compilation fails | High - app won't run | Low | Use pre-built Node.js binaries if cross-compile fails |
| Minecraft servers won't start | High - core functionality broken | Medium | Extensive testing with multiple MC versions, clear Java requirements |
| Package upgrade loses data | Critical - user data loss | Low | Rigorous testing, backup/restore in upgrade scripts |
| Memory exhaustion on DS920+ | Medium - crashes, poor UX | Medium | Document memory limits, default conservative settings |

## Dependencies Summary

**Build-time**:
- spksrc framework
- Cross-compilation toolchain (geminilake)
- Git (for cloning MineOS-node)

**Runtime - Bundled**:
- Node.js 14.21.3
- npm packages (from MineOS-node package.json)
- rdiff-backup (for backups)
- screen (for persistent sessions)
- rsync 3.1+ (for file operations)

**Runtime - Optional/External**:
- Java 8/11/17/21 (from DSM Java packages)
- curl (usually present in DSM)

**Runtime - DSM System**:
- synouser/synogroup commands
- syslog for logging
- DSM firewall
- Volume management

## Next Steps (Phase 1)

1. Generate data-model.md from spec entities
2. Create API contracts for web interface (existing MineOS API to document)
3. Update agent context with spksrc and DSM-specific information
4. Re-evaluate constitution check with detailed design

## References

- [spksrc Documentation](https://github.com/SynoCommunity/spksrc)
- [Synology DSM Developer Guide](https://help.synology.com/developer-guide/)
- [MineOS-node GitHub](https://github.com/hexparrot/mineos-node)
- [Node.js 14 Documentation](https://nodejs.org/dist/latest-v14.x/docs/api/)
- [DSM 7.x Package Structure](https://help.synology.com/developer-guide/synology_package/)
