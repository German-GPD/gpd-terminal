#!/bin/sh
# GERMAN-GPD TERMINAL 4.3 | Shared POSIX dashboard core
GPD_TERMINAL_VERSION=4.3
R='\033[0m'; B='\033[38;5;75m'; C='\033[38;5;80m'; G='\033[38;5;42m'; Y='\033[38;5;220m'; M='\033[38;5;177m'; D='\033[38;5;245m'; W='\033[38;5;255m'
line(){ printf "  %b◆%b %b%-18s%b %s\n" "$C" "$R" "$D" "$1" "$R" "$2"; }
section(){ printf "\n  %b%s%b\n  %b──────────────────────────────────────────────────────────────%b\n" "$2" "$1" "$R" "$D" "$R"; }
has(){ command -v "$1" >/dev/null 2>&1; }
os_name(){ if [ -r /etc/os-release ]; then . /etc/os-release; if [ -n "$PRETTY_NAME" ]; then printf '%s' "$PRETTY_NAME"; else printf '%s' "$NAME"; fi; elif [ "$(uname -s)" = Darwin ]; then printf 'macOS %s' "$(sw_vers -productVersion 2>/dev/null)"; else uname -s; fi; }
cpu_name(){ if [ "$(uname -s)" = Darwin ]; then sysctl -n machdep.cpu.brand_string 2>/dev/null; elif [ -r /proc/cpuinfo ]; then awk -F: '/model name|Hardware/ {gsub(/^[ \t]+/,"",$2);print $2;exit}' /proc/cpuinfo; else sysctl -n hw.model 2>/dev/null; fi; }
gpu_name(){ if [ "$(uname -s)" = Darwin ]; then system_profiler SPDisplaysDataType 2>/dev/null|awk -F': ' '/Chipset Model/{print $2;exit}'; elif has lspci; then lspci 2>/dev/null|awk 'BEGIN{IGNORECASE=1}/vga|3d controller|display controller/{sub(/^.*: /,"");print;exit}'; fi; }
memory_info(){ if [ "$(uname -s)" = Darwin ]; then sysctl -n hw.memsize 2>/dev/null|awk '{printf "%.2f GB total",$1/1073741824}'; elif has free; then free -h 2>/dev/null|awk '/^Mem:/{printf "%s used / %s total · %s available",$3,$2,$7}'; elif [ -r /proc/meminfo ]; then awk '/MemTotal:/{t=$2}/MemAvailable:/{a=$2}END{if(t)printf "%.2f GB total · %.2f GB available",t/1048576,a/1048576}' /proc/meminfo; fi; }
ip_info(){ if [ "$(uname -s)" = Darwin ]; then ipconfig getifaddr en0 2>/dev/null; elif has ip; then ip route get 1.1.1.1 2>/dev/null|awk '{for(i=1;i<=NF;i++)if($i=="src"){print $(i+1);exit}}'; elif has hostname; then hostname -I 2>/dev/null|awk '{print $1}'; fi; }
tools(){
 section "LANGUAGES & DEVELOPER TOOLS" "$G"
 for pair in "Git|git|--version" "Python|python3|--version" "Python|python|--version" "Node.js|node|--version" "NPM|npm|--version" "PNPM|pnpm|--version" "Bun|bun|--version" "Deno|deno|--version" "TypeScript|tsc|--version" "Java|java|-version" "Java Compiler|javac|-version" ".NET SDK|dotnet|--version" "Go|go|version" "Rust|rustc|--version" "Cargo|cargo|--version" "PHP|php|--version" "Composer|composer|--version" "Ruby|ruby|--version" "Kotlin|kotlinc|-version" "Swift|swift|--version" "Dart|dart|--version" "Flutter|flutter|--version" "Lua|lua|-v" "Perl|perl|-v" "R|Rscript|--version" "C compiler|cc|--version" "GCC|gcc|--version" "Clang|clang|--version" "CMake|cmake|--version" "Maven|mvn|--version" "Gradle|gradle|--version" "Vite|vite|--version" "Docker|docker|--version" "Podman|podman|--version" "Kubernetes|kubectl|version --client" "Terraform|terraform|--version" "AWS CLI|aws|--version" "Azure CLI|az|--version" "PostgreSQL|psql|--version" "SQLite|sqlite3|--version" "MySQL|mysql|--version" "ADB|adb|version" "FFmpeg|ffmpeg|-version" "VS Code CLI|code|--version" "GitHub CLI|gh|--version" "OpenSSL|openssl|version" "CURL|curl|--version" "Wget|wget|--version"; do
  label=$(printf '%s' "$pair"|cut -d'|' -f1); bin=$(printf '%s' "$pair"|cut -d'|' -f2); arg=$(printf '%s' "$pair"|cut -d'|' -f3)
  if has "$bin"; then ver=$("$bin" $arg 2>/dev/null|head -n 1); if [ -z "$ver" ]; then ver=available; fi; printf "  %b◆%b %-22s %b●%b %s\n" "$C" "$R" "$label" "$G" "$R" "$ver"; fi
 done
}
git_info(){ if has git && git rev-parse --is-inside-work-tree >/dev/null 2>&1; then section "GIT ENVIRONMENT" "$Y"; line "Git version" "$(git --version 2>/dev/null)"; line "Branch" "$(git branch --show-current 2>/dev/null)"; line "Remote" "$(git remote get-url origin 2>/dev/null)"; if [ -n "$(git status --porcelain 2>/dev/null)" ]; then line "Working tree" "Changes detected"; else line "Working tree" "Clean"; fi; fi; }
gpd_fetch(){
 os=$(os_name); cpu=$(cpu_name); gpu=$(gpu_name); mem=$(memory_info); ip=$(ip_info); up=$(uptime -p 2>/dev/null|sed 's/^up //'); host=$(hostname 2>/dev/null); user=$(id -un 2>/dev/null); shellname=POSIX
 if [ -n "$BASH_VERSION" ]; then shellname="Bash $BASH_VERSION"; elif [ -n "$ZSH_VERSION" ]; then shellname="Zsh $ZSH_VERSION"; fi
 printf '\n%b   ██████╗ ██████╗ ██████╗\n  ██╔════╝ ██╔══██╗██╔══██╗\n  ██║  ███╗██████╔╝██║  ██║\n  ██║   ██║██╔═══╝ ██║  ██║\n  ╚██████╔╝██║     ██████╔╝\n   ╚═════╝ ╚═╝     ╚═════╝%b\n\n' "$B" "$R"
 printf '       G E R M A N - G P D\n       %bTERMINAL ENVIRONMENT%b\n       VERSION %s  |  %s\n' "$C" "$R" "$GPD_TERMINAL_VERSION" "$shellname"
 section "OPERATING SYSTEM" "$B"; line "Computer" "$host"; line "User" "$user"; line "System" "$os"; line "Kernel" "$(uname -sr)"; line "Architecture" "$(uname -m)"; line "Uptime" "$up"; line "Working path" "$PWD"
 section "PROCESSOR" "$Y"; line "Model" "$cpu"; if [ -r /proc/cpuinfo ]; then line "Logical cores" "$(grep -c '^processor' /proc/cpuinfo 2>/dev/null)"; fi; if [ -r /proc/loadavg ]; then line "Load average" "$(cut -d' ' -f1-3 /proc/loadavg)"; fi
 section "MEMORY" "$G"; line "Memory" "$mem"
 if [ -r /proc/meminfo ]; then awk '/MemTotal:/{t=$2}/MemAvailable:/{a=$2}END{if(t){p=(t-a)*100/t;n=int(p/5);printf "  RAM ";for(i=0;i<n;i++)printf "█";for(i=n;i<20;i++)printf "░";printf "  %5.1f%%\n",p}}' /proc/meminfo; fi
 if [ -n "$gpu" ]; then section "GRAPHICS" "$M"; line "GPU" "$gpu"; fi
 section "STORAGE DEVICES" "$C"; df -h . 2>/dev/null|awk 'NR==2{printf "  ◆ %-16s %s free / %s total (%s used)\n","Current volume",$4,$2,$5}'
 section "NETWORK" "$B"; line "IPv4" "$ip"; line "Hostname" "$host"
 tools; git_info
 printf '\n  %b──────────────────────────────────────────────────────────────%b\n  %bFAST COMMANDS%b  fl · fetch · cpu · ram · gpu · disk · net · dev · proc · gstatus · glog\n\n' "$D" "$R" "$C" "$R"
}
fetch(){ gpd_fetch; }; fl(){ gpd_fetch; }; cpu(){ cpu_name; }; ram(){ memory_info; }; gpu(){ gpu_name; }; disk(){ df -h; }; net(){ if has ip; then ip addr; elif has ifconfig; then ifconfig; elif [ "$(uname -s)" = Darwin ]; then networksetup -listallhardwareports; fi; }; dev(){ tools; }; proc(){ ps aux 2>/dev/null|head -n 16; }; gstatus(){ git status --short --branch; }; glog(){ git log -5 --oneline --decorate; }; gs(){ git status; }; gl(){ git log --oneline -10; }; gp(){ git pull; }; gpush(){ git push; }
if [ "$1" = "--run" ]; then shift; if [ "$1" = "fetch" ] || [ "$1" = "fl" ]; then gpd_fetch; elif [ "$1" = "cpu" ]; then cpu; elif [ "$1" = "ram" ]; then ram; elif [ "$1" = "gpu" ]; then gpu; elif [ "$1" = "disk" ]; then disk; elif [ "$1" = "net" ]; then net; elif [ "$1" = "dev" ]; then dev; elif [ "$1" = "proc" ]; then proc; elif [ "$1" = "gstatus" ]; then gstatus; elif [ "$1" = "glog" ]; then glog; else printf 'GPD: fl fetch cpu ram gpu disk net dev proc gstatus glog gs gl gp gpush\n'; fi; fi
