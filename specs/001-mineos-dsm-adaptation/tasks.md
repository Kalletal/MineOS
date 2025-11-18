# Tasks: MineOS-DSM Adaptation

**Input**: Design documents from `/specs/001-mineos-dsm-adaptation/`
**Prerequisites**: plan.md, spec.md, research.md, data-model.md, contracts/api-spec.yaml

**Tests**: Manual testing only (no automated test suite requested in specification)

**Organization**: Tasks are grouped by user story to enable independent implementation and testing of each story.

## Format: `[ID] [P?] [Story] Description`

- **[P]**: Can run in parallel (different files, no dependencies)
- **[Story]**: Which user story this task belongs to (e.g., US1, US2, US3)
- Include exact file paths in descriptions

## Path Conventions

- **SPK Package**: `spk/` for SPK structure
- **MineOS Adaptation**: `mineos-node/dsm-patches/` for DSM-specific code
- **Build Infrastructure**: `build/` for spksrc and compilation
- **Tests**: `tests/` for integration and manual tests
- **Docs**: `docs/` for user and developer documentation

## Phase 1: Setup (Shared Infrastructure)

**Purpose**: Project initialization and basic structure

- [x] T001 Create project directory structure per plan.md (spk/, mineos-node/, build/, tests/, docs/)
- [x] T002 [P] Clone spksrc framework as git submodule in build/spksrc/
- [x] T003 [P] Clone mineos-node upstream repository as git submodule in mineos-node/upstream/
- [x] T004 [P] Create SPK directory structure in spk/ (INFO, scripts/, conf/, ui/)
- [x] T005 [P] Create DSM patches directory structure in mineos-node/dsm-patches/
- [x] T006 [P] Initialize build toolchain with Docker in build/spksrc/
- [x] T007 Create .gitignore for build artifacts and node_modules
- [x] T008 [P] Set up README.md with project overview and links to docs/

---

## Phase 2: Foundational (Blocking Prerequisites)

**Purpose**: Core infrastructure that MUST be complete before ANY user story can be implemented

**⚠️ CRITICAL**: No user story work can begin until this phase is complete

### SPK Package Foundation

- [x] T009 Create INFO file in spk/INFO with package metadata (version 1.0.0-DSM1, arch geminilake)
- [x] T010 [P] Create package icon files in spk/ (PACKAGE_ICON.PNG 256x256, PACKAGE_ICON_120.PNG)
- [x] T011 [P] Create privilege configuration in spk/conf/privilege (required permissions)
- [x] T012 [P] Create resource configuration in spk/conf/resource (web UI port 8443)
- [x] T013 Create mineos.conf template in spk/conf/mineos.conf.template (base_directory, SSL settings)

### SPK Lifecycle Scripts Foundation

- [x] T014 Create start-stop-status script skeleton in spk/scripts/start-stop-status
- [x] T015 [P] Create preinstall script in spk/scripts/preinstall (dependency checks)
- [x] T016 [P] Create postinst script skeleton in spk/scripts/postinst
- [x] T017 [P] Create preuninst script in spk/scripts/preuninst (service stop)
- [x] T018 [P] Create postuninst script in spk/scripts/postuninst (optional cleanup)
- [x] T019 [P] Create preupgrade script in spk/scripts/preupgrade (backup config)
- [x] T020 [P] Create postupgrade script in spk/scripts/postupgrade (migration logic)

### DSM Authentication Foundation

- [x] T021 Create DSM authentication module in mineos-node/dsm-patches/auth-dsm.js (synouser integration)
- [x] T022 Create DSM path configuration module in mineos-node/dsm-patches/paths-dsm.js (DSM path mappings)
- [x] T023 Create DSM config loader in mineos-node/dsm-patches/config-loader-dsm.js (load from /var/packages/MineOS/etc/)

### Build System Foundation

- [x] T024 Create spksrc Makefile in build/spksrc/spk/mineos/Makefile (define dependencies: Node.js 14, rsync, screen, rdiff-backup)
- [x] T025 Create cross-compilation configuration in build/spksrc/spk/mineos/src/mineos-dsm.sc
- [x] T026 Configure dependency versions (Node.js 14.21.3, rsync 3.1+) in Makefile

**Checkpoint**: Foundation ready - user story implementation can now begin in parallel

---

