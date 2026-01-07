# ================================
# Windows 11 Client Setup Script
# ================================
# Safe for business deployment
# Requires Administrator

# --- Admin Check ---
if (-not ([Security.Principal.WindowsPrincipal] `
    [Security.Principal.WindowsIdentity]::GetCurrent()
).IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)) {
    Write-Host "Please run this script as Administrator." -ForegroundColor Red
    exit
}

Write-Host "Windows 11 Setup Script Starting..." -ForegroundColor Cyan

# --- Ask machine type ---
$machineType = Read-Host "Is this a Laptop or Desktop? (L/D)"
$machineType = $machineType.ToUpper()

# ================================
# App Removal
# ================================
Write-Host "Removing unwanted apps..."

$appsToRemove = @(
    "Microsoft.Xbox*",
    "Microsoft.GamingApp",
    "Microsoft.XboxGameOverlay",
    "Microsoft.XboxGamingOverlay",
    "Microsoft.XboxIdentityProvider",
    "Microsoft.MicrosoftSolitaireCollection",
    "Microsoft.LinkedIn"
)

foreach ($app in $appsToRemove) {
    Get-AppxPackage -AllUsers -Name $app | Remove-AppxPackage -ErrorAction SilentlyContinue
}

# ================================
# Power Settings
# ================================
Write-Host "Configuring power settings..."

# Disable sleep & hibernate
powercfg /hibernate off
powercfg /change standby-timeout-ac 0
powercfg /change monitor-timeout-ac 60

if ($machineType -eq "L") {
    powercfg /change monitor-timeout-dc 30
    powercfg /change standby-timeout-dc 0
}

# ================================
# Time Zone & Clock
# ================================
Write-Host "Setting time and clock format..."

tzutil /s "Atlantic Standard Time"

Set-ItemProperty `
    -Path "HKCU:\Control Panel\International" `
    -Name sShortTime `
    -Value "h:mm tt"

Set-ItemProperty `
    -Path "HKCU:\Control Panel\International" `
    -Name sTimeFormat `
    -Value "h:mm:ss tt"

# ================================
# Taskbar Cleanup
# ================================
Write-Host "Cleaning taskbar..."

# Disable Widgets
Set-ItemProperty `
    -Path "HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced" `
    -Name TaskbarDa `
    -Value 0

# Keep Task View enabled
Set-ItemProperty `
    -Path "HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced" `
    -Name ShowTaskViewButton `
    -Value 1

# Restart Explorer to apply changes
Stop-Process -Name explorer -Force
Start-Process explorer

# ================================
# Software Install (Winget)
# ================================
Write-Host "Installing standard software..."

if (Get-Command winget -ErrorAction SilentlyContinue) {
    winget install --id Google.Chrome --accept-package-agreements --accept-source-agreements -e
    winget install --id Adobe.Acrobat.Reader.64-bit --accept-package-agreements --accept-source-agreements -e
} else {
    Write-Host "Winget not available or no internet. Skipping installs."
}

Write-Host "Setup complete." -ForegroundColor Green
