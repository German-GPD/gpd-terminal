
# ================================================================
#  GERMAN-GPD TERMINAL 4.2
#  FASTFETCH INSPIRED | WINDOWS POWERSHELL 5.1+
# ================================================================

$Global:GPD = @{
    Version = "4.2"
    BarWidth = 20
    ShowStartup = $true
}

$Host.UI.RawUI.WindowTitle = "GERMAN-GPD TERMINAL 4.2"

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

function Get-GPDExecutable {
    param([string]$Name)
    Get-Command $Name -CommandType Application -ErrorAction SilentlyContinue |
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
    Write-GPD "       VERSION 4.2  |  POWERSHELL" "DarkGray"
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
    Write-GPDTitle "[git]" "GIT ENVIRONMENT" "Red"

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

    Write-GPDItem "[git]" "Branch" $Branch "Green"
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

function Get-GPDInstalledApps {
    $UninstallPaths = @(
        "HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Uninstall\*",
        "HKLM:\SOFTWARE\WOW6432Node\Microsoft\Windows\CurrentVersion\Uninstall\*",
        "HKCU:\SOFTWARE\Microsoft\Windows\CurrentVersion\Uninstall\*"
    )

    $Apps = foreach ($Path in $UninstallPaths) {
        Get-ItemProperty $Path -ErrorAction SilentlyContinue |
            Where-Object { $_.DisplayName -and -not $_.SystemComponent } |
            ForEach-Object {
                [PSCustomObject]@{
                    Name = $_.DisplayName
                    Version = $_.DisplayVersion
                    Publisher = $_.Publisher
                    InstallDate = $_.InstallDate
                }
            }
    }

    $StoreApps = Get-AppxPackage -ErrorAction SilentlyContinue | ForEach-Object {
        [PSCustomObject]@{
            Name = $_.Name
            Version = $_.Version.ToString()
            Publisher = $_.Publisher
            InstallDate = $null
        }
    }

    @($Apps) + @($StoreApps) | Sort-Object Name -Unique
}


function Show-GPDTools {
    Write-GPDTitle "⌘" "LANGUAGES, RUNTIMES & DEVELOPER TOOLS" "Green"
    Write-GPD "  " "White" -NoNewline
    Write-GPD "● " "Green" -NoNewline; Write-GPD "available   " "DarkGray" -NoNewline
    Write-GPD "● " "Yellow" -NoNewline; Write-GPD "outdated / version unknown   " "DarkGray" -NoNewline
    Write-GPD "● " "Red" -NoNewline; Write-GPD "error   " "DarkGray" -NoNewline
    Write-GPD "○ " "DarkGray" -NoNewline; Write-GPD "not installed" "DarkGray"
    $Rows = @'
Git|git||VCS|--version
GitHub CLI|gh|GH|VCS|--version
Python|python|🐍|LANG|--version
Python Launcher|py|🐍|LANG|--version
Pip|pip|PIP|PKG|--version
Node.js|node|⬢|LANG|--version
NPM|npm|NPM|PKG|--version
NPX|npx|󰏗|PKG|--version
PNPM|pnpm|PN|PKG|--version
Yarn|yarn|Y|PKG|--version
Bun|bun||LANG|--version
Deno|deno||LANG|--version
TypeScript|tsc||LANG|--version
Vite|vite|󰛨|WEB|--version
Java|java|☕|LANG|-version
Java Compiler|javac|☕|COMP|-version
Maven|mvn||BUILD|--version
Gradle|gradle||BUILD|--version
.NET SDK|dotnet||LANG|--version
C# Compiler|csc||COMP|
GCC|gcc||COMP|--version
G++|g++||COMP|--version
Clang|clang||COMP|--version
MSVC|cl||COMP|
MSBuild|msbuild|󰛨|BUILD|-version
CMake|cmake|󰛨|BUILD|--version
Ninja|ninja|󰛨|BUILD|--version
Make|make|󰛨|BUILD|--version
Go|go|🐹|LANG|version
Rust|rustc|🦀|LANG|--version
Cargo|cargo|🦀|PKG|--version
PHP|php|🐘|LANG|--version
Composer|composer|󰐊|PKG|--version
Ruby|ruby||LANG|--version
Gem|gem||PKG|--version
Kotlin|kotlinc||LANG|-version
Swift|swift||LANG|--version
Dart|dart||LANG|--version
Flutter|flutter||SDK|--version
Lua|lua||LANG|-v
Perl|perl||LANG|-v
R|Rscript|󰃬|LANG|--version
Scala|scala|󰘧|LANG|--version
Haskell|ghc|λ|LANG|--version
Elixir|elixir||LANG|--version
Erlang|erl|󰖟|LANG|-version
PowerShell 7|pwsh||SHELL|--version
Docker|docker|🐳|CONTAINER|--version
Podman|podman|POD|CONTAINER|--version
Kubernetes|kubectl|K8s|DEVOPS|version --client
Helm|helm|󱃾|DEVOPS|version --short
Terraform|terraform|󰛨|DEVOPS|--version
Ansible|ansible|󰘦|DEVOPS|--version
AWS CLI|aws|󰅟|CLOUD|--version
Azure CLI|az|󰅟|CLOUD|--version
Google Cloud|gcloud|󰅟|CLOUD|version
PostgreSQL|psql||DATABASE|--version
MySQL|mysql|󰆼|DATABASE|--version
SQLite|sqlite3|󰆼|DATABASE|--version
MongoDB Shell|mongosh|󰈸|DATABASE|--version
Redis CLI|redis-cli|󰘧|DATABASE|--version
FFmpeg|ffmpeg|󰈸|MEDIA|-version
ADB|adb|󰀲|ANDROID|version
Winget|winget|󰏗|PACKAGE|--version
Chocolatey|choco|󰏗|PACKAGE|--version
Scoop|scoop|󰏗|PACKAGE|--version
VS Code CLI|code|VS|EDITOR|--version
Cursor CLI|cursor|CU|EDITOR|--version
CURL|curl|󰖟|NETWORK|--version
Wget|wget|󰖟|NETWORK|--version
Sass|sass|󰏘|WEB|--version
Less|lessc|󰏘|WEB|--version
Angular CLI|ng|󰘦|WEB|version
Vue CLI|vue|󰐀|WEB|--version
Nest CLI|nest|󰐀|WEB|--version
Next.js CLI|next|▲|WEB|--version
Astro|astro|󰓅|WEB|--version
Webpack|webpack|󰏗|WEB|--version
ESLint|eslint|󰍉|WEB|--version
Prettier|prettier|󰏘|WEB|--version
Tailwind CSS|tailwindcss|󰖙|WEB|--help
Vercel CLI|vercel|▲|WEB|--version
Netlify CLI|netlify|󰖟|WEB|--version
Bazel|bazel|󰛨|BUILD|--version
Meson|meson|󰛨|BUILD|--version
Ant|ant|󰛨|BUILD|-version
SBT|sbt|󰘧|BUILD|--version
Cabal|cabal|λ|BUILD|--version
Stack|stack|λ|BUILD|--version
Mix|mix||BUILD|--version
Julia|julia|🔺|LANG|--version
Racket|racket|󰐀|LANG|--version
GHCup|ghcup|λ|LANG|--version
OpenSSL|openssl|󰌾|SECURITY|version
'@
    $Groups = @{}
    $Counts = @{Found=0;Missing=0;Failed=0}
    foreach ($Line in ($Rows -split "`r?`n")) {
        if (-not $Line.Trim()) { continue }
        $P = $Line -split "\|",5
        $Cmd = Get-GPDExecutable $P[1]
        $Status = "Missing"; $Version = "not installed"
        if ($Cmd) {
            $Status = "OK"; $Version = "installed"
            if ($P[4]) {
                try {
                    $ToolArgs = $P[4] -split " "
                    $VersionLines = @(& $P[1] @ToolArgs 2>&1 | Select-Object -First 1)
                    if ($LASTEXITCODE -ne 0 -and $null -ne $LASTEXITCODE) { $Status="Failed"; $Version="command returned an error" }
                    elseif ($VersionLines.Count) { $Version=$VersionLines[0].ToString().Trim(); if ($Version.Length -gt 46) { $Version=$Version.Substring(0,43)+"..." } }
                    else { $Status="Old"; $Version="version unavailable" }
                } catch { $Status="Failed"; $Version="version check failed" }
            } else { $Status="Old"; $Version="installed; version check unavailable" }
        }
        if ($Status -eq "Missing") { $Counts.Missing++ } else { $Counts.Found++ }
        if ($Status -eq "Failed") { $Counts.Failed++ }
        if (-not $Groups.ContainsKey($P[3])) { $Groups[$P[3]]=@() }
        $Groups[$P[3]] += [PSCustomObject]@{Name=$P[0];Command=$P[1];Icon=$P[2];Group=$P[3];Version=$Version;Status=$Status}
    }
    Write-GPDItem "●" "Detected" "$($Counts.Found)" "Green"
    Write-GPDItem "○" "Optional missing" "$($Counts.Missing)" "DarkGray"
    Write-GPDItem "●" "Errors" "$($Counts.Failed)" "Red"
    foreach ($GroupName in @("LANG","COMP","PKG","WEB","BUILD","CONTAINER","DEVOPS","CLOUD","DATABASE","ANDROID","MEDIA","VCS","EDITOR","SHELL","PACKAGE","NETWORK","SECURITY","SDK")) {
        if (-not $Groups.ContainsKey($GroupName)) { continue }
        Write-Host ""; Write-GPD ("  "+$GroupName) "Yellow"
        foreach ($Item in $Groups[$GroupName]) {
            $Color = switch ($Item.Status) { "OK" {"Green"} "Old" {"Yellow"} "Failed" {"Red"} default {"DarkGray"} }
            $Dot = if ($Item.Status -eq "Missing") { "○" } else { "●" }
            Write-GPD ("  {0} " -f $Item.Icon) "Cyan" -NoNewline
            Write-GPD ("{0,-21}" -f $Item.Name) "White" -NoNewline
            Write-GPD ($Dot+" ") $Color -NoNewline
            if ($Item.Status -eq "Missing") { Write-GPD "not installed · optional" "DarkGray" } else { Write-GPD $Item.Version $Color }
        }
    }
    Write-Host ""
    Write-GPD "  IDEs & EDITORS  ·  INSTALLED / OPTIONAL" "Yellow"
    $Apps = @(Get-GPDInstalledApps)
    $IDEList = @'
Visual Studio Code|Visual Studio Code|󰨞|code
Visual Studio(?! Code)|Visual Studio|󰊠|devenv
WebStorm|WebStorm|󰖟|webstorm
PyCharm|PyCharm||pycharm
IntelliJ IDEA|IntelliJ IDEA|󰌵|idea
GoLand|GoLand||goland
CLion|CLion||clion
PhpStorm|PhpStorm||phpstorm
Rider|Rider|󰏲|rider
RubyMine|RubyMine||rubymine
DataGrip|DataGrip|󰆼|datagrip
DataSpell|DataSpell|󰃬|dataspell
Fleet|Fleet|󰓅|fleet
Android Studio|Android Studio|󰚩|studio
Cursor|Cursor|󰍽|cursor
VSCodium|VSCodium|󰐱|codium
Sublime Text|Sublime Text|🟧|subl
Notepad\+\+|Notepad++|󰈙|notepad++
'@
    $Apps = @(Get-GPDInstalledApps)
    $IDEList = @'
Visual Studio Code|Visual Studio Code|󰨞|code|Microsoft.VisualStudioCode
Visual Studio(?! Code)|Visual Studio||devenv|Microsoft.VisualStudio.2022.Community
WebStorm|WebStorm|󰖟|webstorm|JetBrains.WebStorm
PyCharm|PyCharm||pycharm|JetBrains.PyCharm
IntelliJ IDEA|IntelliJ IDEA||idea|JetBrains.IntelliJIDEA.Ultimate
GoLand|GoLand||goland|JetBrains.GoLand
CLion|CLion||clion|JetBrains.CLion
PhpStorm|PhpStorm||phpstorm|JetBrains.PhpStorm
Rider|Rider|󰏲|rider|JetBrains.Rider
RubyMine|RubyMine||rubymine|JetBrains.RubyMine
DataGrip|DataGrip|󰆼|datagrip|JetBrains.DataGrip
DataSpell|DataSpell|󰃬|dataspell|JetBrains.DataSpell
Fleet|Fleet|󰓅|fleet|JetBrains.Fleet
Android Studio|Android Studio|󰚩|studio|Google.AndroidStudio
Cursor|Cursor|󰍽|cursor|Anysphere.Cursor
VSCodium|VSCodium|󰐱|codium|VSCodium.VSCodium
Sublime Text|Sublime Text|󰅖|subl|SublimeHQ.SublimeText.4
Notepad\+\+|Notepad++|󰈙|notepad++|Notepad++.Notepad++
'@
    $IDEFolders = @()
    foreach ($Root in @("$env:LOCALAPPDATA\JetBrains\Toolbox\apps", "$env:LOCALAPPDATA\Programs", "$env:ProgramFiles\JetBrains")) {
        if (Test-Path $Root) { $IDEFolders += @(Get-ChildItem -Path $Root -Directory -ErrorAction SilentlyContinue) }
    }
    foreach ($Line in ($IDEList -split "`r?`n")) {
        if (-not $Line.Trim()) { continue }
        $P = $Line -split "\|",5
        $App = $Apps | Where-Object { $_.Name -match $P[0] } | Select-Object -First 1
        $FolderHit = $IDEFolders | Where-Object { $_.Name -match $P[0] } | Select-Object -First 1
        $HasCLI = [bool](Get-GPDExecutable $P[3])
        $Installed = [bool]($App -or $FolderHit)
        $Color = if ($Installed) { "Green" } elseif ($HasCLI) { "Yellow" } else { "DarkGray" }
        $Dot = if ($Installed -or $HasCLI) { "●" } else { "○" }
        Write-GPD ("  "+$P[2]+" ") "Cyan" -NoNewline
        Write-GPD ("{0,-24}" -f $P[1]) "White" -NoNewline
        Write-GPD ($Dot+" ") $Color -NoNewline
        if ($App -and $App.Version) { Write-GPD $App.Version "DarkGray" }
        elseif ($FolderHit) { Write-GPD "local installation" "DarkGray" }
        elseif ($HasCLI) { Write-GPD "CLI detected · app location unknown" "Yellow" }
        else { Write-GPD ("not installed · winget install --id "+$P[4]+" -e") "DarkGray" }
    }
}


function Show-GPDProjectTech {
    $Files = @(Get-ChildItem -Force -File -ErrorAction SilentlyContinue)
    $Dirs = @(Get-ChildItem -Force -Directory -ErrorAction SilentlyContinue | Select-Object -ExpandProperty Name)
    $Detected = @()
    $Checks = @(
        @{Name="HTML";Icon="󰖟";Files=@("*.html","*.htm")},
        @{Name="CSS";Icon="󰏘";Files=@("*.css")},
        @{Name="Sass / SCSS";Icon="󰏘";Files=@("*.scss","*.sass")},
        @{Name="JavaScript";Icon="🟨";Files=@("*.js","*.mjs","*.cjs")},
        @{Name="TypeScript";Icon="";Files=@("*.ts","*.tsx")},
        @{Name="React";Icon="⚛️";Files=@("*.jsx","*.tsx")},
        @{Name="Vue";Icon="󰐀";Files=@("*.vue")},
        @{Name="Svelte";Icon="🧡";Files=@("*.svelte")},
        @{Name="Angular";Icon="󰘦";Files=@("angular.json")},
        @{Name="Python";Icon="";Files=@("*.py","pyproject.toml","requirements.txt")},
        @{Name="Java";Icon="";Files=@("*.java","pom.xml")},
        @{Name="Kotlin";Icon="";Files=@("*.kt","*.kts")},
        @{Name="C / C++";Icon="";Files=@("*.c","*.cpp","*.h","*.hpp")},
        @{Name="C# / .NET";Icon="";Files=@("*.cs","*.csproj","*.sln")},
        @{Name="Rust";Icon="";Files=@("*.rs","Cargo.toml")},
        @{Name="Go";Icon="";Files=@("*.go","go.mod")},
        @{Name="PHP";Icon="";Files=@("*.php","composer.json")},
        @{Name="Ruby";Icon="";Files=@("*.rb","Gemfile")},
        @{Name="Dart / Flutter";Icon="";Files=@("*.dart","pubspec.yaml")},
        @{Name="Swift";Icon="";Files=@("*.swift","Package.swift")},
        @{Name="Docker";Icon="";Files=@("Dockerfile","docker-compose.yml","compose.yaml")},
        @{Name="SQL";Icon="󰆼";Files=@("*.sql")},
        @{Name="PowerShell";Icon="";Files=@("*.ps1","*.psm1")},
        @{Name="Shell";Icon="⌨️";Files=@("*.sh","*.bash")}
    )
    foreach ($Check in $Checks) {
        $Match = $false
        foreach ($Pattern in $Check.Files) {
            if ($Files | Where-Object { $_.Name -like $Pattern } | Select-Object -First 1) { $Match=$true; break }
        }
        if ($Match) { $Detected += $Check }
    }
    if ($Dirs -contains "node_modules") { $Detected += @{Name="Node.js dependencies";Icon=""} }
    if ($Dirs -contains ".git") { $Detected += @{Name="Git repository";Icon=""} }
    if ($Files.Count -gt 0 -or $Dirs.Count -gt 0) {
        Write-GPDTitle "▣" "TECHNOLOGIES IN CURRENT PROJECT" "Cyan"
        if ($Detected.Count -eq 0) { Write-GPD "  No known project technologies detected in this directory." "DarkGray" }
        foreach ($Item in $Detected) {
            Write-GPD ("  [{0}]" -f $Item.Icon) "Cyan" -NoNewline
            Write-GPD $Item.Name "White"
        }
    }
}

function Show-GPDInstalledApps {
    $Apps = @(Get-GPDInstalledApps)
    Write-GPDTitle "[APP]" "INSTALLED WINDOWS APPLICATIONS" "Yellow"
    Write-GPDItem "[#]" "Applications" "$($Apps.Count)"
    Write-GPD "  [CLI] = command available in this terminal; [APP] = installed desktop application only." "DarkGray"

    $Shown = $Apps
    foreach ($App in $Shown) {
        $Name = $App.Name
        $Version = if ($App.Version) { $App.Version } else { "version unknown" }
        $Command = $null
        $KnownApps = @(
            @{ Pattern = "Git"; Command = "git" },
            @{ Pattern = "Python"; Command = "python" },
            @{ Pattern = "Node.js|NodeJS"; Command = "node" },
            @{ Pattern = "Visual Studio Code|VS Code"; Command = "code" },
            @{ Pattern = "PowerShell 7"; Command = "pwsh" },
            @{ Pattern = "Docker"; Command = "docker" },
            @{ Pattern = "CMake"; Command = "cmake" },
            @{ Pattern = "FFmpeg"; Command = "ffmpeg" },
            @{ Pattern = "PHP"; Command = "php" },
            @{ Pattern = "Go Programming Language|Golang"; Command = "go" },
            @{ Pattern = "Rust"; Command = "rustc" },
            @{ Pattern = "Java"; Command = "java" },
            @{ Pattern = "7-Zip"; Command = "7z" },
            @{ Pattern = "OpenSSH"; Command = "ssh" }
        )
        foreach ($Known in $KnownApps) {
            if ($Name -match $Known.Pattern -and (Get-GPDCommand $Known.Command)) {
                $Command = $Known.Command
                break
            }
        }

        Write-GPD "  [APP] " "Yellow" -NoNewline
        Write-GPD ("{0,-43}" -f $Name) "White" -NoNewline
        if ($Command) {
            Write-GPD "[CLI:$Command] " "Green" -NoNewline
        }
        Write-GPD $Version "DarkGray"
    }
}

function Show-GPDExtraHardware {
    Write-GPDTitle "[HW]" "EXTRA HARDWARE DETAILS" "Blue"

    $Computer = Get-CimInstance Win32_ComputerSystem -ErrorAction SilentlyContinue
    $OS = Get-GPDOS
    $Disks = Get-CimInstance Win32_DiskDrive -ErrorAction SilentlyContinue
    $Network = Get-NetAdapter -ErrorAction SilentlyContinue | Where-Object Status -eq "Up"
    $Battery = Get-CimInstance Win32_Battery -ErrorAction SilentlyContinue
    $MemoryArrays = Get-CimInstance Win32_PhysicalMemoryArray -ErrorAction SilentlyContinue
    $MemoryModules = Get-CimInstance Win32_PhysicalMemory -ErrorAction SilentlyContinue
    $CPUInfo = Get-CimInstance Win32_Processor -ErrorAction SilentlyContinue | Select-Object -First 1

    if ($Computer) {
        Write-GPDItem "[SYS]" "System type" $Computer.SystemType
        Write-GPDItem "[SYS]" "Domain" $Computer.Domain
        Write-GPDItem "[SYS]" "Workgroup" $Computer.Workgroup
    }

    if ($MemoryArrays) { Write-GPDItem "[RAM]" "Memory slots" "$($MemoryModules.Count) installed / $($MemoryArrays[0].MemoryDevices) supported" }
    foreach ($Module in $MemoryModules) {
        $Capacity = [Math]::Round($Module.Capacity / 1GB, 1)
        Write-GPDItem "[RAM]" "Memory module" "$Capacity GB — $($Module.Manufacturer) $($Module.Speed) MHz"
    }
    if ($CPUInfo) {
        Write-GPDItem "[CPU]" "L2 cache" "$($CPUInfo.L2CacheSize) KB"
        Write-GPDItem "[CPU]" "L3 cache" "$($CPUInfo.L3CacheSize) KB"
    }

    foreach ($Disk in $Disks) {
        $Size = if ($Disk.Size) { "{0:N1} GB" -f ($Disk.Size / 1GB) } else { "Unknown" }
        Write-GPDItem "[SSD]" "Physical disk" "$($Disk.Model) — $Size"
        Write-GPDItem "[SSD]" "Bus / media" "$($Disk.InterfaceType) / $($Disk.MediaType)"
    }

    foreach ($Adapter in $Network) {
        Write-GPDItem "[NET]" "Link speed" "$($Adapter.Name): $($Adapter.LinkSpeed)"
        Write-GPDItem "[NET]" "MAC address" "$($Adapter.Name): $($Adapter.MacAddress)"
    }

    foreach ($Item in $Battery) {
        Write-GPDItem "[BAT]" "Battery" "$($Item.EstimatedChargeRemaining)%"
        Write-GPDItem "[BAT]" "Status" "$($Item.BatteryStatus)"
    }

    if ($OS) {
        Write-GPDItem "[OS]" "Page file" ("{0:N1} GB" -f ($OS.SizeStoredInPagingFiles / 1MB))
    }
}

function Show-GPDSystemHealth {
    Write-GPDTitle "[CHK]" "SYSTEM QUICK CHECK" "Green"
    $Checks = @(
        @{ Name = "PowerShell"; Test = [bool](Get-Command powershell -ErrorAction SilentlyContinue) },
        @{ Name = "Git"; Test = [bool](Get-GPDCommand git) },
        @{ Name = "Winget"; Test = [bool](Get-GPDCommand winget) },
        @{ Name = "Internet"; Test = [bool](Test-Connection -ComputerName 1.1.1.1 -Count 1 -Quiet -ErrorAction SilentlyContinue) },
        @{ Name = "Windows Update service"; Test = ((Get-Service wuauserv -ErrorAction SilentlyContinue).Status -ne $null) }
    )

    foreach ($Check in $Checks) {
        if ($Check.Test) {
            Write-GPD "  [OK] " "Green" -NoNewline
            Write-GPD $Check.Name "White"
        } else {
            Write-GPD "  [--] " "DarkGray" -NoNewline
            Write-GPD $Check.Name "DarkGray"
        }
    }
}

function Invoke-GPDSpeedtest {
    Write-GPDTitle "[NET]" "GERMAN SPEEDTEST" "Cyan"

    $Speedtest = Get-GPDExecutable "speedtest"
    if ($Speedtest) {
        Write-GPD "  Using installed Speedtest CLI..." "DarkGray"
        & $Speedtest.Source
        return
    }

    Write-GPD "  Testing connection via Cloudflare endpoints..." "DarkGray"
    try {
        $Handler = New-Object System.Net.Http.HttpClientHandler
        $Client = [System.Net.Http.HttpClient]::new($Handler)
        $Client.Timeout = [TimeSpan]::FromSeconds(60)

        $PingWatch = [System.Diagnostics.Stopwatch]::StartNew()
        $PingResponse = $Client.GetAsync("https://speed.cloudflare.com/__down?bytes=100000").GetAwaiter().GetResult()
        $PingResponse.EnsureSuccessStatusCode()
        $null = $PingResponse.Content.ReadAsByteArrayAsync().GetAwaiter().GetResult()
        $PingWatch.Stop()
        $PingMs = $PingWatch.Elapsed.TotalMilliseconds

        $DownloadBytes = 25000000
        $DownloadURL = "https://speed.cloudflare.com/__down?bytes=$DownloadBytes"
        $Watch = [System.Diagnostics.Stopwatch]::StartNew()
        $Response = $Client.GetAsync($DownloadURL).GetAwaiter().GetResult()
        $Response.EnsureSuccessStatusCode()
        $Data = $Response.Content.ReadAsByteArrayAsync().GetAwaiter().GetResult()
        $Watch.Stop()
        $DownloadMbps = ($Data.Length * 8 / 1000000) / $Watch.Elapsed.TotalSeconds

        $UploadBytes = 8000000
        $Payload = New-Object byte[] $UploadBytes
        $Random = New-Object System.Random
        $Random.NextBytes($Payload)
        $Content = [System.Net.Http.ByteArrayContent]::new($Payload)
        $Watch.Restart()
        $UploadResponse = $Client.PostAsync("https://speed.cloudflare.com/__up", $Content).GetAwaiter().GetResult()
        $UploadResponse.EnsureSuccessStatusCode()
        $Watch.Stop()
        $UploadMbps = ($UploadBytes * 8 / 1000000) / $Watch.Elapsed.TotalSeconds

        Write-GPDItem "[DOWN]" "Download" ("{0:N2} Mbps" -f $DownloadMbps) "Green"
        Write-GPDItem "[UP]" "Upload" ("{0:N2} Mbps" -f $UploadMbps) "Green"
        Write-GPDItem "[PING]" "Latency" ("{0:N0} ms" -f $PingMs)
        Write-GPD "  Test server: Cloudflare. Results depend on route, Wi-Fi and server load." "DarkGray"
    }
    catch {
        Write-GPD "  Speedtest failed: $($_.Exception.Message)" "Red"
        Write-GPD "  Optional: install Ookla Speedtest CLI and run 'speedtest'." "DarkGray"
    }
    finally {
        if ($Client) { $Client.Dispose() }
        if ($Handler) { $Handler.Dispose() }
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
    Show-GPDProjectTech
    Show-GPDExtraHardware
    Show-GPDInstalledApps
    Show-GPDProcesses
    Show-GPDDirectory
    Show-GPDSystemHealth

    Write-Host ""
    Write-GPDLine
    Write-GPD "  GERMAN-GPD TERMINAL 4.2" "Cyan" -NoNewline
    Write-GPD "  |  READY" "Green"
    Write-GPD "  Type " "DarkGray" -NoNewline
    Write-GPD "help-gpd" "White" -NoNewline
    Write-GPD " for commands. Use fl to redraw this dashboard." "DarkGray"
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


function speedtest { Invoke-GPDSpeedtest }
function apps { Show-GPDInstalledApps }
function doctor { Show-GPDSystemHealth }
function sysinfo { Show-GPDExtraHardware; Show-GPDSystem }
function wifi { netsh wlan show interfaces }
function services { Get-Service | Sort-Object Status,DisplayName | Format-Table Status,Name,DisplayName -AutoSize }
function startup { Get-CimInstance Win32_StartupCommand | Select-Object Name,Command,Location,User | Format-Table -AutoSize }
function envs { Get-ChildItem Env: | Sort-Object Name | Format-Table -AutoSize }
function ipconfigall { ipconfig /all }
function flushdns { Clear-DnsClientCache; Write-GPD "DNS cache cleared." "Green" }
function publicip { Invoke-RestMethod "https://api.ipify.org"; Write-Host "" }

# ================================================================
#  HELP
# ================================================================

function help-gpd {
    Write-Host ""

    Write-GPD "  GERMAN-GPD TERMINAL 4.2" "Cyan"
    Write-GPDLine

    Write-GPD "  SYSTEM" "Yellow"
    Write-GPD "  fl / fetch      Full dashboard" "White"
    Write-GPD "  sys             Windows information" "White"
    Write-GPD "  cpu / gpu       Processor / graphics" "White"
    Write-GPD "  ram / disk      Memory / storage" "White"
    Write-GPD "  net / myip      Network information" "White"
    Write-GPD "  hw / monitor    Hardware / monitors" "White"
    Write-GPD "  proc            Top processes" "White"
    Write-GPD "  apps            Installed applications" "White"
    Write-GPD "  speedtest       Internet speed test" "White"
    Write-GPD "  doctor          System quick check" "White"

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
    Write-GPD "  wifi            Wi-Fi status" "White"
    Write-GPD "  services        Windows services" "White"
    Write-GPD "  startup         Startup applications" "White"
    Write-GPD "  envs            Environment variables" "White"
    Write-GPD "  flushdns        Clear DNS cache" "White"
    Write-GPD "  publicip        Public IP address" "White"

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