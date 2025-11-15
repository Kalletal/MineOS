# Quickstart Guide: MineOS-DSM Development

**Feature**: 001-mineos-dsm-adaptation
**Audience**: Developers working on the MineOS-DSM adaptation
**Last Updated**: 2025-11-15

## Prerequisites

### Development Environment

**Hardware**:
- Development machine: Linux, macOS, or WSL2 on Windows
- Target test device: Synology DS920+ (or compatible geminilake NAS) running DSM 7.2

**Software**:
- Git
- Docker (for spksrc build environment)
- Text editor / IDE
- SSH client
- Web browser

**Knowledge**:
- Basic Linux command line
- JavaScript/Node.js (for MineOS-node modifications)
- Bash scripting (for SPK scripts)
- Understanding of Synology DSM concepts

### Access Requirements

- SSH access to test Synology NAS
- Admin credentials on test NAS
- Ability to enable developer mode on DSM

## Project Setup

### 1. Clone Repository

```bash
# Clone the MineOS-DSM repository
git clone https://github.com/[your-org]/mineos-dsm.git
cd mineos-dsm

# Initialize submodules (spksrc and mineos-node)
git submodule update --init --recursive
```

### 2. Set Up spksrc Build Environment

```bash
# Navigate to spksrc
cd build/spksrc

# Build the Docker build environment
docker build -t spksrc .

# Verify environment
docker run --rm spksrc /bin/bash -c "echo 'Environment ready'"
```

### 3. Configure Build

```bash
# Create local configuration
cp spk/src/mineos-dsm.sc.example spk/src/mineos-dsm.sc

# Edit configuration for your environment
nano spk/src/mineos-dsm.sc
```

### 4. Enable DSM Developer Mode (on test NAS)

```bash
# SSH into NAS
ssh admin@nas-ip-address

# Enable developer mode
sudo synoservicecfg --enable ssh

# Create directory for manual SPK testing
sudo mkdir -p /volume1/@appstore/testing
```

## Development Workflow

### Build the SPK Package

```bash
# From project root
cd build/spksrc

# Build for DS920+ (geminilake architecture)
make arch-geminilake-7.0

# Package will be created in:
# build/output/MineOS-1.0.0-geminilake-DSM1.spk
```

### Install on Test NAS

#### Option 1: Via Package Center (Recommended)

1. Open DSM Package Center
2. Click "Manual Install"
3. Upload the SPK file
4. Follow installation prompts

#### Option 2: Via Command Line

```bash
# Copy SPK to NAS
scp build/output/MineOS-*.spk admin@nas-ip:/tmp/

# SSH into NAS
ssh admin@nas-ip

# Install package
sudo synopkg install /tmp/MineOS-*.spk

# Start package
sudo synopkg start MineOS
```

### Access MineOS Web Interface

```
https://nas-ip-address:8443
```

Login with your DSM admin credentials.

### View Logs

```bash
# SSH into NAS
ssh admin@nas-ip

# View MineOS logs
tail -f /var/packages/MineOS/var/logs/mineos.log

# View DSM system logs
sudo tail -f /var/log/messages | grep MineOS
```

## Development Tasks

### Modify Authentication (Example)

```bash
# Edit DSM authentication module
nano mineos-node/dsm-patches/auth-dsm.js

# Test changes
# 1. Rebuild SPK
# 2. Uninstall old version: sudo synopkg uninstall MineOS
# 3. Install new version
# 4. Test login
```

### Update SPK Scripts

```bash
# Edit installation script
nano spk/scripts/postinst

# Test changes
# Rebuild and reinstall (uninstall first)
```

### Test Backup Functionality

```bash
# Create a test server via web UI
# Run backup via web UI or API:
curl -k -X POST \
  https://nas-ip:8443/api/backups/test-server \
  -H 'Cookie: connect.sid=YOUR_SESSION_COOKIE' \
  -H 'Content-Type: application/json' \
  -d '{"description":"Test backup"}'

# Verify backup files
ssh admin@nas-ip
ls -lh /volume1/minecraft-backups/test-server/
```

## Testing Checklist

### Installation Tests

- [ ] Fresh install on clean NAS
- [ ] Install with existing Java packages
- [ ] Install without Java (should prompt)
- [ ] Verify service starts automatically
- [ ] Verify web UI accessible
- [ ] Verify login with DSM credentials

### Server Management Tests

- [ ] Create vanilla server
- [ ] Create modded server (Forge/Fabric)
- [ ] Start server
- [ ] Stop server
- [ ] Restart server
- [ ] Delete server
- [ ] Multiple concurrent servers

### Backup/Restore Tests

