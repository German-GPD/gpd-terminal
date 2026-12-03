# GERMAN-GPD TERMINAL

**A cross-shell terminal environment by German-GPD.**

A compact, Fastfetch-inspired startup dashboard and productivity layer for PowerShell, Command Prompt, Bash, Zsh and Fish. It displays live machine information, detects developer tools, adds Git shortcuts and keeps a consistent visual identity across shells.

> Current release: **0.1.0 — initial cross-shell edition**  
> Platform support varies by shell and operating system. See the compatibility table below.

![GERMAN-GPD TERMINAL](https://img.shields.io/badge/GERMAN--GPD-TERMINAL-7CFF6B?style=for-the-badge&labelColor=080D0A)

## Features

- Live system summary: operating system, kernel, host, uptime, CPU, memory and storage where supported.
- Developer environment detection: Git, Python, Node.js, npm, Java, .NET, Rust, Go, PHP and common editors.
- Git status and quick commands.
- Consistent green terminal identity with ANSI colors and a compact GPD banner.
- Shell-native implementations: no Node.js, Python or third-party prompt framework required.
- Startup dashboard on shell launch; remove the final dashboard call to disable it. Scripts do not install software.

## Shell editions

| Shell | File | Platforms | Status |
|---|---|---|---|
| PowerShell | `powershell/gpd-terminal.ps1` | Windows, PowerShell 7+ on Linux/macOS | Core edition |
| Command Prompt | `cmd/gpd-terminal.cmd` | Windows CMD | Basic edition |
| Bash | `bash/gpd-terminal.bash` | Linux, macOS, WSL, Git Bash (partial) | Core edition |
| Zsh | `zsh/gpd-terminal.zsh` | Linux, macOS | Core edition |
| Fish | `fish/gpd-terminal.fish` | Linux, macOS | Core edition |

Some hardware fields depend on platform utilities and permissions. Missing values are skipped rather than treated as errors.

## Quick start

### PowerShell

Open your profile:

```powershell
if (!(Test-Path $PROFILE)) { New-Item -ItemType File -Path $PROFILE -Force | Out-Null }
notepad $PROFILE
```

Add this line, adjusting the path to where you cloned the repository:

```powershell
. "$HOME\gpd-terminal\powershell\gpd-terminal.ps1"
```

Reload:

```powershell
. $PROFILE
```

### CMD

Run the script directly:

```bat
call path\to\gpd-terminal\cmd\gpd-terminal.cmd
```

To load it automatically, create a CMD AutoRun entry only if you want that behavior:

```bat
reg add "HKCU\Software\Microsoft\Command Processor" /v AutoRun /t REG_SZ /d "call path\to\gpd-terminal\cmd\gpd-terminal.cmd" /f
```

Remove the AutoRun entry with:

```bat
reg delete "HKCU\Software\Microsoft\Command Processor" /v AutoRun /f
```

### Bash

Add to `~/.bashrc`:

```bash
source "$HOME/gpd-terminal/bash/gpd-terminal.bash"
```

### Zsh

Add to `~/.zshrc`:

```zsh
source "$HOME/gpd-terminal/zsh/gpd-terminal.zsh"
```

### Fish

Add to `~/.config/fish/config.fish`:

```fish
source "$HOME/gpd-terminal/fish/gpd-terminal.fish"
```

## Commands

| Command | Description |
|---|---|
| `fetch` | Print the system dashboard again (PowerShell, Bash, Zsh, Fish) |
| `fl` | List files (PowerShell, Bash, Zsh, Fish) |
| `gstatus` | Show Git status (PowerShell, Bash, Zsh, Fish) |
| `glog` | Show recent Git commits (PowerShell, Bash, Zsh, Fish) |
| `..` | Move to the parent directory (PowerShell, Bash, Zsh, Fish) |

PowerShell additionally provides `cpu`, `ram`, `gpu`, `disk`, `net`, `dev` and `proc` helper commands when the relevant system interfaces are available. CMD is a basic startup dashboard; it does not currently define persistent command aliases.

## Configuration

The scripts are intentionally readable. You can disable the startup dashboard by commenting out the final dashboard call in the script. Tool lists and output colors can be edited directly in each shell edition.

The Bash/Zsh/Fish editions use ANSI color sequences. If your terminal does not support ANSI colors, disable color in the relevant script.

## Design principles

- **Live, not hard-coded:** hardware, OS, paths and versions are queried at runtime.
- **Shell-native:** each edition uses the target shell's own syntax and common built-ins.
- **Safe by default:** no administrator permissions, telemetry, network requests, package installation or destructive commands.
- **Readable:** scripts are plain text and can be inspected before sourcing.

## Documentation

- [Installation guide](docs/INSTALLATION.md)
- [Configuration](docs/CONFIGURATION.md)
- [Command reference](docs/COMMANDS.md)
- [Contributing](CONTRIBUTING.md)

## Compatibility notes

The PowerShell edition targets Windows PowerShell 5.1 first and also supports PowerShell 7 where practical. The CMD edition is deliberately lightweight because CMD has limited native system-inspection capabilities. Bash, Zsh and Fish use common Unix utilities and degrade gracefully when optional commands such as `uptime`, `free`, `lscpu`, `df` or `uname` are unavailable.

## License

Released under the **MIT License**. See [LICENSE](LICENSE).

---

Made with care by **German-GPD**.
