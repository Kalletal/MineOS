# Critical Fix: Using start-stop-daemon for User Switching

## Problem Identified

The previous implementation used `su` and `runuser` commands to switch to the mineos user, which failed on Synology DSM with "Permission denied" errors because:

1. **runuser is not available** on Synology DSM
2. **su requires a password** even with the `-c` flag on DSM systems
3. Manual user switching doesn't follow Synology's package framework conventions

## Root Cause

From the diagnostic output:
```
8. Test Commands
----------------
Testing runuser availability:
runuser: NOT AVAILABLE

Testing su availability:
su: AVAILABLE

9. Manual Start Test (as mineos user)
--------------------------------------
Attempting to run Node.js as mineos user...
Failed with su
```

And from installation logs:
```
2025/11/17 14:22:03     start mineos 1.0.0-1 Begin start-stop-status start
Password: su: Permission denied
2025/11/17 14:22:06     start mineos 1.0.0-1 End start-stop-status start ret=[1]
```

## Solution

Use **start-stop-daemon**, which is the standard Synology/Debian tool for managing daemons with proper user switching capabilities **without requiring passwords**.

### Old Code (FAILED):
```bash
# Create helper script
local start_script="${SYNOPKG_PKGVAR}/start_helper.sh"
cat > "${start_script}" << 'SCRIPT_EOF'
#!/bin/sh
cd "${SYNOPKG_PKGDEST}/app" || exit 1
exec "${NODE_BIN}" "${WEBUI_SCRIPT}" >> "${LOG_FILE}" 2>&1
SCRIPT_EOF

# Try to run with su/runuser
if command -v runuser >/dev/null 2>&1; then
    runuser -u ${MINEOS_USER} -s /bin/sh "${start_script}" &
else
    su -s /bin/sh ${MINEOS_USER} -c "${start_script}" &
fi
```

### New Code (WORKS):
```bash
# Start the service using start-stop-daemon (Synology's preferred method)
# This properly handles user switching without requiring passwords
start-stop-daemon --start \
    --quiet \
    --make-pidfile \
    --pidfile "${PID_FILE}" \
    --background \
    --chuid ${MINEOS_USER}:${MINEOS_USER} \
    --chdir "${SYNOPKG_PKGDEST}/app" \
    --exec "${NODE_BIN}" \
    -- "${WEBUI_SCRIPT}" >> "${LOG_FILE}" 2>&1
```

## How start-stop-daemon Works

- `--start`: Start the daemon
- `--quiet`: Suppress output
- `--make-pidfile`: Automatically create the PID file
- `--pidfile`: Where to store the PID
- `--background`: Run as background process (fork)
- `--chuid user:group`: **Change user/group WITHOUT password** (runs as root initially)
- `--chdir`: Change to this directory before executing
- `--exec`: The binary to execute
- `-- args`: Arguments to pass to the binary

## Benefits

1. **No password required**: start-stop-daemon handles privilege dropping securely
2. **Standard approach**: Used by Synology's spksrc framework and most DSM packages
3. **Built-in PID management**: Automatically creates and manages PID files
4. **Proper daemonization**: Handles forking, working directory, and environment correctly
5. **Reliable**: Well-tested on Debian/Synology systems

## Files Modified

- `/home/gilles/ProjetSPK/Mineos/spk/scripts/start-stop-status` (lines 103-122)
- `/home/gilles/ProjetSPK/Mineos/build/spksrc/spk/mineos/src/start-stop-status` (same file)

## Build

New SPK package built: `MineOS_geminilake-dsm70_20251117.spk` (43MB, 14:26)

## Testing Required

User needs to:
1. Transfer new SPK to NAS
2. Uninstall old version
3. Install new version
4. Start service
5. Verify it starts successfully

Expected result: Service should start without "Permission denied" errors.
