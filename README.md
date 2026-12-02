# claude-herdr-restore

Bring your [Claude Code](https://claude.com/claude-code) sessions back in every
herdr terminal after a reboot or crash.

A `SessionStart` hook remembers which Claude session runs in which herdr terminal.
After herdr restarts, one command sends `claude --resume <session-id>` to each
terminal that lost its session.

Windows + PowerShell. Requires herdr's `hc` CLI (found on `PATH` or in
`%LOCALAPPDATA%\Programs\herdr-core\hc.exe`).

## Install

```powershell
git clone https://github.com/jaehyunpark-atom/claude-herdr-restore.git "$env:USERPROFILE\.claude\herdr-restore"
powershell -NoProfile -ExecutionPolicy Bypass -File "$env:USERPROFILE\.claude\herdr-restore\install.ps1"
```

`install.ps1` adds a `SessionStart` hook to `~/.claude/settings.json`. It is safe
to re-run and re-parses the JSON before writing. The hook points at wherever you
cloned the folder. Restart running Claude sessions (or `/resume`) so they get recorded.

## Use

| Script | What it does |
|---|---|
| `record.ps1` | The hook. Saves terminal -> session id/cwd to `state.json`. Does nothing outside herdr and never blocks Claude from starting. |
| `snapshot.ps1` | Records every Claude session already running in herdr (no restart needed). |
| `stop.ps1` | Runs `snapshot.ps1`, then stops herdr. Aborts if the snapshot fails. |
| `restore.ps1` | Resumes Claude in every terminal that is live but no longer running it. |

```powershell
.\stop.ps1                 # save everything, stop herdr
# ... reboot / start herdr again ...
.\restore.ps1 -List        # saved map + each terminal's current state
.\restore.ps1 -DryRun      # show what would be sent
.\restore.ps1              # resume all
```

Terminals that are missing, not live, or still running Claude are skipped.

## Notes

- `state.json` holds your session ids and working folders. It is git-ignored; do not commit it.
- Resume works by session id, so deleting a session's `.jsonl` under `~/.claude/projects/` makes it unrecoverable.

## License

MIT
