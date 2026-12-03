# Configuration

Each edition is a standalone plain-text script. Open the file for your shell and edit its configuration values near the top.

## General options

- Startup dashboard: remove or comment out the final gpd_fetch or Show-GPDTerminal call to keep commands without showing the dashboard at startup.
- Version label: update GPD_TERMINAL_VERSION when preparing a release.
- Colors: PowerShell uses console color names; Bash uses ANSI escape sequences; Zsh and Fish use native color support.
- Tool detection: edit the tool list in the relevant script. A tool is shown only when its executable is found.

## Safety and privacy

Scripts query local system information and print it. They do not transmit it, use telemetry, install packages or change security settings. The optional CMD AutoRun registry command is user-initiated and documented separately.

## Platform limitations

Some information is platform-specific. Windows hardware details are queried through CIM in PowerShell. Unix editions rely on common utilities and may omit CPU or memory details on macOS or minimal Linux installations. Missing commands should not prevent the rest of the dashboard from rendering.
