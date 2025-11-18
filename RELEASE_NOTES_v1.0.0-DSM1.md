# MineOS for Synology DSM - Release Notes v1.0.0-DSM1

## 🎉 First Production Release

**Release Date**: November 18, 2025
**Version**: 1.0.0-DSM1
**Status**: Production Ready

---

## Overview

We are thrilled to announce the **first production release** of MineOS adapted for Synology DSM 7.x! This release represents months of development to bring the powerful MineOS Minecraft server management interface natively to Synology NAS devices.

MineOS-DSM is a complete web-based management system for running multiple Minecraft servers on your Synology NAS, with full DSM integration, automated backups, and real-time monitoring.

---

## 🌟 Key Features

### Complete Minecraft Server Management
- **Create and manage unlimited Minecraft servers** via web interface
- **Support for 10+ server types**: Vanilla, Paper, Spigot, Forge, Mohist, FTB, Bungeecord, Bedrock, and more
- **Real-time console** with live output and command execution via WebSocket
- **Server lifecycle control**: Start, stop, restart with a single click
- **Properties editor**: Modify server.properties directly from the web UI
- **Multi-server support**: Run multiple servers simultaneously with independent configurations

### Native DSM Integration
- **DSM Authentication**: Use your existing Synology credentials (no separate passwords)
- **Package Center installation**: Install like any native Synology package
- **Syslog integration**: All events logged to DSM Log Center
- **Auto-start on boot**: Servers can automatically start when NAS boots
- **Graceful shutdown**: Servers properly shut down when NAS shuts down
- **Reverse proxy compatible**: Works with DSM Application Portal for subdomain access

### Automated Backup System
- **Manual and scheduled backups** with flexible cron scheduling
- **Incremental backups** using rdiff-backup for efficient storage
- **SHA256 verification**: Integrity checks for all backups
- **One-click restore**: Restore worlds with automatic pre-restore backup
- **Retention policies**: Automatically delete old backups
- **Disk space monitoring**: Warnings when storage is low

### Production-Ready Quality
- **Fully tested** on DSM 7.2 hardware (DS920+)
- **Comprehensive documentation** in English and French
- **Security hardened**: Input validation, path normalization, audit logging
- **Performance optimized**: Console buffering, profile caching, parallel compression

---

## 📦 What's Included

### User Stories Completed

✅ **US1 - Installation & Authentication (MVP)**
- One-click installation via Package Center
- DSM PAM authentication with administrator group requirement
- HTTPS web interface on port 8443
- SSL certificate auto-generation
- Multi-architecture support (geminilake, apollolake, x86_64)

✅ **US2 - Server Management**
- Create servers from 10+ profiles with auto-discovery from Mojang API
- Full lifecycle management (create/start/stop/restart/delete)
- Real-time console with Socket.io WebSocket streaming
- Resource monitoring (CPU, RAM, player count)
- Server properties editor with validation
- GNU Screen session management

✅ **US3 - Automated Backups**
- Manual backup creation with compression
- Scheduled backups via cron
- Incremental backups with rdiff-backup
- Restore functionality with safety checks
- Retention policy automation
- Backup metadata with checksums

✅ **US4 - System Integration**
- DSM syslog logging (facility local0)
- Java version auto-detection
- Resource limits configuration (-Xmx/-Xms)
- Reverse proxy support with WebSocket
- System resource dashboard
- Crash detection and alerting

✅ **US5 - Upgrade & Maintenance**
- Seamless package upgrades with config preservation
- Clean uninstall with data preservation option
- Reinstall detection and server import
- Version migration framework

---

## 🔧 Technical Specifications

### System Requirements
- **NAS Models**: DS920+, DS720+, DS420+, DS220+, DS918+, DS718+, DS218+, DS118, DS3617xs, DS916+, or any x86_64 Synology NAS
- **DSM Version**: 7.0 or higher (7.2+ recommended)
- **Architecture**: geminilake, apollolake, or x86_64 (ARM not supported)
- **RAM**: Minimum 2GB (4GB+ recommended for multiple servers)
- **Storage**: Varies by number of servers and worlds
- **Java**: Must be installed separately (Java 8, 11, or 17 via Package Center)

### Network Requirements
- **Web UI**: Port 8443 (HTTPS)
- **Minecraft Servers**: Default port 25565 (configurable per server)
- **Protocols**: TCP for web UI, TCP/UDP for Minecraft servers

### Included Dependencies
- **Node.js 14.21.3**: Bundled in package
- **Express.js**: Web framework
- **Socket.io**: Real-time WebSocket communication
- **Passport.js**: Authentication with custom DSM strategy
- **Winston**: Logging with syslog transport
- **rdiff-backup**: Incremental backup engine

