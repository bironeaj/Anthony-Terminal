#Requires -Version 7.0

$ErrorActionPreference = "Stop"

$ScriptDir = Split-Path -Parent $MyInvocation.MyCommand.Path
$RepoDir = Split-Path -Parent $ScriptDir

function Write-Success { param($msg) Write-Host "[✓] $msg" -ForegroundColor Green }
function Write-Warning { param($msg) Write-Host "[!] $msg" -ForegroundColor Yellow }
function Write-Err { param($msg) Write-Host "[✗] $msg" -ForegroundColor Red }

$BackupDir = Join-Path $env:USERPROFILE ".terminal-backup\$(Get-Date -Format 'yyyyMMdd-HHmmss')"

function Backup-IfExists {
    param($Path)
    if (Test-Path $Path) {
        New-Item -ItemType Directory -Path $BackupDir -Force | Out-Null
        Copy-Item -Path $Path -Destination $BackupDir -Force
        Write-Warning "Backed up $(Split-Path -Leaf $Path) to $BackupDir\"
    }
}

function Copy-Config {
    param($Source, $Dest)
    Backup-IfExists -Path $Dest
    $DestDir = Split-Path -Parent $Dest
    if (-not (Test-Path $DestDir)) {
        New-Item -ItemType Directory -Path $DestDir -Force | Out-Null
    }
    Copy-Item -Path $Source -Destination $Dest -Force
    Write-Success "Copied $(Split-Path -Leaf $Dest)"
}

Write-Host ""
Write-Host "Anthony-Terminal — Windows Installer"
Write-Host "======================================"
Write-Host ""

# --- Prerequisites ---
$Missing = 0

$WTPackage = Get-AppxPackage -Name "Microsoft.WindowsTerminal" -ErrorAction SilentlyContinue
if (-not $WTPackage) {
    Write-Err "Windows Terminal not found. Install from Microsoft Store."
    $Missing = 1
}

if (-not (Get-Command starship -ErrorAction SilentlyContinue)) {
    Write-Err "Starship not found. Install: winget install Starship.Starship"
    $Missing = 1
}

$FontPath = Join-Path $env:LOCALAPPDATA "Microsoft\Windows\Fonts\JetBrainsMonoNerdFont*"
$SystemFontPath = "C:\Windows\Fonts\JetBrainsMonoNerdFont*"
if (-not (Test-Path $FontPath) -and -not (Test-Path $SystemFontPath)) {
    Write-Err "JetBrains Mono Nerd Font not found. Install from: https://www.nerdfonts.com/font-downloads"
    $Missing = 1
}

if ($Missing -eq 1) {
    Write-Host ""
    Write-Err "Install missing prerequisites and re-run."
    exit 1
}

Write-Success "All prerequisites found"
Write-Host ""

# --- Install ---
$StarshipSource = Join-Path $RepoDir "shared\starship.toml"
$StarshipDest = Join-Path $env:USERPROFILE ".config\starship.toml"
Copy-Config -Source $StarshipSource -Dest $StarshipDest

$WTLocalState = Join-Path $env:LOCALAPPDATA "Packages\Microsoft.WindowsTerminal_8wekyb3d8bbwe\LocalState\settings.json"
$WTSource = Join-Path $ScriptDir "windows-terminal\settings.json"
Copy-Config -Source $WTSource -Dest $WTLocalState

# --- PowerShell Profile ---
$ProfileDir = Split-Path -Parent $PROFILE
if (-not (Test-Path $ProfileDir)) {
    New-Item -ItemType Directory -Path $ProfileDir -Force | Out-Null
}

$StarshipInit = 'Invoke-Expression (&starship init powershell)'
if (-not (Test-Path $PROFILE) -or -not (Select-String -Path $PROFILE -Pattern "starship init" -Quiet)) {
    Backup-IfExists -Path $PROFILE
    Add-Content -Path $PROFILE -Value "`n# Starship prompt`n$StarshipInit"
    Write-Success "Added Starship init to PowerShell profile"
} else {
    Write-Success "Starship init already in PowerShell profile"
}

Write-Host ""
Write-Success "Installation complete!"
if (Test-Path $BackupDir) {
    Write-Host ""
    Write-Warning "Existing configs backed up to: $BackupDir\"
}
Write-Host ""
