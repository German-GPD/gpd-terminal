
# ================================================================
#  GERMAN-GPD TERMINAL 4.0
#  FASTFETCH INSPIRED | WINDOWS POWERSHELL 5.1+
# ================================================================

$Global:GPD = @{
    Version = "4.0"
    BarWidth = 20
    ShowStartup = $true
}

$Host.UI.RawUI.WindowTitle = "GERMAN-GPD TERMINAL 4.0"

try {
    [Console]::OutputEncoding = [System.Text.Encoding]::UTF8
} catch {}

# ================================================================
#  COLOR SYSTEM
# ================================================================

$Global:GPDPalette = @{
    Blue      = "Blue"
    Cyan      = "Cyan"
    Green     = "Green"
    Yellow    = "Yellow"
    Red       = "Red"
    Magenta   = "Magenta"
    White     = "White"
    Gray      = "Gray"
    Muted     = "DarkGray"
    DarkBlue  = "DarkBlue"
    DarkGreen = "DarkGreen"
    DarkRed   = "DarkRed"
    Orange    = "DarkYellow"
}

function Write-GPD {
    param(
        [string]$Text = "",
        [string]$Color = "White",
        [switch]$NoNewline
    )

    if ($NoNewline) {
        Write-Host $Text -ForegroundColor $Color -NoNewline
    }
    else {
        Write-Host $Text -ForegroundColor $Color
    }
}

function Write-GPDLine {
    Write-GPD ("  " + ("─" * 62)) "DarkGray"
}

function Write-GPDTitle {
    param(
        [string]$Icon,
        [string]$Title,
        [string]$Color = "Cyan"
    )

    Write-Host ""
    Write-GPD "  $Icon  $Title" $Color
    Write-GPDLine
}

function Write-GPDItem {
    param(
        [string]$Icon,
        [string]$Label,
        [string]$Value,
        [string]$Color = "White"
    )

    if ([string]::IsNullOrWhiteSpace($Value)) {
        $Value = "Unavailable"
        $Color = "DarkGray"
    }

    Write-GPD "  $Icon " "Cyan" -NoNewline
    Write-GPD ("{0,-16}" -f $Label) "DarkGray" -NoNewline
    Write-GPD $Value $Color
}

function Get-GPDBar {
    param([double]$Value)

    $Value = [Math]::Max(0, [Math]::Min(100, $Value))
    $Filled = [Math]::Round($Value / 100 * $Global:GPD.BarWidth)
    $Empty = $Global:GPD.BarWidth - $Filled

    $Color = if ($Value -ge 85) {
        "Red"
    }
    elseif ($Value -ge 65) {
        "Yellow"
    }
    else {
        "Green"
    }

    Write-GPD ("█" * $Filled) $Color -NoNewline
    Write-GPD ("░" * $Empty) "DarkGray" -NoNewline
    Write-GPD ("  {0,5:N1}%" -f $Value) "White"
}

function Get-GPDCommand {
    param([string]$Name)

    Get-Command $Name -ErrorAction SilentlyContinue |
        Select-Object -First 1
}

function Get-GPDOS {
    Get-CimInstance Win32_OperatingSystem -ErrorAction SilentlyContinue
}

