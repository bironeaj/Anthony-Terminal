# Terminal Setup Design — Cross-Platform for Claude Code

**Date:** 2026-03-20
**Goal:** Consistent terminal experience across macOS and Windows, optimized for Claude Code usage.

## Platform Strategy

| Platform | Terminal Emulator | Shell | Tabs/Splits |
|---|---|---|---|
| macOS | Ghostty | zsh | Native (Cmd+T) |
| Windows | Windows Terminal | pwsh 7 | Native (Ctrl+Shift+T) |

**Aligned across both:**
- Color scheme: Catppuccin Mocha
- Font: JetBrains Mono Nerd Font, size 14
- Prompt: Starship (single `starship.toml` shared config)

## 1. Ghostty Config (macOS)

**File:** `~/Library/Application Support/com.mitchellh.ghostty/config`

Settings:
- `theme = Catppuccin Mocha`
- `font-family = JetBrainsMono Nerd Font`
- `font-size = 14`
- `window-padding-x = 8`
- `window-padding-y = 4`
- `macos-titlebar-style = hidden` (borderless, maximizes screen space)
- `mouse-hide-while-typing = true`
- `macos-option-as-alt = true` (critical for Claude Code keybindings)

Note: `scrollback-limit` and `copy-on-select` are left at defaults (10M and true respectively — already good).

Keybindings: use Ghostty defaults (Cmd+T, Cmd+W, Cmd+C/V, Cmd+N).

## 2. Windows Terminal settings.json

**File:** `%LOCALAPPDATA%\Packages\Microsoft.WindowsTerminal_8wekyb3d8bbwe\LocalState\settings.json`

Contents:
- Catppuccin Mocha as custom color scheme
- Default profile set to pwsh 7
- Font: JetBrains Mono Nerd Font, size 14
- Padding: 8px
- Scrollback: 10,000 lines
- Default keybindings (Ctrl+Shift+T, Ctrl+Shift+W, Ctrl+Shift+C/V)

## 3. Starship Prompt

**File:** `~/.config/starship.toml` (same path on both platforms)

Modules enabled:
- **directory** — truncated to 3 levels, repo root detection
- **git_branch** + **git_status** — branch name, dirty/clean, ahead/behind
- **nodejs**, **python**, **rust** — auto-detected project language versions
- **cmd_duration** — show elapsed time for commands > 2s
- **character** — `❯` prompt, green on success, red on failure

Modules disabled: username, hostname, package

Style: Catppuccin Mocha accent colors.

Shell integration:
- macOS `~/.zshrc`: `eval "$(starship init zsh)"`
- Windows pwsh `$PROFILE`: `Invoke-Expression (&starship init powershell)`

## 4. Cleanup

- Delete `~/.config/alacritty/` (alacritty.toml, platform.toml, platform-windows-reference.toml)
- Delete `theme-preview.html` from project directory

## Out of Scope

- Shell aliases and environment variables
- tmux / terminal multiplexer
- Font installation (prerequisite: user installs JetBrains Mono Nerd Font on both machines)
- Starship installation (prerequisite: user installs Starship on both machines)

## Implementation Order

1. Write Ghostty config
2. Write Windows Terminal settings.json (output to project dir for user to copy)
3. Write starship.toml
4. Provide shell init snippets for zsh and pwsh
5. Remove Alacritty config directory
6. Remove theme-preview.html
