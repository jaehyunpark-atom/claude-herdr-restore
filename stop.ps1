# Save every running Claude session, then stop herdr.
$ErrorActionPreference = 'Stop'

function Find-Hc {
    $cmd = Get-Command hc -ErrorAction SilentlyContinue
    if ($cmd) { return $cmd.Source }
    $candidate = Join-Path $env:LOCALAPPDATA 'Programs\herdr-core\hc.exe'
    if (Test-Path $candidate) { return $candidate }
    throw 'hc.exe not found (is herdr installed?)'
}

$hc = Find-Hc
& (Join-Path $PSScriptRoot 'snapshot.ps1')
if (-not $?) { throw 'snapshot failed, herdr was NOT stopped' }

Get-Process -Name 'herdr-app' -ErrorAction SilentlyContinue | Stop-Process
& $hc server stop
Write-Host 'herdr stopped. After starting it again, run restore.ps1'
