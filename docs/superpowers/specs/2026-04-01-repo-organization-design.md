# Repo Organization & README Design

**Date:** 2026-04-01
**Goal:** Reorganize the Anthony-Terminal repo by platform, add macOS configs, and write a layered README with install scripts.

## Repo Structure

```
Anthony-Terminal/
├── README.md
├── macos/
│   ├── ghostty/
│   │   └── config
│   ├── zsh/
│   │   ├── .zshrc
│   │   └── .zprofile
│   └── install.sh
├── windows/
│   ├── windows-terminal/
│   │   └── settings.json
│   └── install.ps1
├── shared/
│   └── starship.toml
└── docs/
    └── superpowers/specs/  (unchanged)
```

## Organization Decisions

- **By platform** — mirrors how users think ("I'm on a Mac, what do I need?")
- **`shared/`** for cross-platform configs (Starship works identically on both)
- Each platform gets its own install script
- Existing `docs/` stays untouched

## Install Scripts

### `macos/install.sh`
- Checks prerequisites exist (ghostty, starship, font files)
- Symlinks `shared/starship.toml` → `~/.config/starship.toml`
- Symlinks `macos/ghostty/config` → `~/Library/Application Support/com.mitchellh.ghostty/config`
- Copies `.zshrc` and `.zprofile` with backup of existing files
- Symlinks not used for shell configs (too risky — users often customize these)

### `windows/install.ps1`
- Checks prerequisites exist
- Copies `shared/starship.toml` → `~/.config/starship.toml`
- Copies `windows/windows-terminal/settings.json` → Windows Terminal LocalState path
- Adds Starship init to `$PROFILE` if not present

## README Structure

1. **Header** — project name, one-line description
2. **What's Included** — table of tools, configs, purpose
3. **Quick Start** — clone + run install script (power users)
4. **Prerequisites** — expandable install instructions per tool
5. **Manual Installation** — per-platform with file paths and copy commands
6. **Customization** — how to tweak colors, modules, font size
7. **License** — MIT

## Design Principles

- **Layered docs** — quick-start for power users, expandable details for beginners
- **Symlinks on macOS** — `git pull` updates configs automatically (except shell files)
- **Copies on Windows** — symlinks less idiomatic on Windows
- **Backup before overwrite** — install scripts back up existing configs
- **No shell framework** — pure zsh + Starship, no Oh My Zsh bloat
