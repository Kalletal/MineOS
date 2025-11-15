# Data Model: MineOS-DSM Adaptation

**Feature**: 001-mineos-dsm-adaptation
**Date**: 2025-11-15
**Phase**: 1 - Design

## Overview

This document defines the data structures and relationships for the MineOS-DSM adaptation. MineOS uses a file-based storage model rather than a database, with configuration files, server directories, and backup archives managed through the filesystem.

## Core Entities

### 1. Minecraft Server Instance

**Description**: Represents a configured Minecraft server installation

**Storage Location**: `/volume1/minecraft/servers/<server-name>/`

**Properties**:

| Property | Type | Required | Description | Validation |
|----------|------|----------|-------------|------------|
| name | string | Yes | Unique server identifier | ^[a-zA-Z0-9_-]+$, max 64 chars |
| displayName | string | No | Human-readable name | max 128 chars |
| version | string | Yes | Minecraft version (e.g., "1.20.1") | Valid version from profiles |
| type | enum | Yes | Server type | vanilla, forge, fabric, paper, spigot, bungeecord, pocketmine |
| status | enum | Yes | Current server state | stopped, starting, running, stopping, crashed |
| port | integer | Yes | Server listen port | 1024-65535, unique per server |
| maxMemory | integer | Yes | Maximum Java heap (MB) | 512-8192 (limited by NAS RAM) |
| minMemory | integer | Yes | Minimum Java heap (MB) | 256-maxMemory |
| javaPath | string | No | Custom Java runtime path | Valid executable path |
| serverProperties | object | No | server.properties key-value pairs | Key-value map |
| autoStart | boolean | No | Start server on NAS boot | Default: false |
| created | timestamp | Yes | Creation datetime | ISO 8601 |
| lastModified | timestamp | Yes | Last modification datetime | ISO 8601 |
| owner | string | Yes | DSM user who created server | Valid DSM username |

**File Structure**:
```
/volume1/minecraft/servers/<server-name>/
├── server.jar                 # Minecraft server binary
├── server.properties          # Server configuration
├── eula.txt                   # EULA acceptance
├── world/                     # World data (generated)
├── logs/                      # Server logs
├── plugins/ or mods/          # Mods/plugins (if applicable)
└── .mineos/                   # MineOS metadata
    ├── config.json            # Server instance properties
    ├── console.log            # Recent console output buffer
    └── pid                    # Process ID when running
```

**State Transitions**:
```
stopped --> starting --> running --> stopping --> stopped
         |                       |
         └--> error <------------┘
running --> crashed
```

**Relationships**:
- One server has many Backup Points
- One server has one active User Session (for console access)
- One server may have many Scheduled Tasks

---

### 2. Backup Point

**Description**: Point-in-time snapshot of a server's world data

**Storage Location**: `/volume1/minecraft-backups/<server-name>/`

**Properties**:

| Property | Type | Required | Description | Validation |
|----------|------|----------|-------------|------------|
| backupId | string | Yes | Unique backup identifier | timestamp-based: YYYYMMDD-HHmmss |
| serverName | string | Yes | Associated server name | Must match existing server |
| created | timestamp | Yes | Backup creation time | ISO 8601 |
| type | enum | Yes | Backup trigger | manual, scheduled, pre-restore, pre-upgrade |
| size | integer | Yes | Compressed archive size (bytes) | > 0 |
| worldName | string | Yes | Minecraft world name | From server's level-name property |
| minecraftVersion | string | Yes | Server version at backup time | Snapshot for compatibility |
| compressionFormat | string | Yes | Archive format | tar.gz, tar.bz2 |
| integrity | string | No | Checksum for verification | SHA256 hash |
| description | string | No | User-provided description | max 256 chars |

**File Structure**:
```
/volume1/minecraft-backups/<server-name>/
├── 20251115-143022.tar.gz     # Compressed world backup
├── 20251115-143022.json       # Backup metadata
├── 20251114-120000.tar.gz
└── 20251114-120000.json
```

**Metadata JSON Example**:
```json
{
  "backupId": "20251115-143022",
  "serverName": "survival-main",
  "created": "2025-11-15T14:30:22Z",
  "type": "scheduled",
  "size": 524288000,
  "worldName": "world",
  "minecraftVersion": "1.20.1",
  "compressionFormat": "tar.gz",
  "integrity": "sha256:abc123...",
  "description": "Daily automated backup"
}
```

**Relationships**:
- Many backups belong to one Server Instance
- Backups referenced by Scheduled Tasks (for cleanup policies)

---

### 3. User Session

**Description**: Authenticated web interface session tied to DSM user

**Storage**: In-memory (Express session store), ephemeral

**Properties**:

