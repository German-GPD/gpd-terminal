# Architecture

GPD Terminal is a standalone CLI. Shell integration is intentionally out of scope: the program must not edit PowerShell profiles, Bash/Zsh/Fish startup files, aliases, prompts, or terminal settings.

## Data flow

1. cli parses explicit user-selected sections.
2. collectors gather local system data.
3. Snapshot holds the selected sections.
4. output renders a rich terminal view or JSON.

## Platform strategy

Use sysinfo for portable operating-system, CPU, memory, process, storage and network data. Keep platform-specific collectors isolated behind module boundaries. GPU telemetry is provider-dependent; the first implementation supports the optional NVIDIA nvidia-smi interface and reports when telemetry is unavailable rather than fabricating values.

## Privacy and side effects

- No telemetry.
- No background process.
- No automatic network calls.
- No writes to shell configuration.
- External utilities are invoked only for the feature that needs them (for example, optional nvidia-smi and Git inspection).
