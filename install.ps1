$ErrorActionPreference = "Stop"

$Repo = "German-GPD/gpd-terminal"
$InstallDir = Join-Path $env:LOCALAPPDATA "Programs\GPD\bin"
$AssetName = "gpd-windows-x86_64.exe"
$ApiHeaders = @{ "Accept" = "application/vnd.github+json"; "User-Agent" = "GPD-Terminal-Installer" }

Write-Host ""
Write-Host "  GPD TERMINAL" -ForegroundColor Cyan
Write-Host "  Windows installer" -ForegroundColor DarkGray
Write-Host ""

try {
    $release = Invoke-RestMethod -Uri "https://api.github.com/repos/$Repo/releases/latest" -Headers $ApiHeaders
} catch {
    throw "No published GPD Terminal release was found. Check https://github.com/$Repo/releases"
}

$asset = $release.assets | Where-Object { $_.name -eq $AssetName } | Select-Object -First 1
if (-not $asset) {
    throw "The latest release does not contain $AssetName."
}

New-Item -ItemType Directory -Force -Path $InstallDir | Out-Null
$temporaryFile = Join-Path $env:TEMP ("gpd-" + [guid]::NewGuid().ToString("N") + ".exe")

try {
    Write-Host "Downloading $($release.tag_name)..." -ForegroundColor Cyan
    Invoke-WebRequest -Uri $asset.browser_download_url -OutFile $temporaryFile

    $expectedHash = $null
    $checksumAsset = $release.assets | Where-Object { $_.name -eq "SHA256SUMS.txt" } | Select-Object -First 1
    if ($checksumAsset) {
        $checksums = Join-Path $env:TEMP ("gpd-checksums-" + [guid]::NewGuid().ToString("N") + ".txt")
        try {
            Invoke-WebRequest -Uri $checksumAsset.browser_download_url -OutFile $checksums
            $line = Get-Content $checksums | Where-Object { $_ -match [regex]::Escape($AssetName) } | Select-Object -First 1
            if ($line -match '^([a-fA-F0-9]{64})\s+\*?(.+)$') { $expectedHash = $Matches[1] }
        } finally {
            Remove-Item $checksums -Force -ErrorAction SilentlyContinue
        }
    }

    if ($expectedHash) {
        $actualHash = (Get-FileHash -Path $temporaryFile -Algorithm SHA256).Hash
        if ($actualHash -ne $expectedHash) {
            throw "SHA-256 verification failed. The downloaded file was not installed."
        }
    }

    $destination = Join-Path $InstallDir "gpd.exe"
    Move-Item -Path $temporaryFile -Destination $destination -Force
} finally {
    Remove-Item $temporaryFile -Force -ErrorAction SilentlyContinue
}

$userPath = [Environment]::GetEnvironmentVariable("Path", "User")
$pathEntries = @()
if ($userPath) { $pathEntries = $userPath -split ";" }
if ($pathEntries -notcontains $InstallDir) {
    $newPath = (@($pathEntries | Where-Object { $_ }) + $InstallDir) -join ";"
    [Environment]::SetEnvironmentVariable("Path", $newPath, "User")
}

$currentEntries = $env:Path -split ";"
if ($currentEntries -notcontains $InstallDir) { $env:Path = "$env:Path;$InstallDir" }

Write-Host ""
Write-Host "GPD Terminal installed successfully." -ForegroundColor Green
Write-Host "Location: $destination"
Write-Host "Version:  $($release.tag_name)"
Write-Host ""
Write-Host "Try: gpd"
Write-Host "     gpd packages"
Write-Host "     gpd --help"