| Property | Type | Required | Description | Validation |
|----------|------|----------|-------------|------------|
| sessionId | string | Yes | Session identifier (UUID) | UUID v4 |
| username | string | Yes | DSM username | Valid DSM user |
| created | timestamp | Yes | Session start time | ISO 8601 |
| lastActivity | timestamp | Yes | Last request time | ISO 8601 |
| expiresAt | timestamp | Yes | Session expiration | created + 24h default |
| ipAddress | string | Yes | Client IP address | IPv4 or IPv6 |
| userAgent | string | No | Browser user agent | max 512 chars |
| permissions | array | Yes | User's group memberships | ['administrators'] or ['mineos'] |
| activeServer | string | No | Currently viewed server | Server name or null |

**Session Lifecycle**:
- Created on successful authentication
- Renewed on each request (lastActivity updated)
- Expired after 24 hours of inactivity (configurable)
- Destroyed on logout

**Security**:
- Sessions stored in memory (not persisted to disk)
- Session cookies HTTP-only, Secure flag if HTTPS
- CSRF protection via tokens

**Relationships**:
- One session belongs to one DSM user
- One session may view one active Server Instance at a time

---

### 4. Scheduled Task

**Description**: Automated job configuration for server operations

**Storage Location**: `/var/packages/MineOS/etc/cron.config`

**Properties**:

| Property | Type | Required | Description | Validation |
|----------|------|----------|-------------|------------|
| taskId | string | Yes | Unique task identifier | UUID v4 |
| serverName | string | Yes | Target server | Must match existing server |
| taskType | enum | Yes | Operation to perform | backup, restart, stop, start, command |
| schedule | string | Yes | Cron expression | Valid cron: "0 2 * * *" |
| enabled | boolean | Yes | Task active status | Default: true |
| created | timestamp | Yes | Task creation time | ISO 8601 |
| createdBy | string | Yes | User who created task | DSM username |
| lastRun | timestamp | No | Last execution time | ISO 8601 or null |
| lastResult | string | No | Last execution result | success, failure, skipped |
| parameters | object | No | Task-specific parameters | Type-dependent |

**Task Types & Parameters**:

**backup**:
```json
{
  "taskType": "backup",
  "parameters": {
    "retentionDays": 30,
    "compressionFormat": "tar.gz",
    "description": "Daily backup"
  }
}
```

**restart**:
```json
{
  "taskType": "restart",
  "parameters": {
    "gracefulShutdown": true,
    "shutdownDelay": 60
  }
}
```

**command**:
```json
{
  "taskType": "command",
  "parameters": {
    "command": "save-all",
    "requireOnline": true
  }
}
```

**File Format (cron.config)**:
```json
{
  "tasks": [
    {
      "taskId": "uuid-here",
      "serverName": "survival-main",
      "taskType": "backup",
      "schedule": "0 2 * * *",
      "enabled": true,
      "created": "2025-11-15T10:00:00Z",
      "createdBy": "admin",
      "parameters": { "retentionDays": 30 }
    }
  ]
}
```

**Relationships**:
- Many tasks target one Server Instance
- Tasks create Backup Points (when taskType=backup)

---

### 5. Server Profile

**Description**: Downloadable Minecraft server variant metadata

**Storage Location**: `/var/packages/MineOS/var/profiles/profiles.json`

**Properties**:

| Property | Type | Required | Description | Validation |
|----------|------|----------|-------------|------------|
| profileId | string | Yes | Unique profile identifier | e.g., "vanilla-1.20.1" |
| name | string | Yes | Display name | "Minecraft 1.20.1" |
| type | enum | Yes | Server type | vanilla, forge, fabric, etc. |
| version | string | Yes | Minecraft version | Semantic version |
| downloadUrl | string | Yes | Server JAR download URL | Valid HTTPS URL |
| releaseDate | string | Yes | Release date | YYYY-MM-DD |
| minJavaVersion | integer | Yes | Minimum Java version required | 8, 11, 17, 21 |
| recommended | boolean | No | Show as recommended | Default: false |
| stable | boolean | Yes | Stable vs snapshot | Default: true |
| fileSize | integer | No | Expected download size (bytes) | > 0 |
| sha256 | string | No | Checksum for verification | SHA256 hash |

**Profile Sources**:
- Mojang official API (vanilla)
- FTB/CurseForge API (modpacks)
- PaperMC API (paper/spigot)
- Cached locally, refreshed periodically

**Example profiles.json**:
```json
{
  "profiles": [
    {
      "profileId": "vanilla-1.20.1",
      "name": "Minecraft 1.20.1",
      "type": "vanilla",
      "version": "1.20.1",
      "downloadUrl": "https://launcher.mojang.com/v1/objects/.../server.jar",
      "releaseDate": "2023-06-12",
      "minJavaVersion": 17,
      "recommended": true,
      "stable": true,
      "fileSize": 48234567,
      "sha256": "abc123..."
    }
  ],
  "lastUpdated": "2025-11-15T10:00:00Z"
}
```

