# Registers the SessionStart hook in ~/.claude/settings.json (safe to re-run).
# Copy this whole folder to another PC, then run: powershell -File install.ps1
$ErrorActionPreference = 'Stop'

# Slash commands (/johnp-restore, /johnp-clean, /복구, /정리).
& (Join-Path $PSScriptRoot 'claude\install_commands.ps1')

$settingsPath = Join-Path $env:USERPROFILE '.claude\settings.json'
$recordPath = (Join-Path $PSScriptRoot 'record.ps1') -replace '\\', '/'
$command = "powershell -NoProfile -ExecutionPolicy Bypass -File `"$recordPath`""

$settings = if (Test-Path $settingsPath) { Get-Content $settingsPath -Raw | ConvertFrom-Json } else { [pscustomobject]@{} }
if (-not $settings.PSObject.Properties['hooks']) {
    $settings | Add-Member -NotePropertyName hooks -NotePropertyValue ([pscustomobject]@{})
}
$hooks = $settings.hooks

$existing = @()
if ($hooks.PSObject.Properties['SessionStart']) { $existing = @($hooks.SessionStart) }
$alreadyThere = $existing | Where-Object { $_.hooks | Where-Object { $_.command -like '*herdr-restore*record.ps1*' } }
if ($alreadyThere) { Write-Host 'Hook already installed.'; return }

$newEntry = [pscustomobject]@{
    hooks = @([pscustomobject]@{ type = 'command'; command = $command })
}
$merged = @($existing) + $newEntry
if ($hooks.PSObject.Properties['SessionStart']) { $hooks.SessionStart = $merged }
else { $hooks | Add-Member -NotePropertyName SessionStart -NotePropertyValue $merged }

$json = $settings | ConvertTo-Json -Depth 20
$null = $json | ConvertFrom-Json   # must re-parse before we overwrite anything
[IO.File]::WriteAllText($settingsPath, $json, (New-Object Text.UTF8Encoding($false)))
Write-Host "Installed. Hook -> $recordPath"
Write-Host 'Restart running Claude sessions (or /resume) so they get recorded.'
