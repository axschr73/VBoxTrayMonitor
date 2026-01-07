# VirtualBox VM Tray Monitor
# Monitors a VirtualBox VM and displays status in system tray

param(
    [string]$VMName = "ARCH"
)

# Automatically use archlinux_icon.ico from the script's directory
$ScriptDir = Split-Path -Parent $MyInvocation.MyCommand.Path
$IconPath = Join-Path $ScriptDir "archlinux_icon.ico"

Add-Type -AssemblyName System.Windows.Forms
Add-Type -AssemblyName System.Drawing

# Create notification icon
$notifyIcon = New-Object System.Windows.Forms.NotifyIcon
$notifyIcon.Visible = $true

# Create context menu
$contextMenu = New-Object System.Windows.Forms.ContextMenuStrip
$menuItemStatus = New-Object System.Windows.Forms.ToolStripMenuItem
$menuItemStart = New-Object System.Windows.Forms.ToolStripMenuItem
$menuItemStop = New-Object System.Windows.Forms.ToolStripMenuItem
$menuItemSeparator = New-Object System.Windows.Forms.ToolStripSeparator
$menuItemExit = New-Object System.Windows.Forms.ToolStripMenuItem

$menuItemStatus.Text = "Status: Checking..."
$menuItemStatus.Enabled = $false
$menuItemStart.Text = "Start VM"
$menuItemStop.Text = "Stop VM"
$menuItemExit.Text = "Exit Monitor"

$contextMenu.Items.Add($menuItemStatus) | Out-Null
$contextMenu.Items.Add($menuItemSeparator) | Out-Null
$contextMenu.Items.Add($menuItemStart) | Out-Null
$contextMenu.Items.Add($menuItemStop) | Out-Null
$contextMenu.Items.Add($menuItemSeparator) | Out-Null
$contextMenu.Items.Add($menuItemExit) | Out-Null

$notifyIcon.ContextMenuStrip = $contextMenu

# Function to create icon with status overlay
function Create-Icon {
    param(
        [string]$Color,
        [string]$CustomIconPath = ""
    )
    
    # If custom icon is provided and exists, use it with overlay
    if ($CustomIconPath -and (Test-Path $CustomIconPath)) {
        try {
            # Load the custom icon and convert to bitmap
            $customIcon = New-Object System.Drawing.Icon($CustomIconPath)
            $iconBitmap = $customIcon.ToBitmap()
            
            # Create our working bitmap and graphics
            $bitmap = New-Object System.Drawing.Bitmap(32, 32)
            $graphics = [System.Drawing.Graphics]::FromImage($bitmap)
            $graphics.SmoothingMode = [System.Drawing.Drawing2D.SmoothingMode]::AntiAlias
            $graphics.InterpolationMode = [System.Drawing.Drawing2D.InterpolationMode]::HighQualityBicubic
            
            # Draw the base icon first
            $graphics.Clear([System.Drawing.Color]::Transparent)
            $graphics.DrawImage($iconBitmap, 0, 0, 32, 32)
            
            # Make status indicator MUCH larger and more visible
            $statusSize = 14  # Much larger - about half the icon size
            $statusX = $bitmap.Width - $statusSize - 1
            $statusY = $bitmap.Height - $statusSize - 1
            
            # Determine color
            if ($Color -eq "Green") {
                $brush = New-Object System.Drawing.SolidBrush([System.Drawing.Color]::FromArgb(0, 255, 0))
                $borderBrush = New-Object System.Drawing.SolidBrush([System.Drawing.Color]::FromArgb(0, 200, 0))
            } elseif ($Color -eq "Red") {
                $brush = New-Object System.Drawing.SolidBrush([System.Drawing.Color]::FromArgb(255, 0, 0))
                $borderBrush = New-Object System.Drawing.SolidBrush([System.Drawing.Color]::FromArgb(200, 0, 0))
            } else {
                $brush = New-Object System.Drawing.SolidBrush([System.Drawing.Color]::FromArgb(150, 150, 150))
                $borderBrush = New-Object System.Drawing.SolidBrush([System.Drawing.Color]::FromArgb(100, 100, 100))
            }
            
            # Draw very thick black border for maximum visibility
            $graphics.FillEllipse([System.Drawing.Brushes]::Black, $statusX - 3, $statusY - 3, $statusSize + 6, $statusSize + 6)
            # Draw colored border
            $graphics.FillEllipse($borderBrush, $statusX - 1, $statusY - 1, $statusSize + 2, $statusSize + 2)
            # Draw status circle
            $graphics.FillEllipse($brush, $statusX, $statusY, $statusSize, $statusSize)
            
            $graphics.Dispose()
            $brush.Dispose()
            $borderBrush.Dispose()
            $iconBitmap.Dispose()
            
            # Convert to icon
            $hIcon = $bitmap.GetHicon()
            $icon = [System.Drawing.Icon]::FromHandle($hIcon)
            
            return $icon
        } catch {
            # Fall back to simple icon if there's an error
        }
    }
    
    # Fallback: Create simple colored dot icon
    $bitmap = New-Object System.Drawing.Bitmap 16, 16
    $graphics = [System.Drawing.Graphics]::FromImage($bitmap)
    $graphics.SmoothingMode = [System.Drawing.Drawing2D.SmoothingMode]::AntiAlias
    
    if ($Color -eq "Green") {
        $brush = [System.Drawing.Brushes]::LimeGreen
    } elseif ($Color -eq "Red") {
        $brush = [System.Drawing.Brushes]::Red
    } else {
        $brush = [System.Drawing.Brushes]::Gray
    }
    
    $graphics.FillEllipse($brush, 2, 2, 12, 12)
    $graphics.Dispose()
    
    $hIcon = $bitmap.GetHicon()
    $icon = [System.Drawing.Icon]::FromHandle($hIcon)
    
    return $icon
}

