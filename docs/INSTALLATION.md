# Installation

Clone the repository into a stable location:

    git clone https://github.com/German-GPD/gpd-terminal.git "$HOME/gpd-terminal"

## PowerShell (Windows PowerShell 5.1 / PowerShell 7)

Check the profile path with $PROFILE. Create and open it:

    if (!(Test-Path $PROFILE)) { New-Item -ItemType File -Path $PROFILE -Force | Out-Null }
    notepad $PROFILE

Add this line:

    . "$HOME\gpd-terminal\powershell\gpd-terminal.ps1"

Reload with . $PROFILE. Remove the line to uninstall.

## Command Prompt

Run the dashboard:

    call "%USERPROFILE%\gpd-terminal\cmd\gpd-terminal.cmd"

Optional automatic startup can be configured with the CMD AutoRun registry value. This affects every CMD window for your user. To remove it:

    reg delete "HKCU\Software\Microsoft\Command Processor" /v AutoRun /f

## Bash

Add to ~/.bashrc:

    source "$HOME/gpd-terminal/bash/gpd-terminal.bash"

Reload with source ~/.bashrc.

## Zsh

Add to ~/.zshrc:

    source "$HOME/gpd-terminal/zsh/gpd-terminal.zsh"

Reload with source ~/.zshrc.

## Fish

Add to ~/.config/fish/config.fish:

    source "$HOME/gpd-terminal/fish/gpd-terminal.fish"

Reload with source ~/.config/fish/config.fish.

## VS Code integrated terminal

VS Code starts the shell selected in its terminal profile. Install only the matching edition in that shell's profile file. Do not source PowerShell syntax from Bash or vice versa.

## Uninstall

Remove the matching source or dot-source line from your shell profile. If you enabled CMD AutoRun, remove the registry value with the command above. The project does not install background services.