- [ ] Manual backup
- [ ] Scheduled backup (cron)
- [ ] Restore from backup
- [ ] Delete old backups
- [ ] Large world backup (>5GB)

### Upgrade Tests

- [ ] Upgrade from v1.0.0 to v1.0.1 (with data)
- [ ] Config migration works
- [ ] No data loss
- [ ] Service restarts correctly

### Uninstall Tests

- [ ] Uninstall with data preservation
- [ ] Uninstall with data removal
- [ ] Clean removal of package files
- [ ] User/group cleanup (if selected)

## Common Issues

### Build Failures

**Error**: `make: *** No rule to make target`

**Solution**: Ensure you're in the correct directory (build/spksrc) and spksrc is properly initialized.

**Error**: `Docker daemon not running`

**Solution**: Start Docker service: `sudo systemctl start docker`

### Installation Failures

**Error**: `Package installation failed: dependency not met`

**Solution**: Check INFO file dependencies match what's available on DSM 7.2.

**Error**: `Port 8443 already in use`

**Solution**: Change port in mineos.conf or stop conflicting service.

### Runtime Issues

**Error**: `Authentication failed` (even with correct credentials)

**Solution**: Check auth-dsm.js logs, verify synouser command works:
```bash
/usr/syno/bin/synouser --auth admin yourpassword
```

**Error**: `Server won't start` (Java error)

**Solution**: Check Java path configuration, verify Java version matches Minecraft requirements.

## Debugging Tips

### Enable Debug Logging

```bash
# Edit mineos config on NAS
nano /var/packages/MineOS/etc/mineos.conf

# Add:
# log_level = debug

# Restart MineOS
sudo synopkg restart MineOS
```

### Inspect Package Contents

```bash
# Extract SPK to inspect
mkdir spk-contents
tar -xf MineOS-*.spk -C spk-contents
cd spk-contents

# Extract package.tgz
tar -xzf package.tgz

# Inspect structure
tree .
```

### Test DSM API Calls

```bash
# Test authentication
curl -k -X POST https://nas-ip:8443/auth/login \
  -H 'Content-Type: application/json' \
  -d '{"username":"admin","password":"yourpass"}'

# Save session cookie for subsequent requests
```

## Performance Testing

### Load Test Multiple Servers

```bash
# Start 5 servers and measure resource usage
for i in {1..5}; do
  curl -k -X POST https://nas-ip:8443/api/servers/test-$i/start \
    -H 'Cookie: connect.sid=SESSION'
done

# Monitor resources
ssh admin@nas-ip
htop
```

### Memory Profiling

```bash
# Check Node.js memory usage
ps aux | grep node

# Check Java processes (Minecraft servers)
ps aux | grep java | awk '{sum+=$6} END {print sum/1024 " MB"}'
```

## Code Style

### JavaScript

Follow MineOS-node existing style:
- 2 spaces for indentation
- Single quotes for strings
- Semicolons required
- Use ES5 (MineOS-node uses Node.js 14)

### Bash Scripts

- 4 spaces for indentation
- Use `#!/bin/bash` shebang
- Quote variables: `"$variable"`
- Check exit codes: `|| exit 1`

## Useful Commands

```bash
# Quick rebuild and deploy
make clean && make arch-geminilake-7.0 && \
  scp build/output/MineOS-*.spk admin@nas-ip:/tmp/

# Watch logs remotely
ssh admin@nas-ip 'tail -f /var/packages/MineOS/var/logs/mineos.log'

# Check package status
ssh admin@nas-ip 'sudo synopkg status MineOS'

# List all Synology packages
ssh admin@nas-ip 'sudo synopkg list'
```

## Next Steps

After basic setup:
1. Read [architecture.md](../../docs/architecture.md) for system design
2. Review [data-model.md](./data-model.md) for data structures
3. Check [API specification](./contracts/api-spec.yaml) for endpoints
4. See [tasks.md](./tasks.md) for implementation checklist

## Getting Help

- Review MineOS-node docs: https://github.com/hexparrot/mineos-node
- spksrc wiki: https://github.com/SynoCommunity/spksrc/wiki
- Synology Developer Guide: https://help.synology.com/developer-guide/
- Project issues: [GitHub Issues](link-to-your-repo)

## Resources

- [Synology Package Structure](https://help.synology.com/developer-guide/synology_package/)
- [spksrc Examples](https://github.com/SynoCommunity/spksrc/tree/master/spk)
- [Node.js 14 Documentation](https://nodejs.org/dist/latest-v14.x/docs/api/)
- [Minecraft Server Setup](https://minecraft.wiki/w/Tutorials/Setting_up_a_server)
