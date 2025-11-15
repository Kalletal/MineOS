# Implementation Plan: MineOS-DSM Adaptation

**Branch**: `001-mineos-dsm-adaptation` | **Date**: 2025-11-15 | **Spec**: [spec.md](./spec.md)
**Input**: Feature specification from `/specs/001-mineos-dsm-adaptation/spec.md`
**User Context**: DS920+ (geminilake architecture), DSM 7.2, Node.js 14, Java, curl, spksrc framework

**Note**: This template is filled in by the `/speckit.plan` command. See `.specify/templates/commands/plan.md` for the execution workflow.

## Summary

Adapt the existing MineOS-node application (a Node.js-based Minecraft server management web interface) to run as a Synology SPK package on DSM 7.2. The package will be built using the spksrc framework, targeting the geminilake architecture (DS920+). The adaptation must preserve core MineOS functionality while integrating with DSM's authentication, file structure, and service management systems.

## Technical Context

**Language/Version**: Node.js 14.x (specified by user), Bash (for SPK scripts)
**Primary Dependencies**:
  - MineOS-node upstream codebase (Express.js, Socket.io, Angular.js 1.5.x frontend)
  - Node.js 14.x runtime
  - Java runtime (for Minecraft servers)
  - curl (for downloading server files)
  - rdiff-backup (for backup functionality)
  - screen (for persistent server sessions)
  - rsync 3.1.x+ (for file operations)
**Build Framework**: spksrc (Synology package build framework)
**Storage**: File-based (server configs, world data, backups), no database required
**Testing**: Manual testing on DS920+ DSM 7.2, integration tests for package install/upgrade/uninstall
**Target Platform**: Synology DSM 7.2, geminilake architecture (x86_64), DS920+ and similar models
**Project Type**: Package adaptation - wrapping existing web application into SPK format
**Performance Goals**:
  - Support 5+ concurrent Minecraft servers without exceeding 80% memory on DS920+
  - Web UI latency < 2 seconds for real-time updates
  - Backup operations complete within 15 minutes for 5GB worlds
**Constraints**:
  - Must run as non-privileged user (DSM security model)
  - No system-wide modifications outside /var/packages/MineOS
  - Must work with DSM-provided or bundled dependencies
  - Limited CPU/RAM on NAS hardware (4-core Celeron J4125, 4-8GB RAM typical)
**Scale/Scope**:
  - Single NAS deployment per installation
  - 5-10 concurrent Minecraft servers expected
  - Web UI supporting up to 10 simultaneous admin users
  - Existing MineOS-node codebase (~15k LOC) to be adapted, not rewritten

## Constitution Check

*GATE: Must pass before Phase 0 research. Re-check after Phase 1 design.*

### I. DSM-First Compatibility
- ✅ **PASS**: Plan uses standard DSM paths (/var/packages/MineOS/, /volume1/minecraft/)
- ✅ **PASS**: Targeting correct architecture (geminilake/x86_64 for DS920+)
- ⚠️ **REVIEW NEEDED**: DSM API usage for authentication and notifications not yet detailed (Phase 0 research required)
- ✅ **PASS**: Security model respects non-privileged user execution

### II. Package SPK Standard
- ✅ **PASS**: Using spksrc framework as specified by user
- ⚠️ **RESEARCH NEEDED**: SPK structure details (INFO file, scripts) to be defined in Phase 0
- ⚠️ **RESEARCH NEEDED**: Upgrade/migration strategy needs detailed planning
- ✅ **PASS**: Package Center integration is core requirement

### III. Conservation de MineOS Core
- ✅ **PASS**: Plan explicitly preserves existing MineOS-node codebase
- ✅ **PASS**: All core features maintained (multi-server, web UI, backups)
- ✅ **PASS**: Minimal modification approach - adaptation not rewrite
- ⚠️ **RESEARCH NEEDED**: Authentication replacement strategy needs detailed design

### IV. Isolation et Sécurité
- ✅ **PASS**: Non-privileged user execution specified
- ✅ **PASS**: Input validation requirement documented (FR-029)
- ✅ **PASS**: Process isolation requirement documented (FR-030)
- ⚠️ **RESEARCH NEEDED**: Audit logging implementation needs design

### V. Optimisation Ressources NAS
- ✅ **PASS**: Performance goals aligned with DS920+ capabilities
- ✅ **PASS**: Memory constraints explicitly documented (80% limit, 4-8GB typical)
- ✅ **PASS**: Resource limits per server configurable (FR-016)
- ✅ **PASS**: Graceful shutdown behavior specified (FR-018)

### Constitution Compliance Status: **CONDITIONAL PASS**

**Conditions to proceed:**
- Phase 0 research MUST address: DSM authentication integration, spksrc package structure, upgrade strategy, audit logging approach
- No violations requiring complexity justification
- Re-check after Phase 1 design artifacts are complete

---

### Constitution Re-Check (Post-Phase 1)

**Date**: 2025-11-15
**Status**: **FULL PASS** ✅

All research conditions have been resolved:

#### I. DSM-First Compatibility
- ✅ **RESOLVED**: DSM authentication integration designed (auth-dsm.js using synouser commands)
- ✅ **RESOLVED**: DSM notification integration planned (winston-syslog transport to DSM Log Center)
- ✅ **PASS**: All path conventions follow DSM standards

#### II. Package SPK Standard
- ✅ **RESOLVED**: SPK structure fully documented (research.md section 2)
- ✅ **RESOLVED**: Upgrade strategy detailed with preupgrade/postupgrade hooks
- ✅ **PASS**: spksrc framework properly integrated

#### III. Conservation de MineOS Core
- ✅ **PASS**: MineOS-node preserved as submodule with minimal patches
- ✅ **PASS**: All core features maintained (documented in data-model.md)
- ✅ **RESOLVED**: Authentication replacement strategy detailed (DSM synouser integration)

#### IV. Isolation et Sécurité
- ✅ **PASS**: Non-privileged execution confirmed
- ✅ **PASS**: Input validation requirements documented in API spec
- ✅ **RESOLVED**: Audit logging implementation designed (winston + syslog)

#### V. Optimisation Ressources NAS
- ✅ **PASS**: Performance goals realistic for DS920+ hardware
- ✅ **PASS**: Memory constraints enforced (80% limit, configurable per server)
- ✅ **PASS**: Graceful shutdown and resource management designed

**Conclusion**: All constitution principles satisfied. Project ready to proceed to task generation (Phase 2).

## Project Structure

### Documentation (this feature)

```text
specs/[###-feature]/
├── plan.md              # This file (/speckit.plan command output)
├── research.md          # Phase 0 output (/speckit.plan command)
├── data-model.md        # Phase 1 output (/speckit.plan command)
├── quickstart.md        # Phase 1 output (/speckit.plan command)
├── contracts/           # Phase 1 output (/speckit.plan command)
└── tasks.md             # Phase 2 output (/speckit.tasks command - NOT created by /speckit.plan)
```

### Source Code (repository root)

```text
# SPK Package Structure (built via spksrc)
spk/
├── src/
│   ├── mineos-dsm.sc           # spksrc cross-compilation script
│   └── dsm-config.yml          # DSM-specific configuration
│
├── INFO                         # SPK package metadata
├── PACKAGE_ICON.PNG            # Package Center icon (256x256)
├── PACKAGE_ICON_120.PNG        # Package Center icon (120x120)
│
├── scripts/                     # SPK lifecycle scripts
│   ├── preinstall              # Pre-installation checks
│   ├── postinst                # Post-installation setup
│   ├── preuninst               # Pre-uninstall cleanup
│   ├── postuninst              # Post-uninstall cleanup
│   ├── preupgrade              # Pre-upgrade preparation
│   ├── postupgrade             # Post-upgrade migration
│   ├── start-stop-status       # Service control script
│   └── service-setup           # Service configuration helper
│
├── conf/                        # Configuration templates
│   ├── mineos.conf.template    # MineOS config adapted for DSM
│   ├── privilege               # Required privileges declaration
│   └── resource                # Web UI configuration
│
└── ui/                          # Optional DSM UI integration
    └── config                   # Package Center UI configuration

# MineOS-node adaptation layer
mineos-node/                     # Cloned/submoduled from upstream
├── [upstream files preserved]   # Minimal modifications
└── dsm-patches/                 # DSM-specific patches
    ├── auth-dsm.js              # DSM authentication replacement
    ├── paths-dsm.js             # Path configuration for DSM
    └── config-loader-dsm.js     # DSM-aware config loading

# Build and test infrastructure
build/
├── spksrc/                      # spksrc framework (git submodule or checkout)
├── toolchain/                   # Cross-compilation toolchain
└── output/                      # Built SPK packages

tests/
├── integration/
│   ├── test_install.sh          # Package installation test
│   ├── test_upgrade.sh          # Upgrade path test
│   └── test_uninstall.sh        # Uninstall cleanup test
└── manual/
    └── test_checklist.md        # Manual testing guide for DS920+

docs/
├── installation-guide.md        # User installation guide (FR/EN)
├── build-instructions.md        # Developer build guide
└── architecture.md              # DSM adaptation architecture
```

**Structure Decision**:

This is a **package adaptation project** combining:
1. **spksrc build framework** for creating the SPK package
2. **MineOS-node upstream** preserved as-is with minimal patches
3. **DSM integration layer** for authentication, paths, and service management

The structure keeps MineOS-node code separate from SPK packaging to:
- Facilitate upstream updates with minimal merge conflicts
- Clearly separate DSM-specific code (in spk/ and dsm-patches/)
- Enable testing both the package structure and MineOS functionality independently

Key design decisions:
- Use spksrc standard directory structure for SPK compliance
- Keep MineOS-node as submodule or clean clone to track upstream
- Apply DSM patches as overlay rather than modifying upstream directly
- Separate build artifacts from source code

## Complexity Tracking

> **Fill ONLY if Constitution Check has violations that must be justified**

**No violations detected** - Constitution Check passed with research conditions. No complexity justification required.
