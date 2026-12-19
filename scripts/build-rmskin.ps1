<#
.SYNOPSIS
    Builds dist\OilgatePerf.rmskin (a double-click Rainmeter skin package).
#>
$ErrorActionPreference = "Stop"
$RepoRoot = Split-Path -Parent (Split-Path -Parent $MyInvocation.MyCommand.Path)
$Stage = Join-Path $env:TEMP ("oilgateperf-rmskin-" + [guid]::NewGuid().ToString("N"))
$OutFile = Join-Path $RepoRoot "dist\OilgatePerf.rmskin"

New-Item -ItemType Directory -Path "$Stage\Skins" -Force | Out-Null
Copy-Item -LiteralPath (Join-Path $RepoRoot "Skins\OilgatePerf") -Destination "$Stage\Skins" -Recurse -Force
Get-ChildItem -LiteralPath $Stage -Recurse -Force | Where-Object { $_.Name -eq '__pycache__' -or $_.Name -like '*.bak*' } | Remove-Item -Recurse -Force -ErrorAction SilentlyContinue

@"
[rmskin]
Name=OilgatePerf
Author=Oilgate
Version=2.8.0
LoadType=Skin
Load=OilgatePerf\TopBar\TopBar.ini
MinimumRainmeter=4.5.0
MinimumWindows=10.0
"@ | Set-Content -LiteralPath "$Stage\RMSKIN.ini" -Encoding ASCII

New-Item -ItemType Directory -Path (Split-Path -Parent $OutFile) -Force | Out-Null
if (Test-Path $OutFile) { Remove-Item -LiteralPath $OutFile -Force }

Add-Type -AssemblyName System.IO.Compression.FileSystem
[System.IO.Compression.ZipFile]::CreateFromDirectory($Stage, $OutFile, [System.IO.Compression.CompressionLevel]::Optimal, $false)
Remove-Item -LiteralPath $Stage -Recurse -Force

$sizeKB = [math]::Round((Get-Item -LiteralPath $OutFile).Length / 1KB, 1)
Write-Output "Built $OutFile ($sizeKB KB)"
