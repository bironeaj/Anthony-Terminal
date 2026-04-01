# Repo Organization & README Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Reorganize the Anthony-Terminal repo by platform, add macOS configs from the local system, write install scripts, and create a layered README.

**Architecture:** Platform-first directory structure (`macos/`, `windows/`, `shared/`) with install scripts per platform and a single README at root. Configs are copied from their live locations on this Mac.

**Tech Stack:** Bash (macOS install), PowerShell (Windows install), Markdown (README)

---

## File Map

| Action | Path | Purpose |
|--------|------|---------|
| Create | `macos/ghostty/config` | Ghostty terminal config |
| Create | `macos/zsh/.zshrc` | Zsh runtime config |
| Create | `macos/zsh/.zprofile` | Zsh login config |
| Create | `macos/install.sh` | macOS install script |
| Create | `windows/windows-terminal/settings.json` | Windows Terminal config |
| Create | `windows/install.ps1` | Windows install script |
| Create | `shared/starship.toml` | Cross-platform Starship prompt |
| Create | `README.md` | Project documentation |
| Delete | `windows-terminal-settings.json` | Moved to `windows/windows-terminal/` |

---

### Task 1: Create directory structure and move configs

**Files:**
- Create: `macos/ghostty/config`
- Create: `macos/zsh/.zshrc`
- Create: `macos/zsh/.zprofile`
- Create: `shared/starship.toml`
- Move: `windows-terminal-settings.json` → `windows/windows-terminal/settings.json`

- [ ] **Step 1: Create macOS directories and copy Ghostty config**

```bash
mkdir -p macos/ghostty
```

Write `macos/ghostty/config` with the contents of `~/Library/Application Support/com.mitchellh.ghostty/config`:

```
# Ghostty — optimized for Claude Code
# Reload: Cmd+Shift+,

# Theme & Font
theme = Catppuccin Mocha
font-family = JetBrainsMono Nerd Font
font-size = 14

# Window
window-padding-x = 8
window-padding-y = 4
macos-titlebar-style = tabs

# Behavior
mouse-hide-while-typing = true
macos-option-as-alt = true
```

- [ ] **Step 2: Copy zsh configs**

```bash
mkdir -p macos/zsh
```

Write `macos/zsh/.zshrc`:

```bash
export PATH="$HOME/.local/bin:$PATH"

# Starship prompt
eval "$(starship init zsh)"
```

Write `macos/zsh/.zprofile`:

```bash
eval "$(/opt/homebrew/bin/brew shellenv)"

export NVM_DIR="$HOME/.nvm"
[ -s "$NVM_DIR/nvm.sh" ] && \. "$NVM_DIR/nvm.sh"  # This loads nvm
[ -s "$NVM_DIR/bash_completion" ] && \. "$NVM_DIR/bash_completion"  # This loads nvm bash_completion
```

- [ ] **Step 3: Create shared directory and copy Starship config**

```bash
mkdir -p shared
```

Write `shared/starship.toml` with the contents of `~/.config/starship.toml` (the full 60-line config).

- [ ] **Step 4: Move Windows Terminal config**

```bash
mkdir -p windows/windows-terminal
mv windows-terminal-settings.json windows/windows-terminal/settings.json
```

- [ ] **Step 5: Verify structure**

```bash
find . -not -path './.git/*' -not -path './docs/*' -not -name '.gitignore' | sort
```

Expected output should show the new directory tree.

- [ ] **Step 6: Commit**

```bash
git add macos/ shared/ windows/ && git rm windows-terminal-settings.json
git commit -m "refactor: reorganize configs by platform

Move Windows Terminal config into windows/ directory.
Add macOS configs (Ghostty, zsh) and shared Starship config."
```

---

### Task 2: Write macOS install script

**Files:**
- Create: `macos/install.sh`

- [ ] **Step 1: Write `macos/install.sh`**

The script should:
1. Resolve its own directory to find repo root (so it works when called from anywhere)
2. Check prerequisites: `ghostty`, `starship`, JetBrains Mono Nerd Font files in `~/Library/Fonts/`
3. Symlink `shared/starship.toml` → `~/.config/starship.toml` (create `~/.config` if needed, backup existing)
4. Symlink `macos/ghostty/config` → `~/Library/Application Support/com.mitchellh.ghostty/config` (create dir if needed, backup existing)
5. For `.zshrc` and `.zprofile`: backup existing, then copy (not symlink — users customize these)
6. Print summary of what was done

