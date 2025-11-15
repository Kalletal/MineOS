# MineOS-DSM Installation Guide

Complete guide to installing and configuring MineOS on Synology DSM 7.x

## Table of Contents

1. [Prerequisites](#prerequisites)
2. [Installation](#installation)
3. [First-Time Setup](#first-time-setup)
4. [Configuration](#configuration)
5. [Accessing the Web Interface](#accessing-the-web-interface)
6. [Troubleshooting](#troubleshooting)
7. [Upgrading](#upgrading)
8. [Uninstalling](#uninstalling)

## Prerequisites

### System Requirements

- **Synology NAS**: DS920+, DS918+, DS718+, DS218+, or other x86_64 models
- **DSM Version**: 7.0 or higher (DSM 7.2 recommended)
- **RAM**: Minimum 4GB (8GB+ recommended for multiple servers)
- **Storage**: At least 10GB free space for MineOS and Minecraft servers
- **Architecture**: x86_64 (geminilake, apollolake, or x86-64)

### Required Software

1. **Java Runtime**: Install from DSM Package Center
   - Open Package Center
   - Search for "Java 8" or "Java 11"
   - Install the Java package

2. **Node.js** (Optional, if not bundled):
   - MineOS requires Node.js 14.x
   - Check if Node.js v14 package is available in Package Center
   - If not available, it may be bundled with the MineOS package

## Installation

### Method 1: Install from Package Center (Recommended)

*Note: This method requires the package to be published in a SynoCommunity repository or private package source*

1. Open **Package Center** in DSM
2. Go to **Settings** → **Package Sources**
3. Click **Add** and enter the package source URL
4. Search for **MineOS**
5. Click **Install**
6. Follow the installation wizard
7. Click **Done** when installation completes

### Method 2: Manual Installation (Development/Testing)

1. **Download the SPK file**:
   - Get `MineOS_geminilake-dsm7_1.0.0-1.spk` (or appropriate version for your NAS)
   - Save it to your computer

2. **Upload to DSM**:
   - Open **Package Center** in DSM
   - Click **Manual Install** (top-right corner)
   - Click **Browse** and select the downloaded SPK file
   - Click **Next**

3. **Review Installation Settings**:
   - Read and accept the terms
   - Review required permissions
   - Click **Next**

4. **Wait for Installation**:
   - Package will be installed to `/var/packages/MineOS/`
   - Required directories will be created
   - SSL certificates will be generated
   - Service user `mineos` will be created

5. **Installation Complete**:
   - Click **Done**
   - MineOS service will start automatically

## First-Time Setup

### Post-Installation Verification

1. **Check Service Status**:
   - Open **Package Center**
   - Find **MineOS** in installed packages
   - Verify it shows as **Running**

2. **Check Logs** (if needed):
   ```bash
   # SSH to your NAS as admin
   ssh admin@your-nas-ip

   # View MineOS logs
   sudo cat /var/packages/MineOS/var/logs/mineos.log
   ```

3. **Verify Directories Created**:
   - `/volume1/minecraft/` - Server data directory
   - `/volume1/minecraft-backups/` - Backup storage
   - `/var/packages/MineOS/etc/` - Configuration files
   - `/var/packages/MineOS/var/` - Runtime data and logs

## Configuration

### Configuration File

The main configuration file is located at:
```
/var/packages/MineOS/etc/mineos.conf
```

Default configuration:
```ini
use_https = true
socket_host = 0.0.0.0
socket_port = 8443
base_directory = /volume1/minecraft
backup_directory = /volume1/minecraft-backups
log_directory = /var/packages/MineOS/var/logs
ssl_private_key = /var/packages/MineOS/etc/ssl/mineos.key
ssl_certificate = /var/packages/MineOS/etc/ssl/mineos.crt
ssl_cert_chain =
webui_locale = en_US
```

### Changing the Port

To change the web interface port:

1. SSH to your NAS
2. Edit the configuration:
   ```bash
   sudo vi /var/packages/MineOS/etc/mineos.conf
   ```
3. Change `socket_port = 8443` to your desired port
4. Save and restart MineOS:
   ```bash
   sudo synopkg stop MineOS
   sudo synopkg start MineOS
   ```

### SSL Certificates

MineOS generates self-signed SSL certificates during installation. To use your own certificates:

1. Replace the certificate files:
   ```bash
   sudo cp your-cert.crt /var/packages/MineOS/etc/ssl/mineos.crt
   sudo cp your-key.key /var/packages/MineOS/etc/ssl/mineos.key
   sudo chown mineos:mineos /var/packages/MineOS/etc/ssl/mineos.*
   ```

2. Restart MineOS:
   ```bash
   sudo synopkg restart MineOS
   ```

## Accessing the Web Interface

### Access MineOS

1. **Open your web browser**

2. **Navigate to**:
   ```
   https://your-nas-ip:8443
   ```

   Or if you configured a hostname:
   ```
   https://your-nas-name.local:8443
   ```

3. **Accept the SSL Warning** (if using self-signed certificate):
   - Click "Advanced"
   - Click "Proceed" or "Accept Risk"

4. **Login with DSM Credentials**:
   - Username: Your DSM admin username
   - Password: Your DSM password
   - Only users in the `administrators` group can login

### User Access Control

By default, only DSM administrators can access MineOS. To grant access to other users:

1. Create a `mineos` group in DSM:
   ```bash
   sudo synogroup --add mineos
   ```

2. Add users to the group:
   ```bash
   sudo synogroup --member mineos username1 username2
   ```

3. Users in either `administrators` or `mineos` groups can now login

## Troubleshooting

### MineOS Won't Start

1. **Check Java Installation**:
   ```bash
   java -version
   ```
   If Java is not installed, install it via Package Center

2. **Check Node.js**:
   ```bash
   /var/packages/Node.js_v14/target/bin/node --version
   ```

3. **Check Logs**:
   ```bash
   sudo cat /var/packages/MineOS/var/logs/mineos.log
   sudo cat /var/log/synopkg.log | grep MineOS
   ```

4. **Manual Start** (for debugging):
   ```bash
   sudo su - mineos
   cd /var/packages/MineOS/target
   /var/packages/Node.js_v14/target/bin/node webui-dsm.js
   ```

### Can't Access Web Interface

1. **Verify Service is Running**:
   ```bash
   sudo synopkg status MineOS
   ```

2. **Check Port**:
   ```bash
   sudo netstat -tlnp | grep 8443
   ```
   Should show Node.js listening on port 8443

3. **Check Firewall**:
   - Go to DSM Control Panel → Security → Firewall
   - Ensure port 8443 is allowed
   - Or add a firewall rule for the MineOS port

4. **Test from NAS**:
   ```bash
   curl -k https://localhost:8443
   ```
   Should return HTML content

### Login Fails

1. **Verify DSM Credentials**:
   - Ensure you're using valid DSM username/password
   - Check that the user is in `administrators` or `mineos` group

2. **Check DSM User Database**:
   ```bash
   sudo synouser --get your-username
   ```

3. **Review Authentication Logs**:
   ```bash
   sudo cat /var/packages/MineOS/var/logs/mineos.log | grep auth
   ```

### Permission Errors

If you see permission errors:

1. **Fix Ownership**:
   ```bash
   sudo chown -R mineos:mineos /var/packages/MineOS/var
   sudo chown -R mineos:mineos /volume1/minecraft
   sudo chown -R mineos:mineos /volume1/minecraft-backups
   ```

2. **Fix Permissions**:
   ```bash
   sudo chmod 750 /var/packages/MineOS/var
   sudo chmod 750 /volume1/minecraft
   sudo chmod 750 /volume1/minecraft-backups
   ```

## Upgrading

### Upgrade Process

1. **Download New Version**:
   - Get the updated SPK file

2. **Stop Minecraft Servers** (recommended):
   - Stop all running servers via MineOS interface
   - This prevents data corruption

3. **Install Update**:
   - Package Center → MineOS → **Uninstall** (choose to keep data)
   - Or: Upload new SPK file for in-place upgrade

4. **Verify Upgrade**:
   - Check that MineOS starts successfully
   - Verify all servers and backups are intact
   - Check configuration is preserved

### Upgrade Notes

- Server data in `/volume1/minecraft/` is **preserved** during upgrades
- Backups in `/volume1/minecraft-backups/` are **preserved**
- Configuration in `/var/packages/MineOS/etc/` may be **merged** with new defaults
- Custom SSL certificates should be **backed up** before upgrading

## Uninstalling

### Clean Uninstall (Keep Data)

1. **Stop All Servers**:
   - Use MineOS interface to stop all Minecraft servers

2. **Uninstall Package**:
   - Package Center → MineOS → **Uninstall**
   - When prompted, choose **Keep data**

3. **Data Preserved**:
   - Server data remains in `/volume1/minecraft/`
   - Backups remain in `/volume1/minecraft-backups/`
   - You can reinstall MineOS later and servers will be available

### Complete Removal (Delete Everything)

**⚠️ WARNING**: This will delete all Minecraft servers and backups!

1. **Backup Important Worlds** (if needed):
   - Copy `/volume1/minecraft/` to external storage
   - Copy `/volume1/minecraft-backups/` to external storage

2. **Uninstall Package**:
   - Package Center → MineOS → **Uninstall**

3. **Manual Cleanup**:
   ```bash
   sudo rm -rf /volume1/minecraft
   sudo rm -rf /volume1/minecraft-backups
   sudo synouser --del mineos
   sudo synogroup --del mineos
   ```

## Advanced Configuration

### Reverse Proxy Setup

To access MineOS via a custom subdomain (e.g., `mineos.yournas.com`):

1. **DSM Control Panel** → **Application Portal** → **Reverse Proxy**
2. Click **Create**
3. Configure:
   - Source: `mineos.yournas.com` port `443`
   - Destination: `localhost` port `8443`
   - Enable WebSocket
4. Access via: `https://mineos.yournas.com`

### Custom Domain and SSL

1. Set up DDNS in DSM
2. Obtain Let's Encrypt certificate via DSM
3. Configure reverse proxy to use the certificate
4. Access via your custom domain with valid SSL

## Next Steps

After installation:
1. ✅ Access the web interface
2. 📦 Create your first Minecraft server
3. 🎮 Configure server properties
4. 💾 Set up automated backups
5. 👥 Share server IP with friends

For server management, see the [User Guide](user-guide.md) (coming soon).

## Support

- **Issues**: Report problems on the project issue tracker
- **Documentation**: Check [MineOS Documentation](https://minecraft.codeemo.com/mineoswiki/)
- **Community**: Visit [Synology Community Forums](https://community.synology.com/)
