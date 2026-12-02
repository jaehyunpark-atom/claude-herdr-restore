# Resume Claude in every herdr terminal that lost it (e.g. after a reboot).
#   restore.ps1            resume all
#   restore.ps1 -List      show the saved map and each terminal's current state
#   restore.ps1 -DryRun    show what would be sent
param([switch]$List, [switch]$DryRun)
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
if (-not (Test-Path $stateFile)) { throw "No saved sessions yet ($stateFile). Start Claude inside herdr first." }
$state = [IO.File]::ReadAllText($stateFile, [Text.Encoding]::UTF8) | ConvertFrom-Json

$rows = foreach ($entry in $state.PSObject.Properties) {
    $id = $entry.Name; $saved = $entry.Value
    $info = $null
    try { $info = (& $hc get $id --json | Out-String) | ConvertFrom-Json } catch { }

    $status = 'missing'
    if ($info) {
        $fg = if ($info.foreground) { $info.foreground.name } else { '' }
        if ($info.state -ne 'live')       { $status = 'not-live' }
        elseif ($fg -match '^claude')     { $status = 'running' }
        else                              { $status = 'ready' }
    }
    [pscustomobject]@{
        Terminal = $id
        Where    = if ($info) { $info.labels.where } else { '-' }
        Status   = $status
        Name     = $saved.name
        Session  = $saved.sessionId
        Cwd      = $saved.cwd
        Saved    = $saved.updated
    }
}

if ($List) { $rows | Format-Table -AutoSize | Out-String -Width 250; return }

foreach ($r in $rows) {
    if ($r.Status -ne 'ready') { Write-Host "skip   $($r.Terminal) [$($r.Where)] ($($r.Status))"; continue }
    $text = "Set-Location -LiteralPath '$($r.Cwd)'; claude --resume $($r.Session)"
    if ($DryRun) { Write-Host "would  $($r.Terminal) [$($r.Where)] <- $text"; continue }
    & $hc send $r.Terminal $text --force | Out-Null
    Write-Host "resume $($r.Terminal) [$($r.Where)]"
}
