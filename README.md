# Anthony-Terminal

Cross-platform terminal config with Catppuccin Mocha theme, Starship prompt, and JetBrains Mono Nerd Font.

---

## What's Included

| Tool | Platform | Purpose |
|------|----------|---------|
| [Ghostty](https://ghostty.org) | macOS | GPU-accelerated terminal emulator |
| [Windows Terminal](https://github.com/microsoft/terminal) | Windows | Terminal emulator |
| [Starship](https://starship.rs) | Both | Cross-shell prompt with git status, language versions |
| Zsh config | macOS | Shell init (Homebrew, NVM, Starship) |

**Theme:** Catppuccin Mocha across all tools  
**Font:** JetBrains Mono Nerd Font, size 14

---

## Quick Start

**macOS**

```bash
git clone https://github.com/anthonybirone/Anthony-Terminal.git
cd Anthony-Terminal
./macos/install.sh
```

**Windows (PowerShell 7)**

```powershell
git clone https://github.com/anthonybirone/Anthony-Terminal.git
cd Anthony-Terminal
.\windows\install.ps1
```

The scripts check for required prerequisites and back up any existing configs before overwriting.

---

## Prerequisites

<details>
<summary><strong>Ghostty</strong> (macOS only)</summary>

```bash
brew install --cask ghostty
```

Or download from [ghostty.org](https://ghostty.org).
</details>

<details>
<summary><strong>Windows Terminal</strong> (Windows only)</summary>

```powershell
winget install Microsoft.WindowsTerminal
```

Or install from the [Microsoft Store](https://aka.ms/terminal).
</details>

<details>
<summary><strong>Starship</strong> (both platforms)</summary>

macOS:
```bash
brew install starship
```

Windows:
```powershell
winget install Starship.Starship
```
</details>

<details>
<summary><strong>JetBrains Mono Nerd Font</strong> (both platforms)</summary>

macOS:
```bash
brew install --cask font-jetbrains-mono-nerd-font
```

Windows: download from [nerdfonts.com](https://www.nerdfonts.com/font-downloads) and install manually.
</details>

---

## Manual Installation

### macOS

```bash
# Starship prompt config
ln -s "$(pwd)/shared/starship.toml" ~/.config/starship.toml

# Ghostty config
ln -s "$(pwd)/macos/ghostty/config" ~/Library/Application\ Support/com.mitchellh.ghostty/config

# Zsh config
cp macos/zsh/.zshrc ~/.zshrc
cp macos/zsh/.zprofile ~/.zprofile
```

### Windows (PowerShell)

```powershell
# Starship prompt config
Copy-Item shared\starship.toml ~\.config\starship.toml

# Windows Terminal config
Copy-Item windows\windows-terminal\settings.json $env:LOCALAPPDATA\Packages\Microsoft.WindowsTerminal_8wekyb3d8bbwe\LocalState\settings.json

# Add Starship init to PowerShell profile
Add-Content $PROFILE "`nInvoke-Expression (&starship init powershell)"
```

---

## Customization

**Color scheme:** Catppuccin Mocha palette is applied in `shared/starship.toml` (prompt colors) and in each terminal's config file (background, foreground, ANSI colors).

**Font size:** Change `font-size` in `macos/ghostty/config` or the `"fontSize"` field in `windows/windows-terminal/settings.json`.

**Starship modules:** Edit `shared/starship.toml` to enable or disable language detectors, adjust directory truncation, change symbols, etc. Full reference at [starship.rs/config](https://starship.rs/config/).

---

## Repo Structure

```
macos/
  ghostty/config        # Ghostty terminal config
  zsh/.zshrc            # Shell runtime config
  zsh/.zprofile         # Shell login config
  install.sh            # Automated installer
windows/
  windows-terminal/
    settings.json       # Windows Terminal config
  install.ps1           # Automated installer
shared/
  starship.toml         # Cross-platform prompt config
```

---

## License

MIT
