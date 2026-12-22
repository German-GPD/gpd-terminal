$ErrorActionPreference = "Stop"

$Repo = "German-GPD/gpd-terminal"
$Branch = "feature/rust-core"
$InstallDir = Join-Path $env:LOCALAPPDATA "Programs\GPD\bin"
$ApiHeaders = @{ "Accept" = "application/vnd.github+json"; "User-Agent" = "GPD-Terminal-Installer" }

Write-Host ""
Write-Host "  GPD TERMINAL" -ForegroundColor Cyan
Write-Host "  Windows installer" -ForegroundColor DarkGray
Write-Host ""

try {
    $runsUrl = "https://api.github.com/repos/$Repo/actions/runs?branch=$Branch&status=success&per_page=20"
    $runs = Invoke-RestMethod -Uri $runsUrl -Headers $ApiHeaders
    $run = $runs.workflow_runs | Where-Object { $_.path -eq ".github/workflows/ci.yml" -and $_.conclusion -eq "success" } | Select-Object -First 1
    if (-not $run) { throw "No successful build is available yet. Check https://github.com/$Repo/actions" }

    $artifactsUrl = "https://api.github.com/repos/$Repo/actions/runs/$($run.id)/artifacts"
    $artifacts = Invoke-RestMethod -Uri $artifactsUrl -Headers $ApiHeaders
    $artifact = $artifacts.artifacts | Where-Object { $_.name -eq "gpd-windows-x86_64" -and -not $_.expired } | Select-Object -First 1
    if (-not $artifact) { throw "The latest successful build has no Windows artifact. Check https://github.com/$Repo/actions/runs/$($run.id)" }
} catch {
    throw "Could not locate a downloadable GPD build. $($_.Exception.Message)"
}

New-Item -ItemType Directory -Force -Path $InstallDir | Out-Null
$tempDir = Join-Path $env:TEMP ("gpd-" + [guid]::NewGuid().ToString("N"))
$zipPath = Join-Path $tempDir "gpd.zip"
New-Item -ItemType Directory -Force -Path $tempDir | Out-Null

try {
    Write-Host "Downloading build $($run.run_number)..." -ForegroundColor Cyan
    $downloadUrl = "https://api.github.com/repos/$Repo/actions/artifacts/$($artifact.id)/zip"
    Invoke-WebRequest -UseBasicParsing -Uri $downloadUrl -Headers $ApiHeaders -OutFile $zipPath

    if ($artifact.digest -and $artifact.digest.StartsWith("sha256:")) {
        $expectedHash = $artifact.digest.Substring(7).ToUpperInvariant()
        $actualHash = (Get-FileHash -LiteralPath $zipPath -Algorithm SHA256).Hash.ToUpperInvariant()
        if ($actualHash -ne $expectedHash) { throw "Artifact SHA-256 verification failed. Installation was cancelled." }
    }
    Expand-Archive -LiteralPath $zipPath -DestinationPath $tempDir -Force

    $binary = Join-Path $tempDir "gpd.exe"
    if (-not (Test-Path $binary)) { throw "The downloaded artifact does not contain gpd.exe." }

    $destination = Join-Path $InstallDir "gpd.exe"
    Copy-Item -LiteralPath $binary -Destination $destination -Force
} finally {
    Remove-Item $tempDir -Recurse -Force -ErrorAction SilentlyContinue
}

$userPath = [Environment]::GetEnvironmentVariable("Path", "User")
$pathEntries = @()
if ($userPath) { $pathEntries = $userPath -split ";" }
if ($pathEntries -notcontains $InstallDir) {
    $newPath = (@($pathEntries | Where-Object { $_ }) + $InstallDir) -join ";"
    [Environment]::SetEnvironmentVariable("Path", $newPath, "User")
}
if (($env:Path -split ";") -notcontains $InstallDir) { $env:Path = "$env:Path;$InstallDir" }

Write-Host ""
Write-Host "GPD Terminal installed successfully." -ForegroundColor Green
Write-Host "Location: $destination"
Write-Host "Build:    $($run.head_sha.Substring(0, 7))"
Write-Host ""
Write-Host "Try: gpd --help"
Write-Host "     gpd"
