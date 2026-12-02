# Delete past Claude sessions, keeping the ones herdr can still restore.
#   clean.ps1          dry run: list what would be deleted
#   clean.ps1 -Yes     actually delete
# Kept: every sessionId in state.json + every session running right now (~/.claude/sessions/*.json).
# Deleted: the rest of ~/.claude/projects/<project>/<id>.jsonl and its <id>/ folder. Not recoverable.
param([switch]$Yes)
$ErrorActionPreference = 'Stop'

$idPattern = '"sessionId":\s*"([^"]+)"'
$keep = New-Object 'System.Collections.Generic.HashSet[string]'

$stateFile = Join-Path $PSScriptRoot 'state.json'
if (-not (Test-Path $stateFile)) { throw "No state.json ($stateFile). Run snapshot.ps1 first so restorable sessions are kept." }
foreach ($m in [regex]::Matches([IO.File]::ReadAllText($stateFile, [Text.Encoding]::UTF8), $idPattern)) { [void]$keep.Add($m.Groups[1].Value) }

$sessionDir = Join-Path $env:USERPROFILE '.claude\sessions'
if (Test-Path $sessionDir) {
    foreach ($f in Get-ChildItem $sessionDir -Filter *.json) {
        # Files can be invalid JSON (machine-name encoding glitch), so match by regex.
        $m = [regex]::Match([IO.File]::ReadAllText($f.FullName, [Text.Encoding]::UTF8), $idPattern)
        if ($m.Success) { [void]$keep.Add($m.Groups[1].Value) }
    }
}
if ($env:CLAUDE_SESSION_ID) { [void]$keep.Add($env:CLAUDE_SESSION_ID) }

$projects = Join-Path $env:USERPROFILE '.claude\projects'
$old = Get-ChildItem $projects -Recurse -Filter *.jsonl -Depth 1 |
    Where-Object { $_.Directory.FullName -ne $projects -and -not $keep.Contains($_.BaseName) -and $_.Directory.Name -ne 'subagents' }

$totalMb = [math]::Round((($old | Measure-Object Length -Sum).Sum) / 1MB, 1)
Write-Host "keep   $($keep.Count) session(s) (state.json + running)"
Write-Host "old    $($old.Count) session(s), $totalMb MB"

foreach ($f in $old) {
    if (-not $Yes) { Write-Host "would  $($f.Directory.Name)\$($f.BaseName)"; continue }
    Remove-Item -LiteralPath $f.FullName -Force
    $dir = Join-Path $f.Directory.FullName $f.BaseName
    if (Test-Path -LiteralPath $dir) { Remove-Item -LiteralPath $dir -Recurse -Force }
    Write-Host "delete $($f.Directory.Name)\$($f.BaseName)"
}
if (-not $Yes -and $old.Count) { Write-Host 'Dry run only. Re-run with -Yes to delete.' }