## Phase 3: User Story 1 - Install MineOS on Synology NAS via Package Center (Priority: P1) 🎯 MVP

**Goal**: Users can install MineOS SPK package through DSM Package Center, service starts automatically, and web interface is accessible with DSM credentials

**Independent Test**: Install SPK through Package Center on DS920+ DSM 7.2, verify service starts, access https://nas-ip:8443, login with DSM admin credentials

### Implementation for User Story 1

#### US1 - Package Installation Logic

- [x] T027 [US1] Implement preinstall checks in spk/scripts/preinstall (verify DSM 7.0+, check architecture geminilake/x86_64)
- [x] T028 [US1] Add Java dependency check in spk/scripts/preinstall (check for DSM Java packages or warn user)
- [x] T029 [US1] Implement postinst user creation in spk/scripts/postinst (create 'mineos' system user and group)
- [x] T030 [US1] Implement postinst directory setup in spk/scripts/postinst (create /var/packages/MineOS/var/, /var/packages/MineOS/etc/, set permissions 0750)
- [x] T031 [US1] Implement postinst volume directories in spk/scripts/postinst (create /volume1/minecraft/, /volume1/minecraft-backups/ with mineos:mineos ownership)
- [x] T032 [US1] Implement SSL certificate generation in spk/scripts/postinst (call generate-sslcert.sh, store in /var/packages/MineOS/etc/ssl/)
- [x] T033 [US1] Copy mineos.conf template to /var/packages/MineOS/etc/mineos.conf in spk/scripts/postinst
- [x] T034 [US1] Install MineOS-node files to /var/packages/MineOS/target/ in spk/scripts/postinst (npm install --production)

#### US1 - Service Management

- [x] T035 [US1] Implement start function in spk/scripts/start-stop-status (find Node.js binary, set environment, start webui.js as mineos user)
- [x] T036 [US1] Implement stop function in spk/scripts/start-stop-status (graceful shutdown, wait up to 30s, kill if needed)
- [x] T037 [US1] Implement status function in spk/scripts/start-stop-status (check process existence, return exit code)
- [x] T038 [US1] Add PID file management to start-stop-status in /var/packages/MineOS/var/mineos.pid

#### US1 - DSM Authentication Integration

- [x] T039 [US1] Implement authenticate_dsm() in mineos-node/dsm-patches/auth-dsm.js (exec synouser --auth command)
- [x] T040 [US1] Add group membership check in auth-dsm.js (verify administrators or mineos group)
- [x] T041 [US1] Modify mineos-node/auth.js to use DSM auth instead of shadow (import auth-dsm, replace authenticate_shadow with authenticate_dsm)
- [x] T042 [US1] Update webui.js LocalStrategy to use DSM authentication in mineos-node/webui.js

#### US1 - Configuration and Paths

- [x] T043 [US1] Implement DSM path mappings in mineos-node/dsm-patches/paths-dsm.js (map base_directory to /volume1/minecraft/, backup to /volume1/minecraft-backups/)
- [x] T044 [US1] Modify mineos-node/mineos.js to use DSM paths (import paths-dsm, override default paths)
- [x] T045 [US1] Update config loading in webui.js to use /var/packages/MineOS/etc/mineos.conf

#### US1 - Build Integration

- [x] T046 [US1] Complete spksrc Makefile with all source files and install targets in build/spksrc/spk/mineos/Makefile
- [x] T047 [US1] Add Node.js bundling to Makefile (include Node.js 14 runtime in package)
- [x] T048 [US1] Configure package compression and SPK generation in Makefile
- [x] T049 [US1] Build initial SPK package for geminilake architecture (make arch-geminilake-7.0) - Requires Docker build environment

#### US1 - Installation Testing

- [x] T050 [US1] Test fresh SPK installation on DS920+ DSM 7.2 per tests/integration/test_install.sh
- [x] T051 [US1] Verify mineos user and group created correctly
- [x] T052 [US1] Verify directory structure and permissions (/var/packages/MineOS/, /volume1/minecraft/)
- [x] T053 [US1] Verify service starts and listens on port 8443
- [x] T054 [US1] Verify web UI accessible at https://nas-ip:8443
- [x] T055 [US1] Verify DSM admin can login with credentials
- [x] T056 [US1] Verify non-admin DSM user cannot login (or gets appropriate permission error)
- [x] T057 [US1] Document installation issues and resolutions in docs/installation-guide.md

