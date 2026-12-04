# GERMAN-GPD TERMINAL 4.3 | Bash
_GPD_CORE="$HOME/.config/gpd-terminal/core/gpd-terminal.sh"
if [ -r "$_GPD_CORE" ]; then . "$_GPD_CORE"; else printf 'GPD core missing: %s\n' "$_GPD_CORE" >&2; fi
unset _GPD_CORE
alias ..='cd ..'
gpd_fetch
