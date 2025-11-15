# Feature Specification: MineOS-DSM Adaptation

**Feature Branch**: `001-mineos-dsm-adaptation`
**Created**: 2025-11-15
**Status**: Draft
**Input**: User description: "Je veux juste que tu adaptes l'application Mineos-node pour DSM"

## User Scenarios & Testing *(mandatory)*

### User Story 1 - Install MineOS on Synology NAS via Package Center (Priority: P1)

A Synology DS920+ owner wants to install MineOS on their NAS to host Minecraft servers. They navigate to Package Center, search for MineOS, and install it with a few clicks without needing command-line access or technical Linux knowledge.

**Why this priority**: This is the foundation - users must be able to install the package before using any other features. This represents the minimum viable product.

**Independent Test**: Can be fully tested by installing the SPK package through Package Center and verifying the service starts successfully, delivering the ability to access the web interface.

**Acceptance Scenarios**:

1. **Given** Package Center is open, **When** user searches for "MineOS" and clicks Install, **Then** package installs successfully without errors
2. **Given** MineOS is installed, **When** installation completes, **Then** user receives confirmation and can access the web interface on the configured port
3. **Given** MineOS is installed, **When** user navigates to the configured URL, **Then** login page appears and accepts valid DSM user credentials
4. **Given** MineOS installation failed, **When** error occurs, **Then** clear error message explains the issue in French and English

---

### User Story 2 - Create and Manage Minecraft Servers (Priority: P2)

A user wants to create multiple Minecraft servers (vanilla, modded, different versions) through the web interface, start/stop them, and monitor their status in real-time without touching configuration files manually.

**Why this priority**: This is the core functionality of MineOS - server management. Once installed, this is what users will use daily.

**Independent Test**: Can be tested by creating a new server through the web UI, starting it, connecting from Minecraft client, and viewing console output, delivering functional Minecraft server hosting.

**Acceptance Scenarios**:

1. **Given** user is logged into MineOS web interface, **When** they click "Create Server" and select a Minecraft version, **Then** new server is created in /volume1/minecraft/ with correct permissions
2. **Given** server exists, **When** user clicks "Start", **Then** server launches and status shows "Running" within 30 seconds
3. **Given** server is running, **When** user views console, **Then** real-time log output appears without page refresh
4. **Given** server is running, **When** user sends command through console, **Then** command executes on server and response appears immediately
5. **Given** multiple servers exist, **When** user views server list, **Then** all servers show correct status, memory usage, and player count

---

### User Story 3 - Automated Backups and Restore (Priority: P3)

A user wants to schedule automatic backups of their Minecraft worlds to protect against data loss, and be able to restore to a previous backup if something goes wrong (corruption, griefers, etc.).

**Why this priority**: Critical for data safety but servers can operate without it. Users can manually copy files as a workaround initially.

**Independent Test**: Can be tested by configuring a backup schedule, waiting for backup to execute, then restoring from that backup and verifying world state, delivering data protection functionality.

**Acceptance Scenarios**:

1. **Given** server exists, **When** user configures daily backup schedule, **Then** backup executes automatically at specified time and saves to /volume1/minecraft-backups/
2. **Given** backups exist, **When** user views backup list, **Then** all backups show creation date, size, and server version
3. **Given** backup exists, **When** user clicks "Restore", **Then** server stops, world restores to backup state, and server can restart successfully
4. **Given** disk space is low, **When** backup attempts to run, **Then** user receives notification and oldest backups are marked for cleanup

---

### User Story 4 - System Integration and Resource Management (Priority: P4)

A user wants MineOS to integrate smoothly with their Synology NAS, respecting resource limits, working with DSM's firewall and reverse proxy, and receiving notifications through DSM's notification system.

**Why this priority**: Enhances user experience but not critical for basic functionality. Users can manage resources manually if needed.

**Independent Test**: Can be tested by configuring memory limits per server, setting up reverse proxy access, and verifying notifications appear in DSM, delivering integrated NAS experience.

**Acceptance Scenarios**:

1. **Given** user configures memory limit for a server, **When** server starts, **Then** Java process respects the configured memory limit
2. **Given** user configures reverse proxy in DSM, **When** accessing via subdomain, **Then** web interface loads correctly with proper authentication
3. **Given** server crash occurs, **When** MineOS detects the crash, **Then** DSM notification is sent to user's configured channels
4. **Given** NAS restarts, **When** system boots up, **Then** MineOS service starts automatically and previously running servers resume
5. **Given** user views resource usage, **When** opening dashboard, **Then** CPU, memory, and disk usage statistics appear for each server

---

### User Story 5 - Upgrade and Uninstall Without Data Loss (Priority: P5)

A user wants to upgrade MineOS to a newer version without losing their servers, configurations, or backups. They also want the option to cleanly uninstall MineOS if needed.

**Why this priority**: Important for long-term maintenance but not needed for initial deployment. Can be developed after core features are stable.

**Independent Test**: Can be tested by upgrading from version N to N+1 with active servers, verifying all servers and data remain intact, delivering seamless update experience.

**Acceptance Scenarios**:

1. **Given** MineOS version 1.0 is installed with active servers, **When** user upgrades to version 1.1 through Package Center, **Then** upgrade completes successfully and all servers remain accessible
2. **Given** upgrade is in progress, **When** running servers exist, **Then** servers are gracefully stopped before upgrade and can be restarted after
3. **Given** user wants to uninstall, **When** clicking Uninstall in Package Center, **Then** warning explains data location and offers option to preserve or remove server data
4. **Given** uninstall preserves data, **When** reinstalling MineOS later, **Then** all previous servers and configurations are detected and accessible

---

### Edge Cases

