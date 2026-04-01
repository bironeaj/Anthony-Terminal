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
    mkdir -p "$(dirname "$dest")"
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

if ! ls ~/Library/Fonts/JetBrainsMonoNerdFont* &>/dev/null; then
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
