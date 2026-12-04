@echo off
setlocal EnableExtensions
set "GPD_ROOT=%~dp0.."
set "GPD_PS=%GPD_ROOT%\powershell\gpd-terminal.ps1"
doskey gpd=call "%~f0"
doskey fetch=call "%~f0"
doskey fl=call "%~f0"
doskey cpu=powershell -NoProfile -Command "Get-CimInstance Win32_Processor | Format-List Name,NumberOfCores,NumberOfLogicalProcessors,LoadPercentage"
doskey ram=powershell -NoProfile -Command "Get-CimInstance Win32_OperatingSystem | Select-Object TotalVisibleMemorySize,FreePhysicalMemory"
doskey gpu=powershell -NoProfile -Command "Get-CimInstance Win32_VideoController | Format-Table Name,DriverVersion -AutoSize"
doskey disk=powershell -NoProfile -Command "Get-Volume | Where-Object DriveLetter | Format-Table DriveLetter,FileSystemLabel,SizeRemaining,Size -AutoSize"
doskey net=ipconfig /all
doskey dev=where git python python3 node npm dotnet rustc cargo go php java docker code
doskey proc=tasklist
doskey gstatus=git status --short --branch
doskey glog=git log -5 --oneline --decorate
if not exist "%GPD_PS%" (
 echo GPD Terminal files not found. Clone the full repository and run this file from its cmd folder.
 exit /b 1
)
powershell -NoProfile -ExecutionPolicy Bypass -File "%GPD_PS%"
endlocal