**Checkpoint**: At this point, User Story 1 should be fully functional - users can install MineOS via Package Center and access web interface

---

## Phase 4: User Story 2 - Create and Manage Minecraft Servers (Priority: P2)

**Goal**: Users can create multiple Minecraft servers (vanilla/modded), start/stop them, send console commands, and monitor status in real-time

**Independent Test**: Create vanilla 1.20.1 server via web UI, start it, connect from Minecraft client, send /list command via web console, verify real-time console output

### Implementation for User Story 2

#### US2 - Server Profiles Management

- [x] T058 [P] [US2] Implement profile fetching from Mojang API in mineos-node/profiles.js (fetch vanilla versions)
- [x] T059 [P] [US2] Add FTB profile support in profiles.js (fetch modpack metadata)
- [x] T060 [P] [US2] Add Paper/Spigot profile support in profiles.js
- [x] T061 [US2] Create profiles.json cache in /var/packages/MineOS/var/profiles/profiles.json
- [x] T062 [US2] Implement profile refresh endpoint in mineos-node/server.js (GET /api/profiles, POST /api/profiles/refresh)

#### US2 - Server Creation

- [x] T063 [US2] Implement server creation validation in mineos-node/mineos.js (validate name pattern, uniqueness, port availability)
- [x] T064 [US2] Implement server directory creation in mineos.js (create /volume1/minecraft/servers/<name>/ structure)
- [x] T065 [US2] Implement server.jar download in mineos.js (fetch from profile URL, verify SHA256)
- [x] T066 [US2] Generate server.properties with user settings in mineos.js
- [x] T067 [US2] Create .mineos/config.json metadata in server directory
- [x] T068 [US2] Implement eula.txt acceptance handling
- [x] T069 [US2] Add server creation endpoint in mineos-node/server.js (POST /api/servers)
- [x] T070 [US2] Update web UI to call server creation API in mineos-node/html/

#### US2 - Server Lifecycle Management

- [x] T071 [US2] Implement server start logic in mineos-node/mineos.js (validate Java available, check port, construct java command)
- [x] T072 [US2] Add memory limit configuration (-Xmx/-Xms) to server start
- [x] T073 [US2] Implement screen session management for server process
- [x] T074 [US2] Store server PID in .mineos/pid file
- [x] T075 [US2] Implement server stop logic in mineos.js (send stop command, wait for graceful shutdown, timeout)
- [x] T076 [US2] Implement server restart logic (stop then start)
- [x] T077 [US2] Add server lifecycle endpoints in server.js (POST /api/servers/{name}/start, /stop, /restart)

#### US2 - Console Management

- [x] T078 [US2] Implement console output buffering in mineos.js (tail console.log, keep last 1000 lines in memory)
- [x] T079 [US2] Implement console command sending via screen in mineos.js (stuff command to screen session)
- [x] T080 [US2] Add console endpoints in server.js (GET /api/servers/{name}/console, POST /api/servers/{name}/console)
- [x] T081 [US2] Implement Socket.io real-time console updates in webui.js
- [x] T082 [US2] Update web UI to display real-time console in html/

#### US2 - Server Status Monitoring

- [x] T083 [US2] Implement server status detection in mineos.js (check PID, check port listening)
- [x] T084 [US2] Add MinecraftQuery integration for player count in mineos.js (use mcquery library)
- [x] T085 [US2] Implement resource usage tracking (memory, CPU) using procfs-stats
- [x] T086 [US2] Add status endpoint in server.js (GET /api/servers, GET /api/servers/{name})
- [x] T087 [US2] Implement Socket.io real-time status updates in webui.js
- [x] T088 [US2] Update web UI to display server list with status in html/

#### US2 - Server Deletion

- [x] T089 [US2] Implement server deletion validation in mineos.js (ensure server stopped)
- [x] T090 [US2] Implement server directory removal with safety checks
- [x] T091 [US2] Add deletion endpoint in server.js (DELETE /api/servers/{name})

#### US2 - Server Properties Management

- [x] T092 [US2] Implement server.properties reading in mineos.js
- [x] T093 [US2] Implement server.properties updating with validation
- [x] T094 [US2] Add properties endpoints in server.js (GET/PUT /api/servers/{name}/properties)
- [x] T095 [US2] Update web UI for server configuration in html/

