# Record every Claude session currently running in a herdr terminal (no restart needed).
# Maps terminal -> claude.exe pid -> ~/.claude/sessions/<pid>.json (has sessionId, name).
$ErrorActionPreference = 'Stop'

function Find-Hc {
    $cmd = Get-Command hc -ErrorAction SilentlyContinue
    if ($cmd) { return $cmd.Source }
    $candidate = Join-Path $env:LOCALAPPDATA 'Programs\herdr-core\hc.exe'
    if (Test-Path $candidate) { return $candidate }
    throw 'hc.exe not found (is herdr installed?)'
}

$hc = Find-Hc
$stateFile = Join-Path $PSScriptRoot 'state.json'
$sessionDir = Join-Path $env:USERPROFILE '.claude\sessions'

$state = @{}
if (Test-Path $stateFile) {
    foreach ($p in ([IO.File]::ReadAllText($stateFile, [Text.Encoding]::UTF8) | ConvertFrom-Json).PSObject.Properties) { $state[$p.Name] = $p.Value }
}

$terminals = ((& $hc ls | Out-String) | ConvertFrom-Json).terminals
foreach ($t in $terminals) {
    if ($t.agent -ne 'claude-code') { continue }
    $info = (& $hc get $t.address --json | Out-String) | ConvertFrom-Json
    $pidFile = if ($info.foreground) { Join-Path $sessionDir "$($info.foreground.pid).json" } else { $null }
    if (-not $pidFile -or -not (Test-Path $pidFile)) { Write-Host "skip   $($t.address): no session file"; continue }

    # The file can be invalid JSON (machine-name encoding glitch), so pull fields by regex.
    $raw = [IO.File]::ReadAllText($pidFile, [Text.Encoding]::UTF8)
    $sessionId = [regex]::Match($raw, '"sessionId":"([^"]+)"').Groups[1].Value
    $cwd = [regex]::Match($raw, '"cwd":"((?:[^"\\]|\\.)*)"').Groups[1].Value -replace '\\\\', '\'
    $name = [regex]::Match($raw, '"name":"([^"]*)"').Groups[1].Value
    if (-not $sessionId) { Write-Host "skip   $($t.address): no sessionId"; continue }

    $state[$t.address] = [pscustomobject]@{
        sessionId = $sessionId
        cwd       = $cwd
        name      = $name
        updated   = (Get-Date).ToString('s')
    }
    Write-Host "saved  $($t.address) [$($info.labels.where)] $name $sessionId"
}

[IO.File]::WriteAllText($stateFile, ($state | ConvertTo-Json -Depth 4), (New-Object Text.UTF8Encoding($false)))
