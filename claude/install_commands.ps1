# Copy the /johnp-restore, /johnp-clean (and /복구, /정리) commands into the user's Claude Code commands folder.
# Run again after `git pull` whenever claude\commands\*.md changed. No admin rights needed.
$src = Join-Path $PSScriptRoot 'commands'
$dst = Join-Path $env:USERPROFILE '.claude\commands'
New-Item -ItemType Directory -Force $dst | Out-Null
foreach ($f in Get-ChildItem $src -Filter *.md) {
    $target = Join-Path $dst $f.Name
    if (Test-Path $target) {
        $same = (Get-FileHash $target).Hash -eq (Get-FileHash $f.FullName).Hash
        if (-not $same) {
            $bak = "$target.bak_$(Get-Date -Format yyyyMMdd_HHmmss)"
            Copy-Item $target $bak
            Write-Host "backed up existing $($f.Name) -> $(Split-Path $bak -Leaf)"
        }
    }
    Copy-Item $f.FullName $target -Force
    Write-Host "installed $($f.Name) -> $target"
}