function Get-GPDRegistry {
    Get-ItemProperty "HKLM:\SOFTWARE\Microsoft\Windows NT\CurrentVersion" `
        -ErrorAction SilentlyContinue
}

# ================================================================
#  LOGO & HEADER
# ================================================================

function Show-GPDLogo {
    $Logo = @(
        "   ██████╗ ██████╗ ██████╗",
        "  ██╔════╝ ██╔══██╗██╔══██╗",
        "  ██║  ███╗██████╔╝██║  ██║",
        "  ██║   ██║██╔═══╝ ██║  ██║",
        "  ╚██████╔╝██║     ██████╔╝",
        "   ╚═════╝ ╚═╝     ╚═════╝"
    )

    $Colors = @(
        "Blue",
        "Cyan",
        "Green",
        "Yellow",
        "Magenta",
        "Cyan"
    )

    Write-Host ""

    for ($i = 0; $i -lt $Logo.Count; $i++) {
        Write-GPD $Logo[$i] $Colors[$i]
    }

    Write-Host ""
    Write-GPD "       G E R M A N - G P D" "White"
    Write-GPD "       TERMINAL ENVIRONMENT" "Cyan"
    Write-GPD "       VERSION 4.0  |  POWERSHELL" "DarkGray"
    Write-Host ""
}

function Show-GPDColorPalette {
    Write-GPDTitle "▦" "COLOR PALETTE" "Magenta"

    $Colors = @(
        "Black", "DarkBlue", "DarkGreen", "DarkCyan",
        "DarkRed", "DarkMagenta", "DarkYellow", "Gray",
        "DarkGray", "Blue", "Green", "Cyan",
        "Red", "Magenta", "Yellow", "White"
    )

    foreach ($Color in $Colors) {
        Write-GPD "  ████ " $Color -NoNewline
        Write-GPD ("{0,-14}" -f $Color) "White" -NoNewline
        Write-Host ""
    }
}

# ================================================================
#  OPERATING SYSTEM
# ================================================================

function Show-GPDSystem {
    $OS = Get-GPDOS
    $Reg = Get-GPDRegistry

    if (-not $OS) {
        Write-GPD "  OS information unavailable." "Red"
        return
    }

    $Version = if ($Reg.DisplayVersion) {
        $Reg.DisplayVersion
    } else {
        $OS.Version
    }

    $Build = "$($OS.BuildNumber).$($Reg.UBR)"
    $Uptime = (Get-Date) - $OS.LastBootUpTime

    Write-GPDTitle "▣" "OPERATING SYSTEM" "Blue"

    Write-GPDItem "◈" "Computer" $env:COMPUTERNAME
    Write-GPDItem "◉" "User" $env:USERNAME
    Write-GPDItem "▣" "Windows" $OS.Caption
    Write-GPDItem "◆" "Edition" $Reg.EditionID
    Write-GPDItem "◷" "Version" $Version
    Write-GPDItem "⌘" "Build" $Build
    Write-GPDItem "▤" "Architecture" $OS.OSArchitecture
    Write-GPDItem "◷" "Install date" $OS.InstallDate.ToString("dd.MM.yyyy")
    Write-GPDItem "◷" "Last boot" $OS.LastBootUpTime.ToString("dd.MM.yyyy HH:mm")
    Write-GPDItem "⌛" "Uptime" "$($Uptime.Days)d $($Uptime.Hours)h $($Uptime.Minutes)m"
}

# ================================================================
#  CPU
# ================================================================

function Show-GPDCPU {
    $CPU = Get-CimInstance Win32_Processor -ErrorAction SilentlyContinue |
        Select-Object -First 1

    if (-not $CPU) { return }

    $Load = [double]$CPU.LoadPercentage

    Write-GPDTitle "▰" "PROCESSOR" "Yellow"

    Write-GPDItem "◆" "Model" $CPU.Name.Trim()
    Write-GPDItem "◈" "Manufacturer" $CPU.Manufacturer
    Write-GPDItem "▦" "Physical cores" "$($CPU.NumberOfCores)"
    Write-GPDItem "▤" "Logical cores" "$($CPU.NumberOfLogicalProcessors)"
    Write-GPDItem "◷" "Max frequency" "$($CPU.MaxClockSpeed) MHz"
    Write-GPDItem "◉" "Current load" "$Load%"

    Write-GPD "  CPU " "Yellow" -NoNewline
    Get-GPDBar $Load
}

# ================================================================
#  RAM
# ================================================================

function Show-GPDRAM {
    $OS = Get-GPDOS
    if (-not $OS) { return }

    $Total = [double]$OS.TotalVisibleMemorySize / 1MB
    $Free = [double]$OS.FreePhysicalMemory / 1MB
    $Used = $Total - $Free
    $Percent = if ($Total -gt 0) { ($Used / $Total) * 100 } else { 0 }

    Write-GPDTitle "▤" "MEMORY" "Green"

    Write-GPDItem "◆" "Total memory" ("{0:N2} GB" -f $Total)
    Write-GPDItem "◉" "Used memory" ("{0:N2} GB" -f $Used)
    Write-GPDItem "◇" "Available" ("{0:N2} GB" -f $Free)

    Write-GPD "  RAM " "Green" -NoNewline
    Get-GPDBar $Percent
}

# ================================================================
#  GPU
# ================================================================

function Show-GPDGPU {
    $GPUs = Get-CimInstance Win32_VideoController -ErrorAction SilentlyContinue

    Write-GPDTitle "▧" "GRAPHICS" "Magenta"

    foreach ($GPU in $GPUs) {
        Write-GPDItem "◆" "GPU" $GPU.Name
        Write-GPDItem "◈" "Driver" $GPU.DriverVersion

        if ($GPU.AdapterRAM) {
            $VRAM = [Math]::Round($GPU.AdapterRAM / 1GB, 2)
            Write-GPDItem "▤" "Video memory" "$VRAM GB"
        }

        if ($GPU.CurrentHorizontalResolution -and $GPU.CurrentVerticalResolution) {
            Write-GPDItem "▣" "Resolution" "$($GPU.CurrentHorizontalResolution)x$($GPU.CurrentVerticalResolution)"
        }

        if ($GPU.CurrentRefreshRate) {
            Write-GPDItem "◷" "Refresh rate" "$($GPU.CurrentRefreshRate) Hz"
        }

        Write-Host ""
    }
}

# ================================================================
#  MOTHERBOARD & BIOS
# ================================================================

function Show-GPDHardware {
    $Board = Get-CimInstance Win32_BaseBoard -ErrorAction SilentlyContinue
    $BIOS = Get-CimInstance Win32_BIOS -ErrorAction SilentlyContinue
    $System = Get-CimInstance Win32_ComputerSystem -ErrorAction SilentlyContinue
    $Chassis = Get-CimInstance Win32_SystemEnclosure -ErrorAction SilentlyContinue

    Write-GPDTitle "▦" "HARDWARE & FIRMWARE" "Blue"

    Write-GPDItem "◆" "Manufacturer" $System.Manufacturer
    Write-GPDItem "▣" "System model" $System.Model
    Write-GPDItem "◈" "Motherboard" "$($Board.Manufacturer) $($Board.Product)"
    Write-GPDItem "⌘" "Board serial" $Board.SerialNumber
    Write-GPDItem "◷" "BIOS vendor" $BIOS.Manufacturer
    Write-GPDItem "◈" "BIOS version" ($BIOS.SMBIOSBIOSVersion -join ", ")
    Write-GPDItem "◷" "BIOS date" "$($BIOS.ReleaseDate)"
}

# ================================================================
#  MONITORS
# ================================================================

function Show-GPDMonitors {
    $Monitors = Get-CimInstance -Namespace root\wmi `
        -ClassName WmiMonitorID -ErrorAction SilentlyContinue

    Write-GPDTitle "▣" "DISPLAY DEVICES" "Cyan"

    if (-not $Monitors) {
        Write-GPD "  Monitor information unavailable." "DarkGray"
        return
    }

    $Index = 0

    foreach ($Monitor in $Monitors) {
        $Index++

        $Name = -join ($Monitor.UserFriendlyName |
            Where-Object { $_ -ne 0 } |
            ForEach-Object { [char]$_ })

        if (-not $Name) { $Name = "Display $Index" }

        Write-GPDItem "▣" "Monitor $Index" $Name
    }

    $Modes = Get-CimInstance Win32_VideoController -ErrorAction SilentlyContinue |
        Select-Object -First 1

    if ($Modes.CurrentHorizontalResolution) {
        Write-GPDItem "◈" "Active mode" "$($Modes.CurrentHorizontalResolution)x$($Modes.CurrentVerticalResolution) @ $($Modes.CurrentRefreshRate) Hz"
    }
}

