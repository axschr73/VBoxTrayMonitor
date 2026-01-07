# VirtualBox VM Tray Monitor

A lightweight PowerShell script that monitors your VirtualBox VM status and displays it in the Windows system tray.

## Files Included

- `VBoxTrayMonitor.ps1` - Main PowerShell script
- `VBoxTrayMonitor.vbs` - VBScript launcher (runs without console window)
- `archlinux_icon.ico` - Arch Linux icon for the system tray
- `README.md` - This file

## Features

- **Custom icon support** - Use your own .ico file (like an Arch Linux logo) or default colored dots
- **Status overlay** - Small colored indicator (green/red/gray) appears on custom icons to show VM state
- **System tray icon** showing VM status (green = running, red = stopped, gray = other states)
- **Right-click menu** with options to:
  - View current status
  - Start VM (headless mode)
  - Stop VM (graceful or immediate)
  - Exit monitor
- **Auto-refresh** every 5 seconds
- **Minimal resource usage** (PowerShell only, no dependencies)

## Setup Instructions

### 1. Verify Your VM Name

The script is configured to monitor a VM named **"ARCH"**. Make sure your VirtualBox VM has exactly this name, or edit the script:

```powershell
param(
    [string]$VMName = "ARCH"  # Change if your VM has a different name
)
```

### 2. Run the Script

**Option A: Run directly (one-time)**
```powershell
powershell.exe -ExecutionPolicy Bypass -File "C:\path\to\VBoxTrayMonitor.ps1"
```

**Option B: Auto-start with Windows (Recommended)**

For a completely hidden startup without any console window:

1. Use the included `VBoxTrayMonitor.vbs` file
2. Press `Win + R`, type `shell:startup`, press Enter
3. Create a shortcut to `VBoxTrayMonitor.vbs` in the startup folder
4. The monitor will start automatically on login with no visible windows

**Option C: Create a manual shortcut**
1. Right-click on desktop → New → Shortcut
2. Enter as location:
   ```
   powershell.exe -WindowStyle Hidden -ExecutionPolicy Bypass -File "C:\path\to\VBoxTrayMonitor.ps1"
   ```
3. Name it "VBox Monitor"
4. (Optional) Change icon: Right-click shortcut → Properties → Change Icon

### 3. Using the Monitor

Once running, you'll see an icon in your system tray:
- **Green dot**: VM is running
- **Red dot**: VM is powered off
- **Gray dot**: VM is paused/saved or other state

Right-click the icon to:
- Start the VM in headless mode
- Stop the VM (choose graceful ACPI shutdown or immediate power off)
- Exit the monitor

## Troubleshooting

**"VM not found" error:**
- Check that the VM name matches exactly (case-sensitive)
- Verify VirtualBox is installed at: `C:\Program Files\Oracle\VirtualBox\`

**Script doesn't start:**
- Run PowerShell as Administrator and enable script execution:
  ```powershell
  Set-ExecutionPolicy RemoteSigned -Scope CurrentUser
  ```

**Monitor appears to freeze:**
- The script checks every 5 seconds. If VirtualBox is busy, it may take longer

## Customization

### Using a Different Icon

The script automatically looks for `archlinux_icon.ico` in its folder. To use a different icon:

1. Replace `archlinux_icon.ico` with your own .ico file (keep the same filename)
2. Or edit the script to use a different filename
3. Recommended icon size: 16x16 or 32x32 pixels

The colored status dot will appear in the bottom-right corner:
- Green dot = running, red dot = stopped, gray dot = other states

### Other Customizations

You can modify these values in the script:

- **Check interval**: Change `$timer.Interval = 5000` (in milliseconds)
- **VBoxManage path**: Update if VirtualBox is installed elsewhere
- **Icon colors**: Modify the `Create-Icon` function

## Requirements

- Windows 10/11
- VirtualBox installed
- PowerShell 5.1 or later (built into Windows)

## Stopping the Monitor

Right-click the tray icon and select "Exit Monitor", or kill the PowerShell process from Task Manager.