```bash
#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_DIR="$(cd "$SCRIPT_DIR/.." && pwd)"

GREEN='\033[0;32m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
NC='\033[0m'

info()  { echo -e "${GREEN}[✓]${NC} $1"; }
warn()  { echo -e "${YELLOW}[!]${NC} $1"; }
error() { echo -e "${RED}[✗]${NC} $1"; }

BACKUP_DIR="$HOME/.terminal-backup/$(date +%Y%m%d-%H%M%S)"

backup_if_exists() {
    local target="$1"
    if [ -e "$target" ] || [ -L "$target" ]; then
        mkdir -p "$BACKUP_DIR"
        cp -RP "$target" "$BACKUP_DIR/$(basename "$target")"
        warn "Backed up $(basename "$target") to $BACKUP_DIR/"
    fi
}

symlink() {
    local src="$1" dest="$2"
    backup_if_exists "$dest"
    mkdir -p "$(dirname "$dest")"
    rm -f "$dest"
    ln -s "$src" "$dest"
    info "Symlinked $(basename "$dest")"
}

copy_file() {
    local src="$1" dest="$2"
    backup_if_exists "$dest"
    cp "$src" "$dest"
    info "Copied $(basename "$dest")"
}

echo ""
echo "Anthony-Terminal — macOS Installer"
echo "==================================="
echo ""

# --- Prerequisites ---
MISSING=0

if ! command -v ghostty &>/dev/null && [ ! -d "/Applications/Ghostty.app" ]; then
    error "Ghostty not found. Install from https://ghostty.org"
    MISSING=1
fi

if ! command -v starship &>/dev/null; then
    error "Starship not found. Install: brew install starship"
    MISSING=1
fi

if ! ls ~/Library/Fonts/JetBrainsMonoNerdFont* &>/dev/null 2>&1; then
    error "JetBrains Mono Nerd Font not found. Install: brew install --cask font-jetbrains-mono-nerd-font"
    MISSING=1
fi

if [ "$MISSING" -eq 1 ]; then
    echo ""
    error "Install missing prerequisites and re-run."
    exit 1
fi

info "All prerequisites found"
echo ""

# --- Install ---
GHOSTTY_DIR="$HOME/Library/Application Support/com.mitchellh.ghostty"
symlink "$REPO_DIR/shared/starship.toml" "$HOME/.config/starship.toml"
symlink "$SCRIPT_DIR/ghostty/config" "$GHOSTTY_DIR/config"
copy_file "$SCRIPT_DIR/zsh/.zshrc" "$HOME/.zshrc"
copy_file "$SCRIPT_DIR/zsh/.zprofile" "$HOME/.zprofile"

echo ""
info "Installation complete!"
if [ -d "$BACKUP_DIR" ]; then
    echo ""
    warn "Existing configs backed up to: $BACKUP_DIR"
fi
echo ""
```

- [ ] **Step 2: Make executable**

```bash
chmod +x macos/install.sh
```

- [ ] **Step 3: Commit**

```bash
git add macos/install.sh
git commit -m "feat: add macOS install script

Symlinks Ghostty and Starship configs, copies zsh configs with backup."
```

---

### Task 3: Write Windows install script

**Files:**
- Create: `windows/install.ps1`

- [ ] **Step 1: Write `windows/install.ps1`**

The script should:
1. Resolve repo root from script location
2. Check prerequisites: Windows Terminal, Starship, JetBrains Mono Nerd Font
3. Copy `shared/starship.toml` → `~/.config/starship.toml` (backup existing)
4. Copy `windows/windows-terminal/settings.json` → Windows Terminal LocalState (backup existing)
5. Add Starship init to PowerShell `$PROFILE` if not present
6. Print summary

```powershell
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
```

- [ ] **Step 2: Commit**

```bash
git add windows/install.ps1
git commit -m "feat: add Windows install script

Copies Windows Terminal and Starship configs, updates PowerShell profile."
```

---

### Task 4: Write README.md

**Files:**
- Create: `README.md`

- [ ] **Step 1: Write `README.md`**

The README should follow the structure from the design spec:

1. **Header** — "Anthony-Terminal" with one-line description: cross-platform terminal config with Catppuccin Mocha, Starship prompt, and JetBrains Mono Nerd Font
2. **What's Included** — markdown table:
   | Tool | Platform | Purpose |
   | Ghostty | macOS | Terminal emulator |
   | Windows Terminal | Windows | Terminal emulator |
   | Starship | Both | Cross-shell prompt |
   | Zsh config | macOS | Shell init + Homebrew/NVM |
3. **Quick Start** — two code blocks (macOS and Windows) showing clone + install script
4. **Prerequisites** — each tool in a `<details>` expandable block with install commands:
   - Ghostty: `brew install --cask ghostty` or download from ghostty.org
   - Windows Terminal: Microsoft Store or `winget install Microsoft.WindowsTerminal`
   - Starship: `brew install starship` / `winget install Starship.Starship`
   - JetBrains Mono Nerd Font: `brew install --cask font-jetbrains-mono-nerd-font` / nerdfonts.com download
5. **Manual Installation** — two subsections (macOS, Windows) with exact file paths and `cp`/`ln -s` commands
6. **Customization** — brief notes: color scheme lives in starship.toml and terminal configs, font size in Ghostty config / Windows Terminal settings.json, Starship modules in starship.toml
7. **License** — MIT

Full content provided in implementation — no placeholders.

- [ ] **Step 2: Commit**

```bash
git add README.md
git commit -m "docs: add layered README with install instructions

Quick-start for power users, expandable details for beginners."
```

---

### Task 5: Update .gitignore and final cleanup

**Files:**
- Modify: `.gitignore`

- [ ] **Step 1: Add docs backup dir to .gitignore**

The `.gitignore` currently only has `.claude/settings.local.json`. Add `docs/superpowers/plans/` and `docs/superpowers/specs/` only if the user wants to keep those out of version control. Since the existing spec is already committed, leave those in. No changes needed to `.gitignore`.

- [ ] **Step 2: Verify final structure**

```bash
find . -not -path './.git/*' | sort
```

Expected:
```
.
./.gitignore
./README.md
./docs
./docs/superpowers
./docs/superpowers/specs
./docs/superpowers/specs/2026-03-20-terminal-setup-design.md
./docs/superpowers/specs/2026-04-01-repo-organization-design.md
./macos
./macos/ghostty
./macos/ghostty/config
./macos/install.sh
./macos/zsh
./macos/zsh/.zprofile
./macos/zsh/.zshrc
./shared
./shared/starship.toml
./windows
./windows/install.ps1
./windows/windows-terminal
./windows/windows-terminal/settings.json
```

- [ ] **Step 3: Commit if any remaining changes**

```bash
git status
# If clean, nothing to do. If changes remain:
git add -A && git commit -m "chore: final cleanup"
```
