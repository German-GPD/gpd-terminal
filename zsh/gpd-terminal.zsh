# GERMAN-GPD TERMINAL — Zsh edition
GPD_TERMINAL_VERSION="0.1.0"
_gpd_has(){ (( $+commands[$1] ));};_gpd_line(){ printf "  %-13s %s\n" "$1" "$2";}
gpd_fetch(){
 local os cpu mem up pair label bin version
 os="$(. /etc/os-release 2>/dev/null;print -r -- \${PRETTY_NAME:-$(uname -s)})"
 cpu="$(grep -m1 'model name' /proc/cpuinfo 2>/dev/null|cut -d: -f2-|sed 's/^ *//')";[[ -z "$cpu" ]]&&cpu="$(sysctl -n machdep.cpu.brand_string 2>/dev/null)"
 mem="$(free -h 2>/dev/null|awk '/Mem:/ {print $3 " used / " $2}')";up="$(uptime -p 2>/dev/null|sed 's/^up //')"
 print;print -P '%F{green}  GGGG   PPPP   DDDD%f';print -P '%F{green}  GERMAN-GPD TERMINAL%f';print "  SYSTEM ENVIRONMENT / v$GPD_TERMINAL_VERSION";print "  ------------------------------------------------"
 print -P '%F{green}  SYSTEM%f';_gpd_line OS "$os";_gpd_line Host "$(hostname)";_gpd_line Kernel "$(uname -r)";_gpd_line Shell "Zsh $ZSH_VERSION";_gpd_line Uptime "$up"
 print -P '%F{green}  HARDWARE%f';_gpd_line CPU "\${cpu:-unavailable}";_gpd_line Memory "\${mem:-unavailable}"
 print -P '%F{green}  STORAGE%f';_gpd_has df&&df -h .|awk 'NR==2 {printf "  %-13s %s free / %s total\n","Current disk",$4,$2}'
 print -P '%F{green}  TOOLCHAIN%f'
 for pair in "Git:git" "Python:python3" "Node.js:node" "npm:npm" "Rust:rustc" "Go:go" "PHP:php" "Java:java" "Docker:docker";do label="\${pair%%:*}";bin="\${pair#*:}";if _gpd_has "$bin";then version="$("$bin" --version 2>&1|head -n1)";_gpd_line "$label" "$version";fi;done
 if _gpd_has git&&git rev-parse --is-inside-work-tree >/dev/null 2>&1;then print -P '%F{green}  GIT%f';_gpd_line Branch "$(git branch --show-current)";[[ -n "$(git status --porcelain)" ]]&&_gpd_line Tree "Changes pending"||_gpd_line Tree Clean;fi
 print "  ------------------------------------------------";print "  $PWD";print "  fetch  fl  ..  gstatus  glog";print
}
fetch(){gpd_fetch};fl(){ls -lah "\${@:-.}"};gstatus(){git status --short --branch};glog(){git log -5 --oneline --decorate}
alias ..='cd ..' gs='git status' gl='git log --oneline -10' gp='git pull' gpush='git push'
gpd_fetch
