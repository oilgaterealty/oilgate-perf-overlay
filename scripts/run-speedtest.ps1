param([string]$LogPath = "")
$ErrorActionPreference = "Stop"
if (-not $LogPath) {
    $here = Split-Path -Parent $MyInvocation.MyCommand.Path
    if ((Split-Path -Leaf $here) -eq "scripts" -and (Split-Path -Leaf (Split-Path -Parent $here)) -eq "@Resources") {
        $stateDir = Join-Path (Split-Path -Parent $here) "state"
    } else {
        $stateDir = Join-Path (Split-Path -Parent $here) "Skins\OilgatePerf\@Resources\state"
    }
    New-Item -ItemType Directory -Path $stateDir -Force | Out-Null
    $LogPath = Join-Path $stateDir "speedtest.log"
}
$c = New-Object System.Net.Http.HttpClient
$c.Timeout = [TimeSpan]::FromSeconds(25)
$c.DefaultRequestHeaders.UserAgent.ParseAdd("OilgatePerf-Speedtest/1.0")
$pings = @()
for ($i = 0; $i -lt 3; $i++) {
    $sw = [System.Diagnostics.Stopwatch]::StartNew()
    $null = $c.GetByteArrayAsync("https://speed.cloudflare.com/__down?bytes=0").GetAwaiter().GetResult()
    $sw.Stop(); $pings += $sw.Elapsed.TotalMilliseconds
}
$pingMs = [math]::Round(($pings | Measure-Object -Average).Average, 1)
$sw = [System.Diagnostics.Stopwatch]::StartNew()
$data = $c.GetByteArrayAsync("https://speed.cloudflare.com/__down?bytes=10000000").GetAwaiter().GetResult()
$sw.Stop()
$downMbps = [math]::Round((($data.Length * 8.0) / $sw.Elapsed.TotalSeconds) / 1000000.0, 1)
$up = New-Object byte[] 2000000
$sw = [System.Diagnostics.Stopwatch]::StartNew()
$null = $c.PostAsync("https://speed.cloudflare.com/__up", (New-Object System.Net.Http.ByteArrayContent (,$up))).GetAwaiter().GetResult()
$sw.Stop()
$upMbps = [math]::Round((($up.Length * 8.0) / $sw.Elapsed.TotalSeconds) / 1000000.0, 1)
$c.Dispose()
$entry = [ordered]@{ ts=(Get-Date).ToString("o"); downMbps=$downMbps; upMbps=$upMbps; pingMs=$pingMs; source="cloudflare" } | ConvertTo-Json -Compress
Add-Content -LiteralPath $LogPath -Value $entry -Encoding UTF8
Write-Output "OK down=$downMbps up=$upMbps ping=$pingMs"