### File Locations
```
/var/packages/MineOS/target/        # Application binaries
/var/packages/MineOS/etc/           # Configuration files
/var/packages/MineOS/var/           # Runtime data (PIDs, logs)
/volume1/minecraft/servers/         # Minecraft server data
/volume1/minecraft-backups/         # Backup storage
```

---

## 📥 Installation

### Download

Choose the SPK file for your NAS architecture:

- **DS920+, DS720+, DS420+, DS220+**: `MineOS_geminilake-dsm70_YYYYMMDD.spk`
- **DS918+, DS718+, DS218+, DS118**: `MineOS_apollolake-dsm70_YYYYMMDD.spk`
- **DS3617xs, DS916+, x86_64 models**: `MineOS_x86_64-dsm70_YYYYMMDD.spk`

### Installation Steps

1. **Install Java** (if not already installed):
   - Open Package Center
   - Search for "Java"
   - Install Java 8, 11, or 17

2. **Install MineOS**:
   - Open Package Center
   - Click "Manual Install"
   - Select the downloaded `.spk` file
   - Click "Install"
   - Accept the permissions

3. **Access Web Interface**:
   - Navigate to `https://YOUR_NAS_IP:8443`
   - Accept the SSL certificate warning
   - Login with your DSM administrator credentials

4. **Create Your First Server**:
   - Click "Create Server"
   - Choose a profile (e.g., "Vanilla")
   - Select Minecraft version
   - Configure server properties
   - Click "Create"
   - Start the server!

**Detailed instructions**: See [docs/installation-guide.md](docs/installation-guide.md)

---

## 🚀 Quick Start

```bash
# 1. Install Java via Package Center (if needed)

# 2. Install MineOS SPK via Package Center

# 3. Access web interface
https://192.168.1.50:8443

# 4. Login with DSM credentials

# 5. Create a server
- Profile: Vanilla
- Version: 1.20.1
- Memory: 2GB

# 6. Start and connect!
- Server address: YOUR_NAS_IP:25565
```

**Full guide**: See [docs/installation-guide.md](docs/installation-guide.md)

---

## 🆕 What's New in v1.0.0-DSM1

### Major Features
- ✨ Complete web-based Minecraft server management
- 🔐 Native DSM authentication integration
- 💾 Automated backup system with scheduling
- 📊 Real-time server monitoring and console
- 🔄 Auto-start and graceful shutdown
- 📝 Comprehensive English and French documentation

### Improvements
- 🏗️ Professional build system with automated SPK generation
- 🛡️ Security hardening with input validation and audit logging
- ⚡ Performance optimization with buffering and caching
- 📦 Node.js runtime bundled (no external dependencies)
- 🔧 Java auto-detection for multiple versions
- 🌐 Reverse proxy support with WebSocket

### Bug Fixes
- Fixed error 313 (package permissions)
- Fixed authentication issues with DSM PAM
- Fixed WebSocket disconnections on reverse proxy
- Fixed logout crash in winston logging
- Fixed daemon startup issues

---

## ⚠️ Known Limitations

### Current Limitations
- **Java not bundled**: Must install Java separately via Package Center or manually
- **Single volume**: Defaults to `/volume1/` (configurable but not officially supported)
- **English UI only**: Web interface primarily in English (backend has French error messages)
- **Self-signed certificate**: Generated certificate requires browser exception (can be replaced)
- **Manual profile updates**: Server profiles must be refreshed manually

### Not Included in v1.0.0
- Multi-volume selector UI
- French web interface translation
- Email notifications
- Docker container support
- Automatic Minecraft server updates
- Plugin/mod marketplace

**Planned for v1.1.0**: See Roadmap section below

---

## 📖 Documentation

Complete documentation is available in the `docs/` directory:

- **[Installation Guide](docs/installation-guide.md)**: Step-by-step installation and configuration (English & French)
- **[Build Instructions](docs/build-instructions.md)**: How to build from source
- **[Architecture Documentation](docs/architecture.md)**: Technical architecture overview
- **[FAQ](docs/faq.md)**: Frequently Asked Questions
- **[CHANGELOG](CHANGELOG.md)**: Full version history

---

## 🧪 Testing

This release has been extensively tested:

