---
description: Resume Claude in every herdr terminal that lost its session (after a reboot or crash). Alias /복구.
---

Restore Claude sessions in herdr. Scripts live in `%USERPROFILE%\.claude\herdr-restore` (clone of `jaehyunpark-atom/claude-herdr-restore`).

1. Run `powershell -NoProfile -ExecutionPolicy Bypass -File "$env:USERPROFILE\.claude\herdr-restore\restore.ps1" -DryRun` and show the result in a short table (terminal, where, status, what would be sent).
2. If at least one terminal is `ready`, run the same command without `-DryRun`. If none is ready, say why (running, missing or not-live) and stop.
3. Report in Korean, one line per terminal: resumed or skipped with the reason.

Never delete anything or edit `state.json` from this command. If `state.json` is missing, tell the user to start Claude inside herdr or run `snapshot.ps1` first.
