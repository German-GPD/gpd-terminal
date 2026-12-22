# GPD Terminal

A cross-platform CLI toolkit by German-GPD, written in Rust.

GPD Terminal provides system diagnostics and a unified interface to native package managers. It does not replace your shell, modify your prompt, install startup hooks, or run background services.

## Current development status

The Rust CLI is under active development on the `feature/rust-core` branch. Existing PowerShell, Bash, Zsh, Fish and CMD scripts are retained as legacy implementations.

## Build from source

Requirements: Rust stable toolchain.

~~~bash
cargo build --release
~~~

Executables:
- `target/release/gpd` — unified command interface.
- `target/release/gpd-info` — information-only compatibility command.

## Commands

~~~bash
gpd
gpd info --cpu
gpd info --gpu
gpd info --json
gpd packages
gpd search firefox
gpd install firefox
gpd remove firefox
gpd list
gpd update
gpd upgrade
~~~

The same `gpd` commands work from PowerShell, CMD, Bash, Zsh and Fish. GPD does not need shell-specific profile integration.

## Native package managers

GPD detects the operating system and an available native package manager:
- Fedora / RHEL family: DNF (and YUM fallback)
- Debian / Ubuntu family: APT
- Arch family: Pacman
- openSUSE: Zypper
- Alpine: APK
- Windows: WinGet, Chocolatey, Scoop
- macOS: Homebrew

GPD forwards package operations to the native manager. The native manager remains responsible for dependency resolution, prompts, licenses and permissions. GPD does not silently elevate privileges or auto-accept package agreements. On Linux, if administrator access is required, rerun the displayed command with `sudo`.

## Design principles

- Windows and Linux are primary targets; macOS package-manager detection is included as an additional path.
- Local collection only after an explicit command.
- No telemetry, background services, or automatic network requests.
- No shell profile or prompt modifications.
- Package-manager network access occurs only when the user explicitly runs a package command.
- Package arguments are passed directly to the native executable, not through a shell.

## Install on Windows

Run this in PowerShell (the installer downloads the latest published Windows release and adds its install directory to the user PATH):

~~~powershell
irm https://raw.githubusercontent.com/German-GPD/gpd-terminal/feature/rust-core/install.ps1 | iex
~~~

Then open a new terminal and run `gpd --help`.

## Packaging

Tagged releases (`v*`) are built for Windows x86_64 and Linux x86_64 by GitHub Actions and published with SHA-256 checksums. Native `.msi`, `.deb` and `.rpm` packages are still planned.

## License

MIT. See LICENSE.