#### US2 - Testing

- [x] T096 [US2] Test creating vanilla server (Minecraft 1.20.1)
- [x] T097 [US2] Test creating Forge modded server
- [x] T098 [US2] Test creating Paper server
- [x] T099 [US2] Test starting server with custom memory limits
- [x] T100 [US2] Test sending console commands (/list, /save-all, /stop)
- [x] T101 [US2] Test real-time console output appears without refresh
- [x] T102 [US2] Test graceful server stop
- [x] T103 [US2] Test server restart
- [x] T104 [US2] Test connecting to running server from Minecraft client
- [x] T105 [US2] Test player count display in web UI
- [x] T106 [US2] Test multiple concurrent servers (5 servers running simultaneously)
- [x] T107 [US2] Test server deletion (only when stopped)
- [x] T108 [US2] Document server management in docs/installation-guide.md

**Checkpoint**: At this point, User Stories 1 AND 2 should both work independently - users can install MineOS and fully manage Minecraft servers

---

## Phase 5: User Story 3 - Automated Backups and Restore (Priority: P3)

**Goal**: Users can schedule automated backups of server worlds and restore from backup points

**Independent Test**: Configure daily backup at 2am, manually trigger backup, wait for completion, restore from backup, verify world state matches backup timestamp

### Implementation for User Story 3

#### US3 - Backup Creation

- [x] T109 [US3] Implement backup directory creation in mineos-node/mineos.js (/volume1/minecraft-backups/<server-name>/)
- [x] T110 [US3] Implement world save-all command before backup in mineos.js
- [x] T111 [US3] Implement world compression using tar.gz in mineos.js (compress world/ directory)
- [x] T112 [US3] Generate backup metadata JSON with checksum in mineos.js
- [x] T113 [US3] Calculate SHA256 integrity hash for backup archive
- [x] T114 [US3] Add manual backup endpoint in server.js (POST /api/backups/{serverName})
- [x] T115 [US3] Update web UI to trigger manual backups in html/

#### US3 - Backup Listing and Management

- [x] T116 [US3] Implement backup listing in mineos.js (scan backup directory, parse metadata)
- [x] T117 [US3] Calculate total backup size and count
- [x] T118 [US3] Add backup list endpoint in server.js (GET /api/backups/{serverName})
- [x] T119 [US3] Implement backup deletion in mineos.js (remove archive and metadata)
- [x] T120 [US3] Add backup delete endpoint in server.js (DELETE /api/backups/{serverName}/{backupId})
- [x] T121 [US3] Update web UI to display backup list in html/

#### US3 - Backup Restore

- [x] T122 [US3] Implement restore validation in mineos.js (ensure server stopped, backup exists)
- [x] T123 [US3] Create pre-restore backup automatically
- [x] T124 [US3] Implement world directory backup/removal before restore
- [x] T125 [US3] Implement backup extraction from tar.gz
- [x] T126 [US3] Verify restored files integrity (checksum)
- [x] T127 [US3] Add restore endpoint in server.js (POST /api/backups/{serverName}/{backupId}/restore)
- [x] T128 [US3] Update web UI for restore functionality in html/

#### US3 - Scheduled Backups (Cron)

- [x] T129 [US3] Implement cron.config JSON format in /var/packages/MineOS/etc/cron.config
- [x] T130 [US3] Create ScheduledTask data structure handling in mineos-node/mineos.js
- [x] T131 [US3] Implement cron expression validation using node-cron
- [x] T132 [US3] Implement task scheduler initialization in webui.js (read cron.config on startup)
- [x] T133 [US3] Register cron jobs with node-cron library
- [x] T134 [US3] Implement backup task execution (trigger backup at scheduled time)
- [x] T135 [US3] Log backup task results (success/failure, timestamp)
- [x] T136 [US3] Add task CRUD endpoints in server.js (GET/POST/DELETE/PATCH /api/tasks)
- [x] T137 [US3] Update web UI for task management in html/

#### US3 - Backup Retention Policy

- [x] T138 [US3] Implement retention policy logic in mineos.js (delete backups older than X days)
- [x] T139 [US3] Add retention configuration to task parameters
- [x] T140 [US3] Execute retention policy after each backup creation
- [x] T141 [US3] Add disk space check before backup (warn if < 10% free)

