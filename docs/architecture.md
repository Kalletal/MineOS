# MineOS-DSM Architecture

Technical overview of the MineOS adaptation for Synology DSM

## Overview

MineOS-DSM is a port of the upstream [MineOS-node](https://github.com/hexparrot/mineos-node) web-based Minecraft server manager to run as a native Synology DSM 7.x package (SPK).

### Key Design Principles

1. **DSM-First Compatibility**: Integrate seamlessly with DSM services and conventions
2. **SPK Standards Compliance**: Follow Synology package development guidelines
3. **Conservation of MineOS Core**: Preserve upstream functionality, minimize invasive changes
4. **Security**: Run as non-privileged user, use DSM authentication
5. **Resource Optimization**: Efficient use of NAS resources

## Architecture Diagram

```
┌─────────────────────────────────────────────────────────────┐
│                    Synology DSM 7.x                         │
├─────────────────────────────────────────────────────────────┤
│                                                              │
│  ┌──────────────┐        ┌─────────────────┐              │
│  │ Package      │        │ DSM Auth System │              │
│  │ Center       │◄───────┤ (synouser)      │              │
│  └──────┬───────┘        └────────▲────────┘              │
│         │                          │                        │
│         │ manages                  │ authenticates          │
│         ▼                          │                        │
│  ┌─────────────────────────────────┴──────────────┐       │
│  │         MineOS Package (SPK)                    │       │
│  ├─────────────────────────────────────────────────┤       │
│  │                                                  │       │
│  │  ┌──────────────┐      ┌────────────────────┐  │       │
│  │  │ webui-dsm.js │──────►│ DSM Init Module    │  │       │
│  │  │ (Entry Point)│      │ (dsm-init.js)      │  │       │
│  │  └──────┬───────┘      └───┬────────────────┘  │       │
│  │         │                  │                    │       │
│  │         │                  ├─► paths-dsm.js    │       │
│  │         │                  ├─► auth-dsm.js     │       │
│  │         │                  ├─► config-loader   │       │
│  │         │                  └─► auth-patch.js   │       │
│  │         │                                        │       │
│  │         ▼                                        │       │
│  │  ┌─────────────────────────────────────┐       │       │
│  │  │   Upstream MineOS-node              │       │       │
│  │  │   (webui.js, mineos.js, server.js)  │       │       │
│  │  └───────────────┬─────────────────────┘       │       │
│  │                  │                              │       │
│  └──────────────────┼──────────────────────────────┘       │
│                     │                                       │
└─────────────────────┼───────────────────────────────────────┘
                      │
         ┌────────────┴─────────────┐
         ▼                          ▼
   ┌──────────┐            ┌────────────────┐
   │ Minecraft│            │ File System    │
   │ Servers  │            │ /volume1/      │
   │ (Java)   │            │ minecraft/     │
   └──────────┘            └────────────────┘
```

## Component Architecture

### SPK Package Structure

```
/var/packages/MineOS/
├── INFO                    # Package metadata
├── target/                 # Application files
│   ├── webui-dsm.js       # DSM entry point wrapper
│   ├── webui.js           # Upstream MineOS entry point
│   ├── mineos.js          # Upstream server management
│   ├── server.js          # Upstream REST API
│   ├── auth.js            # Upstream authentication (patched)
│   ├── dsm-patches/       # DSM-specific modules
│   │   ├── dsm-init.js    # Initialization orchestrator
│   │   ├── auth-dsm.js    # DSM synouser authentication
│   │   ├── auth-patch.js  # Runtime patching for auth.js
│   │   ├── paths-dsm.js   # DSM path mappings
│   │   └── config-loader-dsm.js  # Config loading
│   └── html/              # Upstream web UI (Angular)
├── etc/                   # Configuration
│   ├── mineos.conf        # Main configuration
│   └── ssl/
│       ├── mineos.key     # SSL private key
│       └── mineos.crt     # SSL certificate
└── var/                   # Runtime data
    ├── mineos.pid         # Process ID file
    └── logs/
        └── mineos.log     # Application logs
```

### Data Storage

```
/volume1/
├── minecraft/             # Server data (preserved on upgrade/uninstall)
│   ├── servers/           # Individual server instances
│   │   └── [server-name]/
│   │       ├── server.jar
│   │       ├── world/
│   │       └── .mineos/
│   │           └── config.json
│   ├── archive/           # Archived servers
│   └── import/            # Import staging
└── minecraft-backups/     # Backup storage (preserved)
    └── [server-name]/
        └── [timestamp].tar.gz
```

## Component Details

### 1. Entry Point: webui-dsm.js

**Purpose**: DSM-specific entry point that initializes DSM environment before loading upstream code

**Responsibilities**:
- Initialize DSM patches and configuration
- Patch `require()` to intercept config loading
- Inject DSM config file path into `process.argv`
- Load original `webui.js` with DSM environment active

**Flow**:
```javascript
1. Call dsmInit.initializeDSM()
2. Patch require() for 'ini' module
3. Override process.argv with DSM config path
4. require('./webui.js')  // Original MineOS entry
```

**Why**: Non-invasive approach - preserves upstream code integrity

---

### 2. DSM Init Module: dsm-init.js

**Purpose**: Orchestrates all DSM-specific initialization

**Responsibilities**:
- Detect DSM environment
- Apply authentication patches
- Ensure required directories exist
- Log initialization status

**Flow**:
```javascript
1. Check if running in DSM (pathsDSM.isDSMEnvironment())
2. Apply auth patch (authPatch.applyAuthPatch())
3. Create directories (ensureDirectories())
4. Log completion
```

---

### 3. DSM Authentication: auth-dsm.js

**Purpose**: Replace `/etc/shadow` authentication with DSM synouser

**Key Functions**:

#### `authenticate_dsm(username, password, callback)`
- Sanitizes username (prevent command injection)
- Calls `/usr/syno/bin/synouser --auth`
- On success, checks group membership
- Returns username or false

#### `checkGroupMembership(username, callback)`
- Checks if user in `administrators` group
- If not, checks if user in `mineos` group
- Returns true/false

**Security**:
- Username sanitization: `username.replace(/[^a-zA-Z0-9_-]/g, '')`
- Password encoding: Base64 to avoid shell escaping issues
- Group-based access control

---

### 4. DSM Paths: paths-dsm.js

**Purpose**: Map MineOS paths to DSM-compliant locations

**Path Mappings**:
```javascript
{
  BASE_DIRECTORY: '/volume1/minecraft',
  BACKUP_DIRECTORY: '/volume1/minecraft-backups',
  CONFIG_FILE: '/var/packages/MineOS/etc/mineos.conf',
  SSL_KEY: '/var/packages/MineOS/etc/ssl/mineos.key',
  // ... etc
}
```

**Key Functions**:
- `getPath(key)`: Get specific path
- `applyDSMPaths(config)`: Override config with DSM paths
- `isDSMEnvironment()`: Detect if running in DSM

---

### 5. Config Loader: config-loader-dsm.js

**Purpose**: Load configuration from DSM locations

**Responsibilities**:
- Load INI config from `/var/packages/MineOS/etc/mineos.conf`
- Apply DSM path overrides
- Provide defaults for missing values
- Save config back to DSM location

**Why**: Original MineOS expects `/etc/mineos.conf`, we need DSM-specific path

---

### 6. Auth Patch: auth-patch.js

**Purpose**: Runtime patching of upstream `auth.js`

**Approach**:
```javascript
const originalAuth = require('../auth');

// Test DSM auth availability
authDSM.testDSMAuth((isAvailable) => {
  if (isAvailable) {
    // Replace authenticate_shadow with DSM version
    originalAuth.authenticate_shadow = authDSM.authenticate_dsm;
  }
});
```

**Why**: Minimal invasive changes to upstream code

---

## Lifecycle Scripts

### Installation Flow

```
preinstall
    ↓
  Check DSM version ≥ 7.0
  Check architecture (x86_64)
  Check Java availability
  Check disk space
    ↓
postinst
    ↓
  Create mineos user/group (synouser)
  Create directories (/var/packages/, /volume1/)
  Generate SSL certificate
  Copy config template
  Set permissions
  npm install (if needed)
    ↓
Service Start
    ↓
  start-stop-status start
    ↓
  Find Node.js binary
  Set environment variables
  Start: node webui-dsm.js
  Save PID to file
```

### Service Management

**start-stop-status Script**:
- `start`: Launch Node.js as mineos user
- `stop`: Graceful shutdown (wait 30s, kill if needed)
- `status`: Check if process running (exit code 0/1)

**PID File**: `/var/packages/MineOS/var/mineos.pid`

---

## Upgrade Flow

```
preupgrade
    ↓
  Stop all running Minecraft servers
  Backup config to /tmp/mineos-upgrade/
  Record current version
    ↓
Install New Version
    ↓
postupgrade
    ↓
  Restore config (merge with new defaults)
  Check version compatibility
  Run migration scripts (if needed)
  Update permissions
  Restart service
  Clean up temp files
```

**Data Preservation**:
- `/volume1/minecraft/` - **PRESERVED**
- `/volume1/minecraft-backups/` - **PRESERVED**
- `/var/packages/MineOS/etc/` - **MERGED**

---

## Uninstall Flow

```
preuninst
    ↓
  Stop all Minecraft servers gracefully
  Stop MineOS service
    ↓
postuninst
    ↓
  Optional: Remove /var/packages/MineOS/
  Optional: Prompt to keep/delete /volume1/minecraft/
  Optional: Remove mineos user/group
```

**Default Behavior**: Preserve server data and backups

---

## Security Model

### User Isolation

- **Service User**: `mineos` (non-privileged, no login)
- **Process Owner**: mineos
- **File Ownership**: mineos:mineos
- **Permissions**: 750 for directories, 640 for configs

### Authentication

- **Method**: DSM synouser authentication
- **Authorization**: Group-based (administrators or mineos)
- **Fallback**: Original methods if DSM unavailable (dev mode)

### Network

- **Protocol**: HTTPS (TLS 1.2+)
- **Certificate**: Self-signed (generated during install)
- **Port**: 8443 (configurable)
- **Binding**: 0.0.0.0 (all interfaces)

---

## Build System

### spksrc Framework

MineOS uses the [spksrc](https://github.com/SynoCommunity/spksrc) cross-compilation framework:

1. **Makefile** (`build/spksrc/spk/mineos/Makefile`):
   - Defines package metadata
   - Specifies dependencies
   - Defines install targets

2. **Source Files** (`build/spksrc/spk/mineos/src/`):
   - Installer wrapper
   - Service setup script
   - Configuration templates
   - Package icons

3. **Cross-Compilation**:
   - Docker-based toolchain
   - Geminilake architecture target
   - Node.js 14 runtime (bundled or system)

### Build Output

```
build/spksrc/packages/
└── MineOS_geminilake-dsm7_1.0.0-1.spk
```

---

## Integration Points

### With DSM

| Component | Integration Method | Purpose |
|-----------|-------------------|---------|
| Package Manager | SPK format, INFO file | Installation/lifecycle |
| User Management | synouser/synogroup | Authentication |
| File System | /volume1/, /var/packages/ | Data storage |
| Logging | syslog (future) | Audit logging |
| Firewall | Service port declaration | Port 8443 access |
| Web Server | Reverse proxy (optional) | Custom domains |

### With Upstream MineOS

| Upstream Component | Integration | DSM Adaptation |
|-------------------|-------------|----------------|
| webui.js | Wrapped by webui-dsm.js | Inject DSM config |
| auth.js | Patched at runtime | Replace shadow auth |
| mineos.js | Uses patched paths | DSM directories |
| config | Intercepted loading | DSM location |

---

## Testing Strategy

### Phase 1: Installation Testing (T050-T057)
- Fresh install on DS920+
- User/group creation
- Directory permissions
- Service startup
- Web UI access
- Authentication

### Phase 2: Functional Testing (Future)
- Server creation
- Start/stop operations
- Backup/restore
- Upgrades
- Multi-server scenarios

### Phase 3: Integration Testing (Future)
- DSM reverse proxy
- Resource limits
- Auto-start on boot
- NAS shutdown handling

---

## Performance Considerations

### Resource Usage

- **Memory**: ~150MB for MineOS web UI
- **CPU**: Minimal (event-driven Node.js)
- **Disk I/O**: Moderate during backups
- **Network**: Minimal (web UI + Minecraft server traffic)

### Scalability

- Supports multiple Minecraft servers (limited by NAS resources)
- Each Minecraft server: 1-8GB RAM recommended
- Typical DS920+: 4-8GB RAM → 1-2 servers comfortable

---

## Future Enhancements

1. **DSM Syslog Integration**: Send logs to DSM Log Center
2. **Resource Monitoring**: Real-time CPU/memory graphs
3. **Notification Integration**: DSM notifications for server crashes
4. **Package Center Search**: Submit to SynoCommunity repository
5. **Wizard Setup**: First-time configuration wizard
6. **Docker Support**: Run Minecraft in containers for better isolation

---

## References

- [Synology Developer Guide](https://help.synology.com/developer-guide/)
- [spksrc Framework](https://github.com/SynoCommunity/spksrc/wiki)
- [MineOS-node Upstream](https://github.com/hexparrot/mineos-node)
- [DSM Package Structure](https://help.synology.com/developer-guide/create_package/PackageFormat.html)
