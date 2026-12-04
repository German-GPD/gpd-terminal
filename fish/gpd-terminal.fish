# GERMAN-GPD TERMINAL 4.3 | Fish
set -g GPD_TERMINAL_VERSION "4.3"
set -g GPD_CORE "$HOME/.config/gpd-terminal/core/gpd-terminal.sh"
function _gpd_run
    if test -r "$GPD_CORE"; and type -q bash
        bash "$GPD_CORE" --run $argv
    else
        echo "GPD Terminal needs Bash and ~/.config/gpd-terminal/core/gpd-terminal.sh"
    end
end
function gpd_fetch; _gpd_run fetch; end
function fetch; _gpd_run fetch; end
function fl; _gpd_run fl; end
function cpu; _gpd_run cpu; end
function ram; _gpd_run ram; end
function gpu; _gpd_run gpu; end
function disk; _gpd_run disk; end
function net; _gpd_run net; end
function dev; _gpd_run dev; end
function proc; _gpd_run proc; end
function gstatus; _gpd_run gstatus; end
function glog; _gpd_run glog; end
function gs; git status; end
function gl; git log --oneline -10; end
function gp; git pull; end
function gpush; git push; end
function ..; cd ..; end
gpd_fetch