- What happens when /volume1 partition is full and server tries to write world data?
- How does system handle Java crashes or out-of-memory errors in Minecraft servers?
- What occurs if user attempts to start server when port 25565 is already in use?
- How does authentication work if DSM user is deleted while logged into MineOS?
- What happens during NAS shutdown if Minecraft servers are running with players online?
- How does system handle corrupted server.properties or invalid configuration files?
- What occurs when multiple users try to send console commands to the same server simultaneously?
- How does backup handle servers with extremely large world files (>10GB)?

## Requirements *(mandatory)*

### Functional Requirements

- **FR-001**: System MUST install as a standard Synology SPK package through Package Center without requiring SSH access
- **FR-002**: System MUST create dedicated system user with appropriate permissions for running Minecraft servers
- **FR-003**: System MUST store application files in /var/packages/MineOS/ following DSM package structure conventions
- **FR-004**: System MUST store Minecraft server data in configurable location (default: /volume1/minecraft/)
- **FR-005**: System MUST store backups in configurable location (default: /volume1/minecraft-backups/)
- **FR-006**: System MUST preserve MineOS-node's core web interface with real-time updates
- **FR-007**: System MUST replace /etc/shadow authentication with DSM-compatible authentication mechanism
- **FR-008**: System MUST allow users to create, delete, start, stop, and restart Minecraft servers through web interface
- **FR-009**: System MUST display real-time console output from running Minecraft servers
- **FR-010**: System MUST allow sending commands to running Minecraft servers through web interface
- **FR-011**: System MUST support multiple concurrent Minecraft servers with different versions and configurations
- **FR-012**: System MUST provide server selection interface for Mojang official jars, FTB modpacks, and custom server types
- **FR-013**: System MUST allow scheduling automated backups using cron-style scheduling
- **FR-014**: System MUST allow restoring servers from previous backup points
- **FR-015**: System MUST display filesystem usage for server files, archives, and backups
- **FR-016**: System MUST provide configurable memory limits per Minecraft server
- **FR-017**: System MUST start automatically when NAS boots (via DSM service management)
- **FR-018**: System MUST gracefully stop all running servers during NAS shutdown
- **FR-019**: System MUST support upgrade from previous version without data loss
- **FR-020**: System MUST cleanly uninstall and optionally preserve user data
- **FR-021**: System MUST log all administrative actions (server start/stop, backups, configuration changes)
- **FR-022**: System MUST run on x86_64 architecture (DS920+ and similar models)
- **FR-023**: System MUST work with runtime environment available on DSM 7.x
- **FR-024**: System MUST work with Java runtime available on DSM or include necessary components
- **FR-025**: System MUST respect DSM firewall rules and port configurations
- **FR-026**: System MUST support HTTPS with configurable SSL certificates
- **FR-027**: System MUST provide web interface in both English and French languages
- **FR-028**: System MUST handle multiple simultaneous users accessing web interface
- **FR-029**: System MUST validate and sanitize all user inputs to prevent command injection
- **FR-030**: System MUST isolate Minecraft server processes from system-critical operations

### Key Entities

- **Minecraft Server Instance**: Represents a configured Minecraft server with properties including name, version type (vanilla/modded/custom), memory allocation, server configuration, current status (stopped/starting/running/crashed), console log buffer, and associated backup points. Each instance is stored separately in the configured server storage location.

- **Backup Point**: Represents a point-in-time snapshot of a server's world data and configuration, including creation timestamp, server name/version, compressed archive size, storage location, and restoration metadata. Backups are created manually or via scheduled jobs.

- **User Session**: Represents authenticated web interface session tied to NAS user account, including username, authentication timestamp, active permissions/group membership, current viewed server (if any), and session expiration. Sessions enable multi-user concurrent access.

- **Scheduled Task**: Represents automated job configuration for backups or server operations, including schedule expression, target server(s), task type (backup/restart/stop), enabled status, and last execution timestamp with result.

- **Server Profile**: Represents downloadable Minecraft server variant including profile name, version number, download source, installation requirements, and configuration templates. Sourced from official Minecraft repositories, modpack providers, and other supported sources.

## Assumptions

- Users have administrative access to their Synology NAS and can install packages through Package Center
- The NAS has sufficient disk space for Minecraft server files and backups (minimum 10GB recommended)
- The NAS has internet connectivity for downloading Minecraft server files and updates
- Users understand basic Minecraft server concepts (versions, mods, backups)
- The existing MineOS-node codebase is compatible with DSM's system architecture with minimal modifications
- DSM 7.x provides necessary system dependencies or they can be bundled within the package
- Authentication can be integrated with DSM's user management system without requiring root access
- Package installation location follows standard Synology conventions and permissions model

## Success Criteria *(mandatory)*

### Measurable Outcomes

- **SC-001**: Users can install MineOS package from Package Center and access web interface within 5 minutes without consulting external documentation
- **SC-002**: Users can create and start a vanilla Minecraft server within 10 minutes of first login to web interface
- **SC-003**: System handles at least 5 concurrent Minecraft servers on DS920+ without exceeding 80% memory usage
- **SC-004**: Web interface updates server status and console output in real-time with less than 2 second latency
- **SC-005**: Automated backups complete for a 5GB world within 15 minutes without impacting running server performance
- **SC-006**: Package upgrade completes successfully with zero data loss across 100% of test scenarios
- **SC-007**: System survives NAS restart with all previously running servers available for restart (though not auto-started)
- **SC-008**: 95% of users successfully authenticate using their existing DSM credentials without additional account setup
- **SC-009**: Uninstallation removes all package files while preserving user data when option is selected
- **SC-010**: Web interface remains responsive (page loads under 3 seconds) with up to 10 concurrent user sessions
