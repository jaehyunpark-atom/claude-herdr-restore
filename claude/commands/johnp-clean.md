---
description: Delete past Claude sessions (everything not in herdr state.json and not running). Dry run first, deletes only after the user confirms. Alias /정리.
---

Clean up past Claude sessions. Scripts live in `%USERPROFILE%\.claude\herdr-restore`.

1. Run `powershell -NoProfile -ExecutionPolicy Bypass -File "$env:USERPROFILE\.claude\herdr-restore\clean.ps1"` (dry run). Show the keep count, the old count and size, and the list with each session's name (read `customTitle` from `<id>\custom-title.json` as UTF-8; fall back to the first user message).
2. Point out sessions that look important (named by the user, large, or recently used) and ask which to keep. Any session the user wants to keep must be saved first: run `snapshot.ps1` only for sessions running in herdr; for others, tell the user it will be deleted.
3. Deletion is not recoverable. Only after the user says yes, run the same command with `-Yes`. Never add `-Yes` on your own.
4. Report in Korean: how many were deleted and how much space was freed.

Never touch the current session or any session listed in `state.json`.