**Relationships**:
- Many Server Instances use one Profile (at creation time)
- Profiles are independent, read-only metadata

---

## Configuration Files

### MineOS Configuration

**Location**: `/var/packages/MineOS/etc/mineos.conf`

**Format**: INI-style key-value pairs

**Purpose**: Global MineOS settings (ports, paths, SSL)

**Example**:
```ini
use_https = true
socket_host = 0.0.0.0
socket_port = 8443
base_directory = /volume1/minecraft
backup_directory = /volume1/minecraft-backups

ssl_private_key = /var/packages/MineOS/etc/ssl/mineos.key
ssl_certificate = /var/packages/MineOS/etc/ssl/mineos.crt
ssl_cert_chain =

webui_locale = en_US
```

**Loaded by**: webui.js at startup

---

## Data Flow Diagrams

### Server Creation Flow

```
User (Web UI)
    |
    v
POST /api/servers/create
    |
    v
[Validate input]
    |
    v
[Check profile exists] --> profiles.json
    |
    v
[Create directory structure] --> /volume1/minecraft/servers/<name>/
    |
    v
[Download server.jar] --> profile.downloadUrl
    |
    v
[Generate config.json] --> .mineos/config.json
    |
    v
[Write server.properties]
    |
    v
[Return server instance data]
    |
    v
User sees new server in list
```

### Backup Creation Flow

```
Scheduled Task (cron) OR User (Web UI)
    |
    v
[Check server exists]
    |
    v
[Determine if server running]
    |
    v-- running --> [Send save-all command]
    |                      |
    |                      v
    |                [Wait for save completion]
    |
    v
[Create backup directory if needed]
    |
    v
[Compress world/ directory] --> tar.gz
    |
    v
[Calculate SHA256 checksum]
    |
    v
[Write metadata JSON]
    |
    v
[Apply retention policy] --> delete old backups
    |
    v
[Return backup point data]
```

### Authentication Flow

```
User --> Login Form (username, password)
    |
    v
POST /auth/login
    |
    v
auth-dsm.js: authenticate_dsm(username, password)
    |
    v
Execute: synouser --auth <username> <password>
    |
    v-- success --> [Check group membership]
    |                       |
    |                       v
    |                 [Create session]
    |                       |
    |                       v
    |                 [Return session cookie]
    |
    v-- failure --> [Return 401 Unauthorized]
```

## Validation Rules

### Server Name Validation
- Must be unique within /volume1/minecraft/servers/
- Alphanumeric, dash, underscore only: `^[a-zA-Z0-9_-]+$`
- Maximum 64 characters
- Cannot be ".", "..", or start with "."

### Port Validation
- Range: 1024-65535 (non-privileged ports)
- Must not conflict with MineOS web UI port (8443 default)
- Must be unique across all servers on the NAS
- Check if port in use before starting server

### Memory Validation
- Minimum: 256 MB (absolute minimum for Minecraft)
- Maximum: 80% of available NAS RAM (e.g., 6400 MB for 8GB NAS)
- minMemory <= maxMemory
- Warn if total allocated memory across all servers > available RAM

### Backup Retention
- Default: Keep 30 days
- Minimum: 1 day
- Maximum: 365 days or unlimited (-1)
- Delete oldest first when limit reached

## File Permissions

All files created by MineOS must follow DSM security model:

```
Owner: mineos (dedicated system user)
Group: mineos
Permissions:
  - Directories: 0750 (rwxr-x---)
  - Configuration: 0640 (rw-r-----)
  - Executables: 0750 (rwxr-x---)
  - World data: 0640 (rw-r-----)
  - Backups: 0640 (rw-r-----)
```

## Data Migration

### From MineOS-node (upstream)

If users have existing MineOS-node installation on Linux:

**Migration Path**:
1. Export servers: tar each server directory
2. Copy tars to DSM: /volume1/minecraft/migration/
3. Import wizard: extract and validate each server
4. Migrate configs: adapt paths in server.properties
5. Recreate cron tasks manually (different format)

**Compatibility**:
- Server world data: 100% compatible
- server.properties: 100% compatible
- MineOS config: Needs path adaptation
- Backups: Compatible if tar.gz format

## References

- MineOS-node upstream: https://github.com/hexparrot/mineos-node
- Minecraft server.properties: https://minecraft.wiki/w/Server.properties
- Java memory tuning: https://aikar.co/2018/07/02/tuning-the-jvm-g1gc-garbage-collector-flags-for-minecraft/