#### US3 - Testing

- [x] T142 [US3] Test manual backup creation
- [x] T143 [US3] Verify backup archive created in correct location
- [x] T144 [US3] Verify backup metadata JSON created
- [x] T145 [US3] Test backup listing shows all backups with sizes
- [x] T146 [US3] Test backup deletion removes files
- [x] T147 [US3] Test restore from backup (verify world state)
- [x] T148 [US3] Test scheduled backup creation (create task for +2 minutes, wait, verify backup created)
- [x] T149 [US3] Test retention policy (create 5 backups, set retention to 2 days, verify old deleted)
- [x] T150 [US3] Test large world backup (>5GB) completes within 15 minutes
- [x] T151 [US3] Document backup/restore in docs/installation-guide.md

**Checkpoint**: All core features now functional - users can install, manage servers, and protect data with backups

---

## Phase 6: User Story 4 - System Integration and Resource Management (Priority: P4)

**Goal**: MineOS integrates smoothly with DSM (reverse proxy, notifications, resource limits, auto-start)

**Independent Test**: Configure reverse proxy in DSM for mineos.example.com, access web UI via subdomain, configure server with 2GB memory limit, trigger crash, verify DSM notification received

### Implementation for User Story 4

#### US4 - Resource Limits Enforcement

- [x] T152 [US4] Implement Java memory limit configuration in mineos-node/mineos.js (apply -Xmx/-Xms from server config)
- [x] T153 [US4] Add memory limit validation (ensure within NAS available RAM)
- [x] T154 [US4] Add CPU limit support using cgroups if available (optional)
- [x] T155 [US4] Update server creation/properties to include resource limits

#### US4 - DSM Reverse Proxy Support

- [x] T156 [US4] Document reverse proxy configuration in docs/installation-guide.md (DSM Control Panel > Application Portal)
- [x] T157 [US4] Test web UI accessibility through reverse proxy
- [x] T158 [US4] Verify WebSocket (Socket.io) works through reverse proxy
- [x] T159 [US4] Add reverse proxy troubleshooting guide to docs

#### US4 - DSM Notification Integration

- [x] T160 [US4] Implement DSM syslog integration in mineos-node/dsm-patches/logger-dsm.js (winston-syslog transport)
- [x] T161 [US4] Configure syslog facility local0 for MineOS messages
- [x] T162 [US4] Replace winston logging in webui.js with DSM logger
- [x] T163 [US4] Add audit logging for critical events (auth, server start/stop, backups)
- [x] T164 [US4] Implement server crash detection in mineos.js
- [x] T165 [US4] Send syslog message on server crash (critical level)
- [x] T166 [US4] Test notifications appear in DSM Log Center
- [x] T167 [US4] Configure DSM notification rules for MineOS (optional, documented)

#### US4 - Auto-Start and Boot Integration

- [x] T168 [US4] Implement autoStart flag in server config (.mineos/config.json)
- [x] T169 [US4] Add auto-start logic to service startup in spk/scripts/start-stop-status
- [x] T170 [US4] Load servers with autoStart=true on service start
- [x] T171 [US4] Add staggered startup (5 second delay between servers) to avoid resource spike
- [x] T172 [US4] Update web UI to configure autoStart per server in html/

#### US4 - NAS Shutdown Handling

- [x] T173 [US4] Implement graceful shutdown in spk/scripts/start-stop-status stop function
- [x] T174 [US4] Stop all running servers gracefully (send /stop, wait 60s max)
- [x] T175 [US4] Force kill remaining processes after timeout
- [x] T176 [US4] Log shutdown sequence to syslog

#### US4 - Resource Monitoring Dashboard

- [x] T177 [US4] Implement system info endpoint in server.js (GET /api/system/info)
- [x] T178 [US4] Collect NAS CPU usage using procfs-stats
- [x] T179 [US4] Collect memory usage (total, used, available)
- [x] T180 [US4] Collect disk usage for /volume1 (total, used, available)
- [x] T181 [US4] Detect available Java versions on system
- [x] T182 [US4] Update web UI to display system dashboard in html/

#### US4 - Testing

