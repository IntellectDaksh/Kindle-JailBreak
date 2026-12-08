<#
.SYNOPSIS
    USB Auto-Stager for Jailbroken Kindles (Windows).
    Detects mounted Kindle over USB, installs latest KOReader release, and copies e-ink dashboard.
#>
param(
    [switch]$SkipKOReader
)

$ErrorActionPreference = "Stop"

function Find-KindleDrive {
    $drives = Get-PSDrive -PSProvider FileSystem | Where-Object { $_.Root -match '^[A-Z]:\\$' }
    foreach ($d in $drives) {
        $hasDocs = Test-Path (Join-Path $d.Root "documents")
        $hasSys  = Test-Path (Join-Path $d.Root "system")
        if ($hasDocs -and $hasSys) {
            return $d.Root
        }
    }
    return $null
}

Write-Host "=== Kindle USB Auto-Setup ===" -ForegroundColor Cyan
Write-Host "Waiting for Kindle USB connection (plug in Kindle with a data cable)..."

$kindleRoot = $null
while (-not $kindleRoot) {
    $kindleRoot = Find-KindleDrive
    if (-not $kindleRoot) {
        Start-Sleep -Seconds 2
    }
}

Write-Host "[OK] Kindle detected at: $kindleRoot" -ForegroundColor Green

if (-not $SkipKOReader) {
    Write-Host "Fetching latest KOReader release metadata..."
    $release = Invoke-RestMethod -Uri "https://api.github.com/repos/koreader/koreader/releases/latest" -Headers @{ "User-Agent" = "kindle-jailbreak-guide" }
    $asset = $release.assets | Where-Object { $_.name -match '^koreader-kindlepw2-.*\.zip$' } | Select-Object -First 1
    if (-not $asset) {
        $asset = $release.assets | Where-Object { $_.name -match '^koreader-kindle.*\.zip$' } | Select-Object -First 1
    }

    if ($asset) {
        $tempZip = Join-Path $env:TEMP $asset.name
        Write-Host "Downloading $($asset.name)..."
        Invoke-WebRequest -Uri $asset.browser_download_url -OutFile $tempZip
        Write-Host "Extracting KOReader to $kindleRoot..."
        Expand-Archive -Path $tempZip -DestinationPath $kindleRoot -Force
        Remove-Item $tempZip -Force -ErrorAction SilentlyContinue
        Write-Host "[OK] KOReader installed." -ForegroundColor Green
    } else {
        Write-Warning "Could not locate Kindle zip in latest KOReader release. Download manually from koreader.rocks."
    }
}

$dashSrc = Join-Path $PSScriptRoot "dashboard\index.html"
$dashDestDir = Join-Path $kindleRoot "documents\dashboard"
if (Test-Path $dashSrc) {
    New-Item -ItemType Directory -Path $dashDestDir -Force | Out-Null
    Copy-Item -Path $dashSrc -Destination (Join-Path $dashDestDir "index.html") -Force
    Write-Host "[OK] E-Ink Dashboard copied to $dashDestDir\index.html" -ForegroundColor Green
}

Write-Host ""
Write-Host "Next steps on your Kindle:" -ForegroundColor Yellow
Write-Host "  1. Safely eject Kindle from Windows."
Write-Host "  2. Keep Airplane Mode ON until OTA blocker is active."
Write-Host "  3. Open KUAL -> KOReader (or load dashboard/index.html in browser)."