### Test Coverage
✅ Fresh installation on DS920+ DSM 7.2
✅ DSM authentication and authorization
✅ Server creation (Vanilla, Paper, Forge, Mohist)
✅ Server lifecycle (start/stop/restart/delete)
✅ Real-time console and command execution
✅ Player connections and gameplay
✅ Manual and scheduled backups
✅ Backup restore functionality
✅ Package upgrade with config preservation
✅ Uninstall and reinstall with data preservation
✅ Reverse proxy configuration
✅ Multi-server concurrent execution (5 servers)
✅ Resource monitoring accuracy
✅ Graceful shutdown on NAS reboot

### Test Hardware
- **Model**: Synology DS920+ (geminilake)
- **DSM**: 7.2
- **RAM**: 20GB
- **Java**: OpenJDK 11, OpenJDK 17
- **Minecraft**: 1.19.4, 1.20.1, 1.21.0
- **Server Types**: Vanilla, Paper, Forge, Mohist

---

## 🔐 Security

### Security Features
- ✅ DSM PAM authentication integration
- ✅ Administrator group requirement (no public access)
- ✅ Input validation and sanitization
- ✅ Path normalization (prevent directory traversal)
- ✅ Audit logging to DSM syslog
- ✅ HTTPS enforced with SSL/TLS
- ✅ Process isolation (non-root mineos user)
- ✅ Screen session per server (isolation)

### Security Recommendations
1. **Do not expose port 8443 to Internet** (use VPN or local network only)
2. **Use strong DSM passwords** and enable 2FA
3. **Keep DSM updated** to latest version
4. **Enable DSM firewall** and limit SSH access
5. **Use Minecraft whitelist** for servers (`white-list=true`)
6. **Replace self-signed certificate** with trusted cert if needed

### Vulnerability Disclosure
If you discover a security vulnerability, please email security@example.com (or create a private GitHub Security Advisory). **Do not** create public issues for security concerns.

---

## 🛣️ Roadmap

### Planned for v1.1.0 (Q1 2026)
- 🌐 French web interface translation
- 📁 Multi-volume selector in UI
- 📧 Email notifications for server events
- 🔔 DSM notification integration
- 📅 Advanced backup scheduling (weekly, monthly patterns)
- 🌍 External backup destinations (NFS, SMB, S3)
- 🐳 Docker container support for isolated servers

### Under Consideration (v1.2.0+)
- 👥 Multi-user support with granular permissions
- 🔌 Plugin/mod management interface
- 🔄 Automatic Minecraft server updates
- 📊 Advanced performance metrics and graphs
- 🏪 Modpack marketplace integration
- 🔗 LDAP/Active Directory integration

### Community Requests
Have a feature request? Open an issue on GitHub with the "enhancement" label!

---

## 🙏 Credits and Acknowledgments

### MineOS-DSM Team
- **Gilles**: DSM adaptation, build system, testing, documentation

### Upstream Projects
- **[MineOS-node](https://github.com/hexparrot/mineos-node)** by William Dizon (hexparrot)
  Original web-based Minecraft server management interface

- **[spksrc](https://github.com/SynoCommunity/spksrc)** by SynoCommunity
  Synology package build framework

### Dependencies
- Node.js, Express.js, Socket.io, Passport.js, Winston
- rdiff-backup, screen, rsync
- And many other open-source libraries

### Community
Thank you to all testers, contributors, and users who helped make this release possible!

---

## 📜 License

This project maintains compatibility with the original MineOS-node license while adding DSM-specific code under compatible terms.

See [LICENSE](LICENSE) for full details.

---

## 🔗 Links

- **GitHub Repository**: [Your GitHub URL]
- **Original MineOS**: https://github.com/hexparrot/mineos-node
- **Documentation**: [docs/](docs/)
- **Issue Tracker**: [GitHub Issues]
- **Synology Community**: [Forum Thread if available]

---

## 📞 Support

### Getting Help
1. **Read the documentation**: [docs/installation-guide.md](docs/installation-guide.md) and [docs/faq.md](docs/faq.md)
2. **Check existing issues**: Search GitHub Issues for similar problems
3. **Create a new issue**: Include logs, DSM version, and steps to reproduce

### Providing Feedback
We'd love to hear from you! Please:
- ⭐ **Star the repository** if you find it useful
- 🐛 **Report bugs** via GitHub Issues
- 💡 **Suggest features** via GitHub Issues with "enhancement" label
- 📝 **Share your experience** in discussions

---

## 🎉 Thank You!

Thank you for using MineOS for Synology DSM! We hope this tool brings joy and simplifies your Minecraft server hosting experience.

Happy mining! ⛏️

---

**MineOS for Synology DSM v1.0.0-DSM1**
Released: November 18, 2025
Built with ❤️ for the Synology and Minecraft communities