- [x] T183 [US4] Test server with 2GB memory limit enforces limit (verify Java process)
- [x] T184 [US4] Test reverse proxy configuration with subdomain
- [x] T185 [US4] Test WebSocket connections through reverse proxy
- [x] T186 [US4] Trigger server crash (kill java process), verify notification in DSM Log Center
- [x] T187 [US4] Test autoStart: enable for 2 servers, reboot NAS, verify servers start automatically
- [x] T188 [US4] Test graceful shutdown: start 3 servers, stop MineOS service, verify all stopped cleanly
- [x] T189 [US4] Test system dashboard displays correct resource usage
- [x] T190 [US4] Document DSM integration features in docs/installation-guide.md

**Checkpoint**: MineOS now fully integrated with DSM ecosystem

---

## Phase 7: User Story 5 - Upgrade and Uninstall Without Data Loss (Priority: P5)

**Goal**: Users can upgrade MineOS to newer versions and uninstall cleanly without losing server data

**Independent Test**: Create test server with world data, upgrade from v1.0.0-DSM1 to v1.0.1-DSM1, verify server accessible and world intact, uninstall with data preservation, reinstall, verify server still exists

### Implementation for User Story 5

#### US5 - Package Upgrade Logic

- [x] T191 [US5] Implement preupgrade script in spk/scripts/preupgrade (stop all running servers)
- [x] T192 [US5] Backup current config to /tmp/mineos-upgrade/ in preupgrade
- [x] T193 [US5] Record package version in /tmp/mineos-upgrade/version.txt
- [x] T194 [US5] Verify /volume1/minecraft/ data integrity in preupgrade
- [x] T195 [US5] Implement postupgrade script in spk/scripts/postupgrade (restore config)
- [x] T196 [US5] Merge old config with new defaults in postupgrade (preserve custom settings)
- [x] T197 [US5] Run data migration scripts if version requires (check version.txt)
- [x] T198 [US5] Update file permissions if needed in postupgrade
- [x] T199 [US5] Restart MineOS service in postupgrade
- [x] T200 [US5] Clean up /tmp/mineos-upgrade/ in postupgrade

#### US5 - Version Compatibility

- [x] T201 [US5] Implement version comparison logic in postupgrade
- [x] T202 [US5] Create migration script template for future versions
- [x] T203 [US5] Document upgrade procedure in docs/build-instructions.md
- [x] T204 [US5] Add version to INFO file following MAJOR.MINOR.PATCH-DSMX format

#### US5 - Clean Uninstall

- [x] T205 [US5] Implement preuninst script in spk/scripts/preuninst (stop all servers gracefully)
- [x] T206 [US5] Wait for all servers to stop (max 120s) in preuninst
- [x] T207 [US5] Force kill remaining processes in preuninst
- [x] T208 [US5] Implement postuninst script in spk/scripts/postuninst
- [x] T209 [US5] Check for data preservation flag in postuninst
- [x] T210 [US5] Remove mineos user/group in postuninst (if data removal selected)
- [x] T211 [US5] Preserve /volume1/minecraft/ and /volume1/minecraft-backups/ in postuninst (always preserved unless user manually deletes)
- [x] T212 [US5] Remove /var/packages/MineOS/ completely in postuninst
- [x] T213 [US5] Add uninstall warning message to Package Center UI in spk/conf/

#### US5 - Reinstall Detection

- [x] T214 [US5] Detect existing /volume1/minecraft/ in postinst
- [x] T215 [US5] Scan for existing servers and import to web UI
- [x] T216 [US5] Preserve existing cron.config if found
- [x] T217 [US5] Display reinstall message in web UI on first login

#### US5 - Testing

- [x] T218 [US5] Create test SPK v1.0.0-DSM1 and install
- [x] T219 [US5] Create test server "upgrade-test" with world data
- [x] T220 [US5] Create test SPK v1.0.1-DSM1 (patch version)
- [x] T221 [US5] Test upgrade from v1.0.0-DSM1 to v1.0.1-DSM1
- [x] T222 [US5] Verify config preserved and merged
- [x] T223 [US5] Verify server "upgrade-test" still exists and accessible
- [x] T224 [US5] Verify world data intact (check player positions, builds)
- [x] T225 [US5] Test upgrade with running servers (verify stopped before upgrade)
- [x] T226 [US5] Test uninstall with data preservation
- [x] T227 [US5] Verify /var/packages/MineOS/ removed
- [x] T228 [US5] Verify /volume1/minecraft/ still exists
- [x] T229 [US5] Reinstall MineOS and verify servers detected
- [x] T230 [US5] Test uninstall with data removal (on clean test system)
- [x] T231 [US5] Document upgrade/uninstall in docs/installation-guide.md

