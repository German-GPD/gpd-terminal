# GERMAN-GPD TERMINAL | Unified edition 0.2.0 | Zsh
GPD_TERMINAL_VERSION="0.2.0"
_gpd_line(){ printf "  %-18s %s\n" "$1" "$2"; }
_gpd_section(){ print -P "\n%F{green}  [$1]%f"; }
_gpd_has(){ (( $+commands[$1] )); }
gpd_fetch(){
 local os cpu gpu mem up ip pair label bin ver
 os="$(. /etc/os-release 2>/dev/null;print -r -- ${PRETTY_NAME:-$(uname -s)})"
 cpu="$(grep -m1 'model name' /proc/cpuinfo 2>/dev/null|cut -d: -f2-|sed 's/^ *//')"
 gpu="$(lspci 2>/dev/null|grep -Ei 'vga|3d|display'|head -n1|cut -d: -f3-|sed 's/^ *//')"
 mem="$(free -h 2>/dev/null|awk '/Mem:/ {print $3 " used / " $2 " total"}')";up="$(uptime -p 2>/dev/null|sed 's/^up //')";ip="$(hostname -I 2>/dev/null|awk '{print $1}')"
 [[ -z "$cpu" ]]&&cpu="$(sysctl -n machdep.cpu.brand_string 2>/dev/null)"
 [[ -z "$gpu" ]]&&gpu="$(system_profiler SPDisplaysDataType 2>/dev/null|awk -F': ' '/Chipset Model/{print $2;exit}')"
 [[ -z "$mem" ]]&&mem="$(sysctl -n hw.memsize 2>/dev/null|awk '{printf "%.1f GB",$1/1073741824}')"
 [[ -z "$up" ]]&&up="$(uptime 2>/dev/null|sed 's/.*up  *//;s/,.*//')"
 [[ -z "$ip" ]]&&ip="$(ip route get 1.1.1.1 2>/dev/null|awk '{for(i=1;i<=NF;i++)if($i=="src"){print $(i+1);exit}}')";[[ -z "$ip" ]]&&ip="$(ipconfig getifaddr en0 2>/dev/null)"
 print;print -P '%F{green}  GGGG   PPPP   DDDD\n  G      P   P  D   D\n  G GGG  PPPP   D   D\n  G  GG  P      D   D\n  GGGG   P      DDDD%f';print;print "  GERMAN-GPD TERMINAL  /  v$GPD_TERMINAL_VERSION";print "  =================================================="
 _gpd_section SYSTEM;_gpd_line "Operating system" "$os";_gpd_line Computer "$(hostname)";_gpd_line User "$(id -un)";_gpd_line Shell "Zsh $ZSH_VERSION";_gpd_line Kernel "$(uname -sr)";_gpd_line Architecture "$(uname -m)";_gpd_line Uptime "$up";_gpd_line "Working path" "$PWD"
 _gpd_section HARDWARE;_gpd_line CPU "${cpu:-Unavailable}";_gpd_line GPU "${gpu:-Unavailable}";_gpd_line Memory "${mem:-Unavailable}"
 _gpd_section STORAGE;df -h . 2>/dev/null|awk 'NR==2{printf "  %-18s %s free / %s total (%s used)\n","Current filesystem",$4,$2,$5}'
 _gpd_section NETWORK;_gpd_line IPv4 "${ip:-Unavailable}";_gpd_line Hostname "$(hostname -f 2>/dev/null||hostname)"
 _gpd_section DEVELOPMENT
 for pair in "Git:git" "Python:python3" "Python:python" "Node.js:node" "npm:npm" "Rust:rustc" "Cargo:cargo" "Go:go" "PHP:php" "Java:java" "Docker:docker" "VS Code:code";do label="${pair%%:*}";bin="${pair#*:}";if _gpd_has "$bin";then ver="$("$bin" --version 2>&1|head -n1)";_gpd_line "$label" "$ver";fi;done
 if _gpd_has git&&git rev-parse --is-inside-work-tree >/dev/null 2>&1;then _gpd_section GIT;_gpd_line Branch "$(git branch --show-current)";if [[ -n "$(git status --porcelain)" ]];then _gpd_line "Working tree" "Changes detected";else _gpd_line "Working tree" Clean;fi;fi
 print "  ==================================================";print "  COMMANDS: fetch | fl | tree | cpu | ram | gpu | disk | net | dev | proc | gstatus | glog";print
}
fetch(){gpd_fetch};fl(){ls -lah "$@"}
tree(){local root="${1:-.}" depth="${2:-3}";if ! [[ "$depth" == <-> ]]||((depth<1));then print "Usage: tree [path] [depth>=1]";return 2;fi;if [[ ! -d "$root" ]];then print "Not a directory: $root";return 1;fi;print "$root";_gpd_tree_walk "$root" "" 0 "$depth"}
_gpd_tree_walk(){local dir="$1" prefix="$2" level="$3" max="$4" path name;((level>=max))&&return;local -a entries;entries=("${(@f)$(find "$dir" -mindepth 1 -maxdepth 1 -print 2>/dev/null|LC_ALL=C sort)}");local i last;for ((i=1;i<=${#entries};i++));do path="$entries[$i]";name="${path##*/}";last=0;((i==${#entries}))&&last=1;if ((last));then print -- "${prefix}└── $name";else print -- "${prefix}├── $name";fi;if [[ -d "$path" && ! -L "$path" ]];then if ((last));then _gpd_tree_walk "$path" "$prefix    " $((level+1)) "$max";else _gpd_tree_walk "$path" "$prefix│   " $((level+1)) "$max";fi;fi;done}
cpu(){grep -m1 'model name' /proc/cpuinfo 2>/dev/null||sysctl -n machdep.cpu.brand_string 2>/dev/null}
ram(){free -h 2>/dev/null||sysctl -n hw.memsize 2>/dev/null}
gpu(){lspci 2>/dev/null|grep -Ei 'vga|3d|display'||system_profiler SPDisplaysDataType 2>/dev/null}
disk(){df -h}
net(){ifconfig 2>/dev/null||ip addr 2>/dev/null}
dev(){for x in git python3 python node npm rustc cargo go php java docker code;do command -v "$x" 2>/dev/null;done}
proc(){if ps aux --sort=-%mem >/dev/null 2>&1;then ps aux --sort=-%mem|head -n 16;else ps aux|head -n 16;fi}
gstatus(){git status --short --branch};glog(){git log -5 --oneline --decorate}
alias gs='git status' gl='git log --oneline -10' gp='git pull' gpush='git push' ..='cd ..'
gpd_fetch
