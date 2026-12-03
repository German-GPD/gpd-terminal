# GERMAN-GPD TERMINAL — Fish edition
set -g GPD_TERMINAL_VERSION "0.1.0"
function gpd_fetch
 set os (string match -r '^PRETTY_NAME=.*' </etc/os-release 2>/dev/null|string replace -r '^PRETTY_NAME="?([^"]*)"?$' '$1');test -z "$os";and set os (uname -s)
 set cpu (grep -m1 'model name' /proc/cpuinfo 2>/dev/null|cut -d: -f2-|string trim);set mem (free -h 2>/dev/null|awk '/Mem:/ {print $3 " used / " $2}')
 echo;set_color green;echo "  GGGG   PPPP   DDDD";echo "  GERMAN-GPD TERMINAL";set_color normal
 echo "  SYSTEM ENVIRONMENT / v$GPD_TERMINAL_VERSION";echo "  ------------------------------------------------"
 set_color green;echo "  SYSTEM";set_color normal
 printf "  %-13s %s\n" OS "$os";printf "  %-13s %s\n" Host (hostname);printf "  %-13s %s\n" Kernel (uname -r);printf "  %-13s %s\n" Shell "Fish $version"
 set_color green;echo "  HARDWARE";set_color normal;printf "  %-13s %s\n" CPU "$cpu";printf "  %-13s %s\n" Memory "$mem"
 set_color green;echo "  STORAGE";set_color normal;df -h . 2>/dev/null|awk 'NR==2 {printf "  %-13s %s free / %s total\n","Current disk",$4,$2}'
 set_color green;echo "  TOOLCHAIN";set_color normal
 for pair in git:Git python3:Python node:Node.js npm:npm rustc:Rust go:Go php:PHP java:Java docker:Docker
  set parts (string split -m1 ':' $pair);set bin $parts[1];set label $parts[2]
  if type -q $bin;printf "  %-13s %s\n" $label ($bin --version 2>&1|head -n1);end
 end
 if type -q git;and git rev-parse --is-inside-work-tree >/dev/null 2>&1;set_color green;echo "  GIT";set_color normal;printf "  %-13s %s\n" Branch (git branch --show-current);if test -n (git status --porcelain);printf "  %-13s %s\n" Tree "Changes pending";else;printf "  %-13s %s\n" Tree Clean;end;end
 echo "  ------------------------------------------------";echo "  $PWD";echo "  fetch  fl  ..  gstatus  glog";echo
end
function fetch;gpd_fetch;end;function fl;ls -lah $argv;end;function gstatus;git status --short --branch;end;function glog;git log -5 --oneline --decorate;end;function ..;cd ..;end
alias gs='git status';alias gl='git log --oneline -10';alias gp='git pull';alias gpush='git push'
gpd_fetch