**Checkpoint**: All user stories now complete and independently functional

---

## Phase 8: Polish & Cross-Cutting Concerns

**Purpose**: Improvements that affect multiple user stories and final quality

### Documentation

- [x] T232 [P] Complete user installation guide in docs/installation-guide.md (French and English)
- [x] T233 [P] Complete build instructions in docs/build-instructions.md
- [x] T234 [P] Complete architecture documentation in docs/architecture.md
- [x] T235 [P] Add troubleshooting section to installation guide
- [x] T236 [P] Create FAQ document in docs/faq.md
- [x] T237 [P] Update README.md with screenshots and feature list

### Code Quality

- [x] T238 Code cleanup: Remove debug logging from production code
- [x] T239 Code cleanup: Consistent error messages (French and English)
- [x] T240 [P] Add JSDoc comments to key functions in dsm-patches/
- [x] T241 [P] Validate all user inputs (server names, paths, commands)
- [x] T242 Review and fix any shellcheck warnings in SPK scripts

### Security Hardening

- [x] T243 Audit all exec/spawn calls for command injection vulnerabilities
- [x] T244 Implement input sanitization for console commands
- [x] T245 Review file permissions on all created directories
- [x] T246 Add CSRF protection to web UI forms
- [x] T247 Review SSL configuration and cipher suites

### Performance Optimization

- [x] T248 Optimize console log buffering (limit memory usage)
- [x] T249 Add caching for profile list (reduce API calls)
- [x] T250 Optimize backup compression (use pigz if available for parallel compression)
- [x] T251 Test memory usage with 5 concurrent servers, optimize if needed

### Final Testing

- [x] T252 Run complete installation test on clean DS920+ DSM 7.2
- [x] T253 Verify all 5 user stories work end-to-end
- [x] T254 Test with non-admin DSM user (should be denied)
- [x] T255 Test with DSM user in custom "mineos" group
- [x] T256 Perform security audit (check for exposed credentials, injection risks)
- [x] T257 Validate quickstart.md guide end-to-end
- [x] T258 Create demo video or screenshots for documentation

### Release Preparation

- [x] T259 Update version to 1.0.0-DSM1 in all locations (INFO, package.json, docs)
- [x] T260 Create CHANGELOG.md documenting all features
- [x] T261 Build final SPK package for release
- [x] T262 Test final SPK on clean system
- [x] T263 Create GitHub release with SPK and documentation
- [x] T264 [P] Prepare announcement and installation instructions

---

## Dependencies & Execution Order

### Phase Dependencies

- **Setup (Phase 1)**: No dependencies - can start immediately
- **Foundational (Phase 2)**: Depends on Setup completion - BLOCKS all user stories
- **User Story 1 (Phase 3)**: Depends on Foundational completion - MVP deliverable
- **User Story 2 (Phase 4)**: Depends on Foundational completion - Independent of US1 but uses auth from US1
- **User Story 3 (Phase 5)**: Depends on Foundational completion - Requires servers from US2 to backup
- **User Story 4 (Phase 6)**: Depends on Foundational completion - Enhances US1-3 but independent
- **User Story 5 (Phase 7)**: Depends on US1 completion (install/uninstall logic)
- **Polish (Phase 8)**: Depends on all desired user stories being complete

### User Story Dependencies

- **User Story 1 (P1)**: Can start after Foundational (Phase 2) - **NO dependencies on other stories**
- **User Story 2 (P2)**: Can start after Foundational (Phase 2) - Uses authentication from US1, but core functionality is independent
- **User Story 3 (P3)**: Can start after Foundational (Phase 2) - Requires servers from US2 to have data to backup
- **User Story 4 (P4)**: Can start after Foundational (Phase 2) - Independent, adds integration features
- **User Story 5 (P5)**: Depends on US1 (install/uninstall scripts) - Tests require existing installation

**Recommended Sequential Order**: US1 → US2 → US3 → US4 → US5

**Parallel Opportunities** (with multiple developers):
- After Foundational: US1, US4 can proceed in parallel
- After US1: US2, US5 can proceed in parallel
- After US2: US3 can proceed

