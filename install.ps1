<#
.SYNOPSIS
    1-click installer for OilgatePerf (Windows 11 Rainmeter performance + optional AI usage overlay).
.DESCRIPTION
    Detects an existing Rainmeter installation (or installs Rainmeter via winget),
    stops Rainmeter cleanly before editing Rainmeter.ini, copies the OilgatePerf skins,
    enables [OilgatePerf\TopBar] with ClickThrough=0 and Draggable=1, and launches Rainmeter.
#>
param(
    [string]$SkinsDir = "",
    [string]$RainmeterExe = "",
    [switch]$SkipLaunch
)

$ErrorActionPreference = "Stop"
$RepoRoot = Split-Path -Parent $MyInvocation.MyCommand.Path
$SourceSkin = Join-Path $RepoRoot "Skins\OilgatePerf"

if (-not (Test-Path $SourceSkin)) {
    throw "Could not find Skins\OilgatePerf next to install.ps1."
}

# 1. Locate or install Rainmeter
if (-not $RainmeterExe) {
    $candidates = @(
        "$env:ProgramFiles\Rainmeter\Rainmeter.exe",
        "${env:ProgramFiles(x86)}\Rainmeter\Rainmeter.exe",
        "$env:LOCALAPPDATA\Programs\Rainmeter\Rainmeter.exe"
    )
    $RainmeterExe = $candidates | Where-Object { Test-Path $_ } | Select-Object -First 1
}

if (-not $RainmeterExe) {
    Write-Host "Rainmeter not found. Installing via winget..." -ForegroundColor Cyan
    if (Get-Command winget -ErrorAction SilentlyContinue) {
        winget install --id Rainmeter.Rainmeter --exact --silent --accept-package-agreements --accept-source-agreements
        $RainmeterExe = "$env:ProgramFiles\Rainmeter\Rainmeter.exe"
    }
    if (-not (Test-Path $RainmeterExe)) {
        throw "Rainmeter is not installed and automatic winget install did not complete. Install Rainmeter from https://www.rainmeter.net/ and re-run install.ps1."
    }
}

# 2. Resolve Skins directory and Rainmeter.ini path
$rmDir = Split-Path -Parent $RainmeterExe
$portableIni = Join-Path $rmDir "Rainmeter.ini"
if (Test-Path $portableIni) {
    $IniPath = $portableIni
    if (-not $SkinsDir) { $SkinsDir = Join-Path $rmDir "Skins" }
} else {
    $IniPath = Join-Path $env:APPDATA "Rainmeter\Rainmeter.ini"
    if (-not $SkinsDir) { $SkinsDir = Join-Path ([Environment]::GetFolderPath("MyDocuments")) "Rainmeter\Skins" }
}

# 3. Stop Rainmeter cleanly BEFORE editing Rainmeter.ini (prevents Rainmeter overwriting config on exit)
$running = Get-Process -Name Rainmeter -ErrorAction SilentlyContinue
if ($running) {
    Write-Host "Stopping running Rainmeter instance cleanly..." -ForegroundColor Yellow
    $running | Stop-Process -Force
    Start-Sleep -Milliseconds 1200
}

# 4. Copy OilgatePerf skins (preserve existing Variables.inc if user already customized it)
New-Item -ItemType Directory -Path $SkinsDir -Force | Out-Null
$DestSkin = Join-Path $SkinsDir "OilgatePerf"
$ExistingVars = Join-Path $DestSkin "@Resources\Variables.inc"
$SavedVars = $null
if (Test-Path $ExistingVars) {
    $SavedVars = Get-Content -LiteralPath $ExistingVars -Raw
}

Copy-Item -LiteralPath $SourceSkin -Destination $SkinsDir -Recurse -Force
if ($SavedVars) {
    Set-Content -LiteralPath $ExistingVars -Value $SavedVars -Encoding UTF8 -NoNewline
}

# 5. Ensure [OilgatePerf\TopBar] is active, draggable, and NOT click-through in Rainmeter.ini
New-Item -ItemType Directory -Path (Split-Path -Parent $IniPath) -Force | Out-Null
$iniText = if (Test-Path $IniPath) { Get-Content -LiteralPath $IniPath -Raw } else { "[Rainmeter]`r`nLogging=1`r`nLanguage=1033`r`n" }

$topBarBlock = @"
[OilgatePerf\TopBar]
Active=1
WindowX=240
WindowY=24
SavePosition=1
AlwaysOnTop=2
Draggable=1
SnapEdges=1
KeepOnScreen=1
ClickThrough=0
LoadOrder=0
"@

if ($iniText -match '(?ms)^\[OilgatePerf\\TopBar\].*?(?=\r?\n\[|\z)') {
    $iniText = [regex]::Replace($iniText, '(?ms)^\[OilgatePerf\\TopBar\].*?(?=\r?\n\[|\z)', $topBarBlock)
} else {
    $iniText = $iniText.TrimEnd() + "`r`n`r`n" + $topBarBlock + "`r`n"
}
[System.IO.File]::WriteAllText($IniPath, $iniText, (New-Object System.Text.UTF8Encoding($false)))

Write-Host "Installed OilgatePerf to: $DestSkin" -ForegroundColor Green
Write-Host "Updated Rainmeter config: $IniPath (ClickThrough=0, Draggable=1)" -ForegroundColor Green

# 6. Launch Rainmeter
if (-not $SkipLaunch) {
    Start-Process -FilePath $RainmeterExe -WorkingDirectory $rmDir
    Write-Host "Rainmeter launched! Drag the OilgatePerf TopBar anywhere on your screen." -ForegroundColor Cyan
}
