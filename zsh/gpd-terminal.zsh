# GERMAN-GPD TERMINAL 4.3 | Zsh
_GPD_CORE="$HOME/.config/gpd-terminal/core/gpd-terminal.sh"
if [[ -r "$_GPD_CORE" ]]; then source "$_GPD_CORE"; else print -u2 "GPD core missing: $_GPD_CORE"; fi
unset _GPD_CORE
alias ..='cd ..'
gpd_fetch