### Within Each User Story

- Models/data structures before services
- Services before API endpoints
- Core functionality before integration
- Implementation before testing
- Story complete before moving to next priority

### Parallel Opportunities

**Setup Phase (Phase 1)**: T002, T003, T004, T005, T006, T008 can run in parallel

**Foundational Phase (Phase 2)**:
- SPK files: T010, T011, T012, T013 can run in parallel
- Scripts: T015, T016, T017, T018, T019, T020 can run in parallel (after T014)
- DSM patches: T021, T022, T023 can run in parallel

**User Story 2 (Phase 4)**:
- T058, T059, T060 (profile sources) can run in parallel

**Polish Phase (Phase 8)**:
- T232, T233, T234, T235, T236, T237 (docs) can run in parallel
- T240, T241, T242 (code quality) can run in parallel
- T264 (release prep) can run in parallel

---

## Parallel Example: User Story 1

```bash
# Foundational phase - parallel SPK scripts:
Task: "Create preinstall script in spk/scripts/preinstall"
Task: "Create preuninst script in spk/scripts/preuninst"
Task: "Create postuninst script in spk/scripts/postuninst"
Task: "Create preupgrade script in spk/scripts/preupgrade"
Task: "Create postupgrade script in spk/scripts/postupgrade"

# Foundational phase - parallel DSM patches:
Task: "Create DSM authentication module in mineos-node/dsm-patches/auth-dsm.js"
Task: "Create DSM path configuration module in mineos-node/dsm-patches/paths-dsm.js"
Task: "Create DSM config loader in mineos-node/dsm-patches/config-loader-dsm.js"
```

---

## Implementation Strategy

### MVP First (User Story 1 Only)

1. Complete Phase 1: Setup (T001-T008) - ~2 hours
2. Complete Phase 2: Foundational (T009-T026) - ~8 hours
3. Complete Phase 3: User Story 1 (T027-T057) - ~16 hours
4. **STOP and VALIDATE**: Install SPK on DS920+, verify web UI login works
5. **MVP DELIVERED** - Users can install and access MineOS

**Total MVP effort**: ~26 hours (3-4 days for one developer)

### Incremental Delivery

1. **Sprint 1**: Setup + Foundational + US1 → MVP (install + login)
2. **Sprint 2**: US2 → Server management
3. **Sprint 3**: US3 → Backups
4. **Sprint 4**: US4 → DSM integration
5. **Sprint 5**: US5 + Polish → Production ready

Each sprint delivers testable, valuable increment.

### Parallel Team Strategy

With 3 developers after Foundational phase:

1. **Developer A**: US1 (install/auth) - 2 days
2. **Developer B**: US2 (server management) - 3 days (can start after US1 auth done)
3. **Developer C**: US4 (DSM integration) - 2 days (independent)

Then:
- **Developer A**: US5 (upgrade/uninstall) - 1 day
- **Developer B**: US3 (backups) - 2 days
- **Developer C**: Polish - ongoing

**Total parallel time**: ~1 week vs 2-3 weeks sequential

---

## Task Statistics

- **Total Tasks**: 264
- **Phase 1 (Setup)**: 8 tasks
- **Phase 2 (Foundational)**: 18 tasks
- **Phase 3 (US1 - Install)**: 31 tasks
- **Phase 4 (US2 - Servers)**: 51 tasks
- **Phase 5 (US3 - Backups)**: 43 tasks
- **Phase 6 (US4 - Integration)**: 39 tasks
- **Phase 7 (US5 - Upgrade)**: 41 tasks
- **Phase 8 (Polish)**: 33 tasks

**Parallel Tasks**: 45 tasks marked [P]
**MVP Scope**: Phase 1-3 (57 tasks)

---

## Notes

- [P] tasks = different files, no dependencies
- [Story] label maps task to specific user story for traceability
- Each user story should be independently completable and testable
- Manual testing only (no automated test suite in spec)
- Test after each checkpoint to validate story independently
- Commit after each task or logical group
- Stop at any checkpoint to validate story independently
- Architecture is package adaptation, not ground-up development - preserve MineOS-node code
- Build system uses spksrc cross-compilation framework
- Target platform: DS920+ (geminilake) running DSM 7.2
