# GPD Terminal

A cross-platform system information CLI by German-GPD.

GPD Terminal is being rebuilt as a standalone Rust application for Windows and Linux. It does not replace your shell, modify your prompt, install startup hooks, or run background services.

## Current development status

The Rust CLI foundation is under active development on the feature/rust-core branch. Existing PowerShell, Bash, Zsh, Fish and CMD scripts are retained as legacy implementations while the new application is built and validated.

## Build from source

Requirements: Rust stable toolchain.

~~~bash
cargo build --release
~~~

The executable is created at target/release/gpd-info (Linux) or target/release/gpd-info.exe (Windows).

## Usage

~~~bash
gpd-info
gpd-info --cpu
gpd-info --gpu
gpd-info --memory
gpd-info --storage
gpd-info --network
gpd-info --software
gpd-info --git
gpd-info --processes
gpd-info --json
~~~

Run gpd-info --help for the complete command reference.

## Design principles

- Windows and Linux support.
- Collect information only after an explicit command.
- No telemetry and no automatic network requests.
- No shell profile or prompt modifications.
- Optional JSON output for scripts and integrations.

## Packaging

Native Windows and Linux packages are planned after the CLI core and platform collectors are validated. No package is published yet.

## License

MIT. See LICENSE.
