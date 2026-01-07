# VirtualBox VM Tray Monitor

A lightweight PowerShell script that monitors your VirtualBox VM status and displays it in the Windows system tray.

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

### 1. Get an Arch Linux Icon

The script automatically looks for `archlinux_icon.ico` in the same folder as the script.

1. **Download an Arch Linux .ico file:**
   - Search for "arch linux icon ico" or "arch linux logo ico"
   - Popular sources: [IconArchive](https://iconarchive.com), [Icons8](https://icons8.com), or GitHub repositories
   - Make sure it's a `.ico` file format

2. **Or convert a PNG to ICO:**
   - Find an Arch Linux logo PNG
   - Use an online converter like [ConvertICO](https://convertico.com) or [ICO Convert](https://icoconvert.com)
   - Recommended size: 16x16 or 32x32 pixels

3. **Save the icon as `archlinux_icon.ico`** in the same folder as `VBoxTrayMonitor.ps1`

**Note:** If the icon file is not found, the script will automatically fall back to simple colored dots.

### 2. Verify Your VM Name

The script is configured to monitor a VM named **"ARCH"**. Make sure your VirtualBox VM has exactly this name, or edit the script:

```powershell
param(
    [string]$VMName = "ARCH"  # Change if your VM has a different name
)
```

### 3. Run the Script

**Option A: Run directly (one-time)**
```powershell
powershell.exe -ExecutionPolicy Bypass -File "C:\path\to\VBoxTrayMonitor.ps1"
```

**Option B: Create a shortcut for easy access**
1. Right-click on desktop → New → Shortcut
2. Enter as location:
   ```
   powershell.exe -WindowStyle Hidden -ExecutionPolicy Bypass -File "C:\path\to\VBoxTrayMonitor.ps1"
   ```
3. Name it "VBox Monitor"
4. (Optional) Change icon: Right-click shortcut → Properties → Change Icon

**Option C: Auto-start with Windows**
1. Press `Win + R`, type `shell:startup`, press Enter
2. Copy the shortcut from Option B into this folder
3. The monitor will start automatically on login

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

### Using Custom Icons

The script supports using custom .ico files. When you specify an icon path:
- The custom icon will be displayed in the tray
- A small colored dot overlay will appear in the bottom-right corner showing status
- Green dot = running, red dot = stopped, gray dot = other states

**Where to find Arch Linux icons:**
- Official Arch Linux logo: Search "arch linux logo" and convert PNG to ICO
- Icon repositories: IconArchive, Icons8, DeviantArt
- Community icon packs on GitHub

**Creating your own icon:**
1. Find an Arch Linux logo (SVG or high-res PNG)
2. Resize to 16x16 or 32x32 pixels for best tray icon quality
3. Convert to .ico format using online tools or GIMP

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
