# SessionStart hook: remember which Claude session runs in which herdr terminal.
# State: state.json beside this script, { "t1c": { sessionId, cwd, updated } }
$ErrorActionPreference = 'Stop'
$terminalId = $env:HC_TERMINAL_ID
if (-not $terminalId) { exit 0 }   # not inside herdr

try {
    $payload = [Console]::In.ReadToEnd() | ConvertFrom-Json
    if (-not $payload.session_id) { exit 0 }

    $stateFile = Join-Path $PSScriptRoot 'state.json'
    $mutex = New-Object System.Threading.Mutex($false, 'Global\herdr-restore-state')
    [void]$mutex.WaitOne(5000)
    try {
        $state = @{}
        if (Test-Path $stateFile) {
            $existing = [IO.File]::ReadAllText($stateFile, [Text.Encoding]::UTF8) | ConvertFrom-Json
            foreach ($p in $existing.PSObject.Properties) { $state[$p.Name] = $p.Value }
        }
        $state[$terminalId] = [pscustomobject]@{
            sessionId = $payload.session_id
            cwd       = $payload.cwd
            updated   = (Get-Date).ToString('s')
        }
        $json = $state | ConvertTo-Json -Depth 4
        [IO.File]::WriteAllText($stateFile, $json, (New-Object Text.UTF8Encoding($false)))
    }
    finally { $mutex.ReleaseMutex() }
}
catch {
    [Console]::Error.WriteLine("herdr-restore record failed: $($_.Exception.Message)")
    exit 0   # never block Claude from starting
}