# ================================================================
#  STORAGE
# ================================================================

function Show-GPDDisks {
    $Disks = Get-CimInstance Win32_LogicalDisk -Filter "DriveType=3" `
        -ErrorAction SilentlyContinue

    Write-GPDTitle "▰" "STORAGE DEVICES" "Cyan"

    foreach ($Disk in $Disks) {
        $Total = [double]$Disk.Size / 1GB
        $Free = [double]$Disk.FreeSpace / 1GB
        $Used = $Total - $Free

        $Percent = if ($Total -gt 0) {
            ($Used / $Total) * 100
        } else { 0 }

        Write-Host ""
        Write-GPD "  ▣ $($Disk.DeviceID)" "Cyan" -NoNewline
        Write-GPD "  $($Disk.VolumeName)" "White"

        Write-GPD "  Used " "DarkGray" -NoNewline
        Write-GPD ("{0:N1} / {1:N1} GB" -f $Used, $Total) "White"

        Write-GPD "  "
        Get-GPDBar $Percent
    }
}

# ================================================================
#  NETWORK
# ================================================================

function Show-GPDNetwork {
    Write-GPDTitle "⌁" "NETWORK" "Blue"

    try {
        $Adapters = Get-NetIPConfiguration -ErrorAction Stop

        foreach ($Adapter in $Adapters) {
            Write-GPDItem "◈" "Adapter" $Adapter.InterfaceAlias

            if ($Adapter.IPv4Address) {
                Write-GPDItem "◆" "IPv4" $Adapter.IPv4Address.IPAddress
            }

            if ($Adapter.IPv4DefaultGateway) {
                Write-GPDItem "⇢" "Gateway" $Adapter.IPv4DefaultGateway.NextHop
            }

            if ($Adapter.DnsServer.ServerAddresses) {
                Write-GPDItem "⌘" "DNS" ($Adapter.DnsServer.ServerAddresses -join ", ")
            }

            Write-Host ""
        }
    }
    catch {
        Write-GPD "  Network information unavailable." "DarkGray"
    }
}

# ================================================================
#  GIT
# ================================================================

function Show-GPDGit {
    Write-GPDTitle "" "GIT ENVIRONMENT" "Red"

    $Git = Get-GPDCommand "git"

    if (-not $Git) {
        Write-GPD "  Git is not installed." "DarkGray"
        return
    }

    Write-GPDItem "◆" "Git version" ((git --version) -join "")

    $Root = git rev-parse --show-toplevel 2>$null

    if (-not $Root) {
        Write-GPD "  Current directory is not a Git repository." "DarkGray"
        return
    }

    $Branch = git branch --show-current 2>$null
    $Remote = git remote get-url origin 2>$null
    $Commit = git log -1 --pretty=format:"%h - %s" 2>$null
    $Status = @(git status --short 2>$null)

    Write-GPDItem "" "Branch" $Branch "Green"
    Write-GPDItem "⇢" "Remote" $Remote
    Write-GPDItem "◈" "Last commit" $Commit

    if ($Status.Count -gt 0) {
        Write-GPDItem "!" "Changes" "$($Status.Count) changed files" "Yellow"
    }
    else {
        Write-GPDItem "✓" "Working tree" "Clean" "Green"
    }
}

# ================================================================
#  DEVELOPER TOOLCHAIN
# ================================================================

function Show-GPDTools {
    Write-GPDTitle "⌘" "DEVELOPER TOOLCHAIN" "Green"

    $Tools = @(
        @{ Name = "Git";       Command = "git";       Args = @("--version") },
        @{ Name = "Python";    Command = "python";    Args = @("--version") },
        @{ Name = "Python Launcher"; Command = "py";  Args = @("--version") },
        @{ Name = "Node.js";   Command = "node";      Args = @("--version") },
        @{ Name = "NPM";       Command = "npm";       Args = @("--version") },
        @{ Name = "PNPM";      Command = "pnpm";      Args = @("--version") },
        @{ Name = "Yarn";      Command = "yarn";      Args = @("--version") },
        @{ Name = ".NET";      Command = "dotnet";    Args = @("--version") },
        @{ Name = "Java";      Command = "java";      Args = @("-version") },
        @{ Name = "Go";        Command = "go";        Args = @("version") },
        @{ Name = "Rust";      Command = "rustc";     Args = @("--version") },
        @{ Name = "Cargo";     Command = "cargo";     Args = @("--version") },
        @{ Name = "Docker";    Command = "docker";    Args = @("--version") },
        @{ Name = "VS Code";   Command = "code";      Args = @("--version") },
        @{ Name = "Winget";    Command = "winget";    Args = @("--version") },
        @{ Name = "PowerShell"; Command = "pwsh";     Args = @("--version") }
    )

    foreach ($Tool in $Tools) {
        $Found = Get-GPDCommand $Tool.Command

        if ($Found) {
            $Output = & $Tool.Command @($Tool.Args) 2>&1 |
                Select-Object -First 1

            Write-GPD "  ● " "Green" -NoNewline
            Write-GPD ("{0,-18}" -f $Tool.Name) "Cyan" -NoNewline
            Write-GPD "$Output" "White"
        }
        else {
            Write-GPD "  ○ " "DarkGray" -NoNewline
            Write-GPD $Tool.Name "DarkGray"
        }
    }

    Write-Host ""
    Write-GPD "  IDE / EDITORS" "Yellow"

    $IDEs = @(
        @{ Name = "WebStorm"; Path = "$env:LOCALAPPDATA\Programs\WebStorm" },
        @{ Name = "PyCharm"; Path = "$env:LOCALAPPDATA\Programs\PyCharm" },
        @{ Name = "IntelliJ IDEA"; Path = "$env:LOCALAPPDATA\Programs\IntelliJ IDEA" },
        @{ Name = "GoLand"; Path = "$env:LOCALAPPDATA\Programs\GoLand" },
        @{ Name = "CLion"; Path = "$env:LOCALAPPDATA\Programs\CLion" },
        @{ Name = "PhpStorm"; Path = "$env:LOCALAPPDATA\Programs\PhpStorm" }
    )

    foreach ($IDE in $IDEs) {
        if (Test-Path $IDE.Path) {
            Write-GPD "  ● " "Green" -NoNewline
            Write-GPD $IDE.Name "White"
        }
    }
}

# ================================================================
#  PROCESSES
# ================================================================

function Show-GPDProcesses {
    Write-GPDTitle "◉" "TOP PROCESSES" "Yellow"

    $Processes = Get-Process -ErrorAction SilentlyContinue |
        Sort-Object WorkingSet64 -Descending |
        Select-Object -First 8

    foreach ($Process in $Processes) {
        $Memory = [Math]::Round($Process.WorkingSet64 / 1MB, 1)

        Write-GPD "  ◈ " "Yellow" -NoNewline
        Write-GPD ("{0,-25}" -f $Process.ProcessName) "White" -NoNewline
        Write-GPD ("{0,8:N1} MB" -f $Memory) "DarkGray"
    }
}

# ================================================================
#  DIRECTORY
# ================================================================

function Show-GPDDirectory {
    Write-GPDTitle "▣" "WORKING DIRECTORY" "Cyan"

    $Path = (Get-Location).Path
    $Items = @(Get-ChildItem -Force -ErrorAction SilentlyContinue)
    $Folders = @($Items | Where-Object { $_.PSIsContainer }).Count
    $Files = @($Items | Where-Object { -not $_.PSIsContainer }).Count

    Write-GPDItem "⌂" "Location" $Path
    Write-GPDItem "▦" "Folders" "$Folders"
    Write-GPDItem "▤" "Files" "$Files"

    foreach ($Item in ($Items | Select-Object -First 10)) {
        if ($Item.PSIsContainer) {
            Write-GPD "  ▸ " "Cyan" -NoNewline
            Write-GPD $Item.Name "White"
        }
        else {
            Write-GPD "  · " "DarkGray" -NoNewline
            Write-GPD $Item.Name "Gray"
        }
    }
}

# ================================================================
#  MAIN DASHBOARD
# ================================================================

function Show-GPD {
    Clear-Host

    Show-GPDLogo

    Show-GPDSystem
    Show-GPDCPU
    Show-GPDRAM
    Show-GPDGPU
    Show-GPDHardware
    Show-GPDMonitors
    Show-GPDDisks
    Show-GPDNetwork
    Show-GPDGit
    Show-GPDTools
    Show-GPDProcesses
    Show-GPDDirectory

    Write-Host ""
    Write-GPDLine
    Write-GPD "  GERMAN-GPD TERMINAL 4.0" "Cyan" -NoNewline
    Write-GPD "  |  READY" "Green"
    Write-GPD "  Type " "DarkGray" -NoNewline
    Write-GPD "help-gpd" "White" -NoNewline
    Write-GPD " for commands." "DarkGray"
    Write-Host ""
}

# ================================================================
#  GIT SHORTCUTS
# ================================================================

function gs      { git status }
function gl      { git log --oneline -10 }
function gp      { git pull }
function gpush   { git push }
function gbranch { git branch }
function gdiff   { git diff }
function gadd    { git add . }
function gcommit {
    param([string]$Message)
    if (-not $Message) {
        Write-GPD "Usage: gcommit 'your message'" "Yellow"
        return
    }
    git commit -m $Message
}

# ================================================================
#  SYSTEM SHORTCUTS
# ================================================================

function fl       { Show-GPD }
function fetch    { Show-GPD }
function sys      { Show-GPDSystem }
function cpu      { Show-GPDCPU }
function gpu      { Show-GPDGPU }
function ram      { Show-GPDRAM }
function disk     { Show-GPDDisks }
function net      { Show-GPDNetwork }
function hw       { Show-GPDHardware }
function monitor  { Show-GPDMonitors }
function dev      { Show-GPDTools }
function proc     { Show-GPDProcesses }
function palette  { Show-GPDColorPalette }

function ll       { Get-ChildItem }
function la       { Get-ChildItem -Force }
function home     { Set-Location $HOME }
function c        { Clear-Host }
function reload   { . $PROFILE }
function whereami { Get-Location }
function ports    { Get-NetTCPConnection -State Listen -ErrorAction SilentlyContinue }
function myip     { Get-NetIPConfiguration }
function ..       { Set-Location .. }
function ...      { Set-Location ../.. }

function touch {
    param([string]$Name)
    if ($Name) {
        New-Item -ItemType File -Path $Name -Force
    }
}

function mkcd {
    param([string]$Name)
    if ($Name) {
        New-Item -ItemType Directory -Path $Name -Force | Out-Null
        Set-Location $Name
    }
}

# ================================================================
#  HELP
# ================================================================

function help-gpd {
    Write-Host ""

    Write-GPD "  GERMAN-GPD TERMINAL 4.0" "Cyan"
    Write-GPDLine

    Write-GPD "  SYSTEM" "Yellow"
    Write-GPD "  fl / fetch      Full dashboard" "White"
    Write-GPD "  sys             Windows information" "White"
    Write-GPD "  cpu / gpu       Processor / graphics" "White"
    Write-GPD "  ram / disk      Memory / storage" "White"
    Write-GPD "  net / myip      Network information" "White"
    Write-GPD "  hw / monitor    Hardware / monitors" "White"
    Write-GPD "  proc            Top processes" "White"

    Write-Host ""
    Write-GPD "  DEVELOPMENT" "Green"
    Write-GPD "  dev             Developer environment" "White"
    Write-GPD "  gs              Git status" "White"
    Write-GPD "  gl              Git log" "White"
    Write-GPD "  gp              Git pull" "White"
    Write-GPD "  gpush           Git push" "White"
    Write-GPD "  gbranch         Git branches" "White"
    Write-GPD "  gdiff           Git diff" "White"
    Write-GPD "  gadd            Git add all" "White"
    Write-GPD "  gcommit         Git commit" "White"

    Write-Host ""
    Write-GPD "  UTILITIES" "Magenta"
    Write-GPD "  ll / la         List files" "White"
    Write-GPD "  home            Home directory" "White"
    Write-GPD "  mkcd            Create directory and enter" "White"
    Write-GPD "  touch           Create file" "White"
    Write-GPD "  ports           Listening ports" "White"
    Write-GPD "  palette         Color palette" "White"
    Write-GPD "  reload          Reload profile" "White"
    Write-GPD "  c               Clear terminal" "White"
    Write-GPD "  whereami        Current directory" "White"

    Write-Host ""
}

# ================================================================
#  CUSTOM PROMPT
# ================================================================

function prompt {
    $Path = (Get-Location).Path
    $Folder = Split-Path -Leaf $Path

    if (-not $Folder) {
        $Folder = $Path
    }

    Write-Host ""

    Write-GPD "  $env:USERNAME" "Cyan" -NoNewline
    Write-GPD " @ " "DarkGray" -NoNewline
    Write-GPD "$env:COMPUTERNAME" "White" -NoNewline

    Write-GPD "  $Folder" "Blue" -NoNewline

    if (Get-Command git -ErrorAction SilentlyContinue) {
        if (Test-Path ".git") {
            $Branch = git branch --show-current 2>$null

            if ($Branch) {
                Write-GPD "   $Branch" "Green" -NoNewline
            }
        }
    }

    Write-Host ""
    Write-GPD "  ❯ " "Cyan" -NoNewline

    return " "
}

# ================================================================
#  STARTUP
# ================================================================

if ($Global:GPD.ShowStartup) {
    Show-GPD
}