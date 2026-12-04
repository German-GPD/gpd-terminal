# GERMAN-GPD TERMINAL | Unified edition 0.2.0 | Fish
set -g GPD_TERMINAL_VERSION "0.2.0"
function _gpd_line
 printf "  %-18s %s\n" $argv[1] $argv[2]
end
function _gpd_section
 set_color green; echo; echo "  [$argv[1]]"; set_color normal
end
function gpd_fetch
 set os (string match -r '^PRETTY_NAME=.*' </etc/os-release 2>/dev/null|string replace -r '^PRETTY_NAME="?([^"]*)"?$' '$1')
 test -z "$os"; and set os (uname -s)
 set cpu (grep -m1 'model name' /proc/cpuinfo 2>/dev/null|cut -d: -f2-|string trim)
 set gpu (lspci 2>/dev/null|grep -Ei 'vga|3d|display'|head -n1|cut -d: -f3-|string trim)
 set mem (free -h 2>/dev/null|awk '/Mem:/ {print $3 " used / " $2 " total"}')
 set up (uptime -p 2>/dev/null|sed 's/^up //')
 set ipaddr (hostname -I 2>/dev/null|awk '{print $1}')
 test -z "$cpu"; and set cpu (sysctl -n machdep.cpu.brand_string 2>/dev/null)
 test -z "$gpu"; and set gpu (system_profiler SPDisplaysDataType 2>/dev/null|awk -F': ' '/Chipset Model/{print $2;exit}')
 test -z "$mem"; and set mem (sysctl -n hw.memsize 2>/dev/null|awk '{printf "%.1f GB",$1/1073741824}')
 test -z "$up"; and set up (uptime 2>/dev/null|sed 's/.*up  *//;s/,.*//')
 test -z "$ipaddr"; and set ipaddr (ip route get 1.1.1.1 2>/dev/null|awk '{for(i=1;i<=NF;i++)if($i=="src"){print $(i+1);exit}}')
 test -z "$ipaddr"; and set ipaddr (ipconfig getifaddr en0 2>/dev/null)
 echo;set_color green;echo "  GGGG   PPPP   DDDD";echo "  G      P   P  D   D";echo "  G GGG  PPPP   D   D";echo "  G  GG  P      D   D";echo "  GGGG   P      DDDD";set_color normal
 echo;echo "  GERMAN-GPD TERMINAL  /  v$GPD_TERMINAL_VERSION";echo "  =================================================="
 _gpd_section SYSTEM;_gpd_line "Operating system" "$os";_gpd_line Computer (hostname);_gpd_line User (id -un);_gpd_line Shell "Fish $version";_gpd_line Kernel (uname -sr);_gpd_line Architecture (uname -m);_gpd_line Uptime "$up";_gpd_line "Working path" "$PWD"
 _gpd_section HARDWARE;_gpd_line CPU "$cpu";_gpd_line GPU "$gpu";_gpd_line Memory "$mem"
 _gpd_section STORAGE;df -h . 2>/dev/null|awk 'NR==2{printf "  %-18s %s free / %s total (%s used)\n","Current filesystem",$4,$2,$5}'
 _gpd_section NETWORK;_gpd_line IPv4 "$ipaddr";_gpd_line Hostname (hostname -f 2>/dev/null; or hostname)
 _gpd_section DEVELOPMENT
 for pair in git:Git python3:Python python:Python node:Node.js npm:npm rustc:Rust cargo:Cargo go:Go php:PHP java:Java docker:Docker code:"VS Code"
  set parts (string split -m1 ':' $pair);set bin $parts[1];set label $parts[2]
  if type -q $bin;_gpd_line $label ($bin --version 2>&1|head -n1);end
 end
 if type -q git;and git rev-parse --is-inside-work-tree >/dev/null 2>&1
  _gpd_section GIT;_gpd_line Branch (git branch --show-current)
  if test -n (git status --porcelain);_gpd_line "Working tree" "Changes detected";else;_gpd_line "Working tree" Clean;end
 end
 echo "  ==================================================";echo "  COMMANDS: fetch | fl | tree | cpu | ram | gpu | disk | net | dev | proc | gstatus | glog";echo
end
function fetch;gpd_fetch;end
function fl;ls -lah $argv;end
function tree
 set root .;set depth 3
 if test (count $argv) -ge 1;set root $argv[1];end
 if test (count $argv) -ge 2;set depth $argv[2];end
 if not string match -rq '^[0-9]+$' -- "$depth";or test $depth -lt 1;echo "Usage: tree [path] [depth>=1]";return 2;end
 if not test -d "$root";echo "Not a directory: $root";return 1;end
 echo "$root";_gpd_tree_walk "$root" "" 0 $depth
end
function _gpd_tree_walk
 set dir $argv[1];set prefix $argv[2];set level $argv[3];set max $argv[4]
 if test $level -ge $max;return;end
 set entries (command find "$dir" -mindepth 1 -maxdepth 1 -print 2>/dev/null|LC_ALL=C sort)
 set count_entries (count $entries);set i 0
 for path in $entries
  set i (math $i + 1);set name (string replace -r '^.*/' '' -- "$path")
  if test $i -eq $count_entries;echo "$prefix└── $name";set nextprefix "$prefix    ";else;echo "$prefix├── $name";set nextprefix "$prefix│   ";end
  if test -d "$path";and not test -L "$path";_gpd_tree_walk "$path" "$nextprefix" (math $level + 1) $max;end
 end
end
function cpu;grep -m1 'model name' /proc/cpuinfo 2>/dev/null;or sysctl -n machdep.cpu.brand_string 2>/dev/null;end
function ram;free -h 2>/dev/null;or sysctl -n hw.memsize 2>/dev/null;end
function gpu;lspci 2>/dev/null|grep -Ei 'vga|3d|display';or system_profiler SPDisplaysDataType 2>/dev/null;end
function disk;df -h;end
function net;ifconfig 2>/dev/null;or ip addr 2>/dev/null;end
function dev;for x in git python3 python node npm rustc cargo go php java docker code;command -v $x;end;end
function proc;if ps aux --sort=-%mem >/dev/null 2>&1;ps aux --sort=-%mem|head -n 16;else;ps aux|head -n 16;end;end
function gstatus;git status --short --branch;end
function glog;git log -5 --oneline --decorate;end
function gs;git status;end
function gl;git log --oneline -10;end
function gp;git pull;end
function gpush;git push;end
function ..;cd ..;end
gpd_fetch