# Function to check VM status
function Get-VMStatus {
    try {
        $vboxManage = "C:\Program Files\Oracle\VirtualBox\VBoxManage.exe"
        
        if (-not (Test-Path $vboxManage)) {
            return "NotFound"
        }
        
        $output = & $vboxManage showvminfo $VMName --machinereadable 2>&1
        
        if ($LASTEXITCODE -ne 0) {
            return "NotFound"
        }
        
        $statusLine = $output | Where-Object { $_ -match '^VMState=' }
        
        if ($statusLine -match 'VMState="([^"]+)"') {
            return $matches[1]
        }
        
        return "Unknown"
    } catch {
        return "Error"
    }
}

# Function to start VM
function Start-VM {
    try {
        $vboxManage = "C:\Program Files\Oracle\VirtualBox\VBoxManage.exe"
        Start-Process -FilePath $vboxManage -ArgumentList "startvm `"$VMName`" --type headless" -NoNewWindow -Wait
        Start-Sleep -Seconds 2
    } catch {
        [System.Windows.Forms.MessageBox]::Show("Failed to start VM: $_", "Error")
    }
}

# Function to stop VM
function Stop-VM {
    $result = [System.Windows.Forms.MessageBox]::Show(
        "Do you want to gracefully shutdown the VM (ACPI)?`n`nClick 'No' for immediate power off.",
        "Stop VM",
        [System.Windows.Forms.MessageBoxButtons]::YesNoCancel,
        [System.Windows.Forms.MessageBoxIcon]::Question
    )
    
    try {
        $vboxManage = "C:\Program Files\Oracle\VirtualBox\VBoxManage.exe"
        
        if ($result -eq [System.Windows.Forms.DialogResult]::Yes) {
            Start-Process -FilePath $vboxManage -ArgumentList "controlvm `"$VMName`" acpipowerbutton" -NoNewWindow -Wait
        } elseif ($result -eq [System.Windows.Forms.DialogResult]::No) {
            Start-Process -FilePath $vboxManage -ArgumentList "controlvm `"$VMName`" poweroff" -NoNewWindow -Wait
        }
        
        Start-Sleep -Seconds 2
    } catch {
        [System.Windows.Forms.MessageBox]::Show("Failed to stop VM: $_", "Error")
    }
}

# Function to update status
function Update-Status {
    $status = Get-VMStatus
    
    switch ($status) {
        "running" {
            $notifyIcon.Icon = Create-Icon "Green" $IconPath
            $notifyIcon.Text = "$VMName is running"
            $menuItemStatus.Text = "Status: Running"
            $menuItemStart.Enabled = $false
            $menuItemStop.Enabled = $true
        }
        "poweroff" {
            $notifyIcon.Icon = Create-Icon "Red" $IconPath
            $notifyIcon.Text = "$VMName is powered off"
            $menuItemStatus.Text = "Status: Powered Off"
            $menuItemStart.Enabled = $true
            $menuItemStop.Enabled = $false
        }
        "saved" {
            $notifyIcon.Icon = Create-Icon "Gray" $IconPath
            $notifyIcon.Text = "$VMName is saved"
            $menuItemStatus.Text = "Status: Saved"
            $menuItemStart.Enabled = $true
            $menuItemStop.Enabled = $false
        }
        "paused" {
            $notifyIcon.Icon = Create-Icon "Gray" $IconPath
            $notifyIcon.Text = "$VMName is paused"
            $menuItemStatus.Text = "Status: Paused"
            $menuItemStart.Enabled = $false
            $menuItemStop.Enabled = $true
        }
        "NotFound" {
            $notifyIcon.Icon = Create-Icon "Red" $IconPath
            $notifyIcon.Text = "VM '$VMName' not found"
            $menuItemStatus.Text = "Status: VM Not Found"
            $menuItemStart.Enabled = $false
            $menuItemStop.Enabled = $false
        }
        default {
            $notifyIcon.Icon = Create-Icon "Gray" $IconPath
            $notifyIcon.Text = "$VMName status: $status"
            $menuItemStatus.Text = "Status: $status"
            $menuItemStart.Enabled = $false
            $menuItemStop.Enabled = $false
        }
    }
}

# Event handlers
$menuItemStart.Add_Click({
    Start-VM
    Update-Status
})

$menuItemStop.Add_Click({
    Stop-VM
    Update-Status
})

$menuItemExit.Add_Click({
    $notifyIcon.Visible = $false
    $notifyIcon.Dispose()
    [System.Windows.Forms.Application]::Exit()
})

# Timer for periodic status updates
$timer = New-Object System.Windows.Forms.Timer
$timer.Interval = 5000  # Check every 5 seconds
$timer.Add_Tick({
    Update-Status
})
$timer.Start()

# Initial status check
Update-Status

# Keep the script running
[System.Windows.Forms.Application]::Run()
