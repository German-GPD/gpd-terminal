@echo off
setlocal EnableExtensions
set "GPD_VERSION=0.2.0"
color 0A
doskey gpd=call "%~f0" $*
doskey fetch=call "%~f0"
doskey fl=dir /a
doskey cpu=powershell -NoProfile -Command "Get-CimInstance Win32_Processor ^| Format-List Name,NumberOfCores,NumberOfLogicalProcessors,LoadPercentage"
doskey ram=powershell -NoProfile -Command "Get-CimInstance Win32_OperatingSystem ^| Select-Object TotalVisibleMemorySize,FreePhysicalMemory"
doskey gpu=powershell -NoProfile -Command "Get-CimInstance Win32_VideoController ^| Format-Table Name,DriverVersion -AutoSize"
doskey disk=powershell -NoProfile -Command "Get-Volume ^| Where-Object DriveLetter ^| Format-Table DriveLetter,FileSystemLabel,SizeRemaining,Size -AutoSize"
doskey net=powershell -NoProfile -Command "Get-NetIPConfiguration ^| Format-List InterfaceAlias,IPv4Address,IPv4DefaultGateway,DNSServer"
doskey dev=where git python python3 node npm dotnet rustc cargo go php java docker code
doskey proc=tasklist
doskey gstatus=git status --short --branch
doskey glog=git log -5 --oneline --decorate
if /i "%~1"=="help" goto HELP
for /f "delims=" %%A in ('ver') do set "GPD_VER=%%A"
for /f "delims=" %%A in ('powershell -NoProfile -Command "(Get-CimInstance Win32_OperatingSystem).Caption" 2^>nul') do set "GPD_OS=%%A"
for /f "delims=" %%A in ('powershell -NoProfile -Command "(Get-CimInstance Win32_Processor ^| Select-Object -First 1 -ExpandProperty Name)" 2^>nul') do set "GPD_CPU=%%A"
for /f "delims=" %%A in ('powershell -NoProfile -Command "(Get-CimInstance Win32_VideoController ^| Select-Object -First 1 -ExpandProperty Name)" 2^>nul') do set "GPD_GPU=%%A"
for /f "delims=" %%A in ('powershell -NoProfile -Command "'{0:N1} GB total' -f ((Get-CimInstance Win32_ComputerSystem).TotalPhysicalMemory/1GB)" 2^>nul') do set "GPD_RAM=%%A"
for /f "delims=" %%A in ('powershell -NoProfile -Command "(Get-NetIPAddress -AddressFamily IPv4 ^| Where-Object {$_.IPAddress -notlike '127.*' -and $_.IPAddress -notlike '169.254*'} ^| Select-Object -First 1 -ExpandProperty IPAddress)" 2^>nul') do set "GPD_IP=%%A"
for /f "delims=" %%A in ('powershell -NoProfile -Command "(Get-CimInstance Win32_OperatingSystem).LastBootUpTime.ToString()" 2^>nul') do set "GPD_BOOT=%%A"
echo.
echo   GGGG   PPPP   DDDD
echo   G      P   P  D   D
echo   G GGG  PPPP   D   D
echo   G  GG  P      D   D
echo   GGGG   P      DDDD
echo.
echo   GERMAN-GPD TERMINAL  /  v%GPD_VERSION%
echo   ==================================================
echo   [SYSTEM]
echo     Operating system  %GPD_OS%
echo     Computer          %COMPUTERNAME%
echo     User              %USERNAME%
echo     Shell             Windows CMD
echo     Version           %GPD_VER%
echo     Architecture      %PROCESSOR_ARCHITECTURE%
echo     Last boot         %GPD_BOOT%
echo     Working path      %CD%
echo   [HARDWARE]
echo     CPU               %GPD_CPU%
echo     GPU               %GPD_GPU%
echo     Memory            %GPD_RAM%
echo   [STORAGE]
powershell -NoProfile -Command "Get-CimInstance Win32_LogicalDisk -Filter 'DriveType=3' | ForEach-Object {'    {0,-16} {1:N1} GB free / {2:N1} GB' -f $_.DeviceID,($_.FreeSpace/1GB),($_.Size/1GB)}" 2>nul
echo   [NETWORK]
echo     IPv4              %GPD_IP%
echo   [DEVELOPMENT]
for %%T in (git python python3 node npm dotnet rustc cargo go php java docker code) do (where %%T >nul 2>nul && echo     %%T detected)
echo   ==================================================
echo   COMMAND: gpd
echo.
endlocal
exit /b
:HELP
echo GPD CMD commands:
echo   gpd                     Show system dashboard
echo   gpd tree [path] [depth] Show folders and files
echo   gpd-terminal.cmd help  Show this help
endlocal
exit /b
