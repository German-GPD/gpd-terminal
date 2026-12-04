# GERMAN-GPD TERMINAL | Unified edition 0.2.0 | PowerShell 5.1+
$script:GPDVersion = "0.2.0"
function Write-GPDLine { param([string]$Label,[object]$Value); if($null -ne $Value -and "$Value".Trim() -ne ""){Write-Host ("  {0,-18}" -f $Label) -ForegroundColor DarkGray -NoNewline;Write-Host "$Value" -ForegroundColor Gray} }
function Write-GPDSection([string]$Name){Write-Host "";Write-Host "  [$Name]" -ForegroundColor Green}
function Get-GPDToolVersion([string]$Name){$cmd=Get-Command $Name -ErrorAction SilentlyContinue|Select-Object -First 1;if($cmd){try{$v=& $Name --version 2>&1|Select-Object -First 1;if($v){return "$v".Trim()}}catch{}};return $null}
function Show-GPDTerminal {
 $os="Unknown";$build="";$cpu="Unavailable";$gpu="Unavailable";$ram="Unavailable";$uptime="Unavailable";$resolution="Unavailable";$ip="Unavailable"
 try{$cv=Get-ItemProperty "HKLM:\SOFTWARE\Microsoft\Windows NT\CurrentVersion" -ErrorAction Stop;$os=$cv.ProductName;$build="$($cv.CurrentBuild).$($cv.UBR)"}catch{$os=[System.Runtime.InteropServices.RuntimeInformation]::OSDescription}
 try{$c=Get-CimInstance Win32_Processor -ErrorAction Stop|Select-Object -First 1;if($c){$cpu=$c.Name}}catch{}
 try{$g=Get-CimInstance Win32_VideoController -ErrorAction Stop|Where-Object Name|Select-Object -First 1;if($g){$gpu=$g.Name;if($g.CurrentHorizontalResolution){$resolution="$($g.CurrentHorizontalResolution)x$($g.CurrentVerticalResolution)"}}}catch{}
 try{$m=Get-CimInstance Win32_ComputerSystem -ErrorAction Stop;$ram="{0:N1} GB total" -f ($m.TotalPhysicalMemory/1GB)}catch{}
 try{$boot=(Get-CimInstance Win32_OperatingSystem -ErrorAction Stop).LastBootUpTime;$uptime=(New-TimeSpan -Start $boot).ToString("d'd 'h'h 'm'm'")}catch{}
 try{$ip=Get-NetIPAddress -AddressFamily IPv4 -ErrorAction Stop|Where-Object {$_.IPAddress -notlike "127.*" -and $_.IPAddress -notlike "169.254*"}|Select-Object -First 1 -ExpandProperty IPAddress}catch{}
 Write-Host "";Write-Host "  GGGG   PPPP   DDDD" -ForegroundColor Green;Write-Host "  G      P   P  D   D" -ForegroundColor Green;Write-Host "  G GGG  PPPP   D   D" -ForegroundColor Green;Write-Host "  G  GG  P      D   D" -ForegroundColor Green;Write-Host "  GGGG   P      DDDD" -ForegroundColor Green
 Write-Host "";Write-Host "  GERMAN-GPD TERMINAL  /  v$script:GPDVersion" -ForegroundColor White;Write-Host "  ==================================================" -ForegroundColor DarkGreen
 Write-GPDSection "SYSTEM";Write-GPDLine "Operating system" "$os $build";Write-GPDLine "Computer" $env:COMPUTERNAME;Write-GPDLine "User" $env:USERNAME;Write-GPDLine "Shell" "PowerShell $($PSVersionTable.PSVersion)";Write-GPDLine "Architecture" $env:PROCESSOR_ARCHITECTURE;Write-GPDLine "Uptime" $uptime;Write-GPDLine "Working path" (Get-Location).Path
 Write-GPDSection "HARDWARE";Write-GPDLine CPU $cpu;Write-GPDLine GPU $gpu;Write-GPDLine Memory $ram;Write-GPDLine Display $resolution
 Write-GPDSection "STORAGE";try{Get-CimInstance Win32_LogicalDisk -Filter "DriveType=3"|ForEach-Object{Write-GPDLine $_.DeviceID ("{0:N1} GB free / {1:N1} GB" -f ($_.FreeSpace/1GB),($_.Size/1GB))}}catch{}
 Write-GPDSection "NETWORK";Write-GPDLine IPv4 $ip;try{$nic=Get-NetAdapter|Where-Object Status -eq "Up"|Select-Object -First 1;if($nic){Write-GPDLine Adapter $nic.Name;Write-GPDLine "Link speed" $nic.LinkSpeed}}catch{}
 Write-GPDSection "DEVELOPMENT";foreach($n in "git","python","python3","node","npm","dotnet","rustc","cargo","go","php","java","docker","code"){$v=Get-GPDToolVersion $n;if($v){Write-GPDLine $n $v}}
 if(Get-Command git -ErrorAction SilentlyContinue){try{if(git rev-parse --is-inside-work-tree 2>$null){Write-GPDSection GIT;Write-GPDLine Branch (git branch --show-current);if(git status --porcelain){Write-GPDLine "Working tree" "Changes detected"}else{Write-GPDLine "Working tree" Clean}}}catch{}}
 Write-Host "  ==================================================" -ForegroundColor DarkGreen;Write-Host "  COMMANDS: fetch | fl | cpu | ram | gpu | disk | net | dev | proc | gstatus | glog" -ForegroundColor Green;Write-Host ""
}
function fetch{Show-GPDTerminal};function fl{Get-ChildItem -Force @args|Format-Table -AutoSize}
function cpu{Get-CimInstance Win32_Processor|Format-List Name,NumberOfCores,NumberOfLogicalProcessors,LoadPercentage};function ram{Get-CimInstance Win32_OperatingSystem|ForEach-Object{[pscustomobject]@{TotalGB=[math]::Round($_.TotalVisibleMemorySize/1MB,2);FreeGB=[math]::Round($_.FreePhysicalMemory/1MB,2);UsedGB=[math]::Round(($_.TotalVisibleMemorySize-$_.FreePhysicalMemory)/1MB,2)}}}
function gpu{Get-CimInstance Win32_VideoController|Format-Table Name,DriverVersion -AutoSize};function disk{Get-Volume|Where-Object DriveLetter|Format-Table DriveLetter,FileSystemLabel,SizeRemaining,Size -AutoSize};function net{Get-NetIPConfiguration|Format-List InterfaceAlias,IPv4Address,IPv4DefaultGateway,DNSServer}
function dev{foreach($n in "git","python","node","npm","dotnet","rustc","cargo","go","php","java","docker","code"){$c=Get-Command $n -ErrorAction SilentlyContinue|Select-Object -First 1;if($c){Write-Host ("{0,-12} {1}" -f $n,$c.Source)}}};function proc{Get-Process|Sort-Object CPU -Descending|Select-Object -First 15 Name,CPU,WorkingSet64|Format-Table -AutoSize}
function gstatus{git status --short --branch};function glog{git log -5 --oneline --decorate};function gs{git status};function gl{git log --oneline -10};function gp{git pull};function gpush{git push};function gbranch{git branch --show-current}
Set-Alias ll Get-ChildItem -Scope Global;Set-Alias .. Set-Location -Scope Global
Show-GPDTerminal
