@echo off
setlocal EnableExtensions
rem GERMAN-GPD TERMINAL — CMD edition
set "GPD_VERSION=0.1.0"
for /f "tokens=*" %%A in ('ver') do set "GPD_VER=%%A"
for /f "tokens=2 delims==" %%A in ('wmic os get Caption /value 2^>nul ^| find "="') do set "GPD_OS=%%A"
for /f "tokens=2 delims==" %%A in ('wmic cpu get Name /value 2^>nul ^| find "="') do set "GPD_CPU=%%A"
echo.
echo   GGGG   PPPP   DDDD
echo   G      P   P  D   D
echo   G GGG  PPPP   D   D
echo   G  GG  P      D   D
echo   GGGG   P      DDDD
echo.
echo   GERMAN-GPD TERMINAL
echo   SYSTEM ENVIRONMENT / v%GPD_VERSION%
echo   ------------------------------------------------
echo   SYSTEM
echo     OS           %GPD_OS%
echo     Host         %COMPUTERNAME%
echo     User         %USERNAME%
echo     Shell        Windows CMD
echo     Version      %GPD_VER%
echo   HARDWARE
echo     CPU          %GPD_CPU%
echo   PATH
echo     Directory    %CD%
echo   ------------------------------------------------
echo   Tip: use git status and git log --oneline inside repositories.
echo.
endlocal
