# Fourward autonomy: one-time owner preflight and controls

Run all commands from **PowerShell** in the repository root: `cd $env:USERPROFILE\Documents\fourward`.
The supervisor is `tools\fourward_autonomy\fourward.cmd`. In the steps below it is written as `fw`.
To make that work, set this alias once per PowerShell window:

```powershell
Set-Alias fw "$env:USERPROFILE\Documents\fourward\tools\fourward_autonomy\fourward.cmd"
```

## A. One-time preflight checklist (do these before arming)

1. **Subscription token** (the interactive login expires 2026-12-27, before the end date).
   ```powershell
   $claude = (Get-ChildItem "$env:USERPROFILE\.vscode\extensions\anthropic.claude-code-*-win32-x64\resources\native-binary\claude.exe" | Sort-Object LastWriteTime | Select-Object -Last 1).FullName
   & $claude setup-token
   fw token-store
   ```
   - `setup-token` opens the browser for your claude.ai subscription and prints a long-lived token. Copy it.
   - `token-store` asks for the token with hidden input. It encrypts the token with Windows DPAPI into
     `%LOCALAPPDATA%\FourwardAutonomy\` (outside the repo) and checks that it authenticates.
   - Never paste the token anywhere else.
2. **Billing safety.**
   - On claude.ai, open **Settings > Usage** and confirm that **extra usage / usage credits are OFF** and that no
     auto-reload or prepaid credit is configured.
   - Check which plan is shown (Pro or Max). The CLI reported `pro`, but local settings mention Max 5x.
   - The supervisor also kills any session whose telemetry shows overage or API-key billing, but the account
     setting is the real guarantee.
3. **Godot pin** (done 2026-12-18, D-024). Workers use a private, byte-identical copy of Steam Godot
   `4.8.stable.steam.6b1d9928d` in `%LOCALAPPDATA%\FourwardAutonomy\engine\`, so Steam updates never change the
   mission engine. If that copy were ever replaced, the version check blocks the mission instead of building on a
   different engine.
4. **Export templates** (done, D-022). The 4.8.stable templates are present both for Steam Godot (`editor_data`)
   and for the pinned copy (`%APPDATA%\Godot`, official SHA-512 verified).
5. **Close the Godot editor** before arming. Workers import and run the project headless, and an open editor
   fights over `.godot/`.
6. **Power and session.**
   - Control Panel > Power Options: set **Sleep: Never** while plugged in. You may turn the display off.
   - Rendered captures need an unlocked interactive desktop. Lock only if you accept that visual tasks may fail
     their capture and retry.
   - Windows Update: in **Settings > Update > Advanced**, set **active hours** or pause updates until
     2027-01-04, so that the machine does not reboot mid-run.
7. **Autostart after reboot** (optional, recommended):
   ```powershell
   fw autostart install
   ```
   - This resumes only an **armed, unexpired, not-stopped** mission when you log on.
   - Remove it with `fw autostart remove`.
8. **Confirm the scope and the end time.**
   - Scope: phases 00–10 of `05_IMPLEMENTATION_PHASES.md`. That means one map (Metro Madness) and no future backlog.
   - End: **2027-01-03 23:59 SAST**.
   - With the current weekly usage and Fable-max reviews, all eleven phases will very likely **not** finish by
     then. The supervisor stops cleanly at the deadline and writes a final report. It does not cut quality to go
     faster.
9. **Public remote** (your decision D-003). The repository, including the design pack and pitch, is public.
   Secrets and personal data are scanned out of every commit.
10. **Run the final check**:
    ```powershell
    fw preflight
    ```
    Every line must be `OK` or `WARN`. Arming refuses to start if any line is `FAIL`.

## B. Controls

| Action | Command |
|---|---|
| **Arm** and start (this window becomes the supervisor; keep it open, minimized) | `fw arm --until 2027-01-03T23:59:00+02:00 --confirm-remote https://github.com/SeanPlet/fourward.git --confirm-billing` |
| **Status** (any time, from another window) | `fw status`  (or `fw status --json`) |
| **Stop** (safe: the current session gets a handover message, gets checkpointed, gets backed up and then exits) | `fw stop --reason "owner stop"` |
| **Resume** after a stop or a blocker you fixed | `fw resume`  (add `--clear-blockers` to retry blocked tasks) |
| **Restart** after a crash or reboot (an armed mission only) | `fw run` |
| Show the next task's exact model, effort and permissions without running anything | `fw dry-run` |
| Remove the stored token | `fw token-remove` |

Notes:
- **Closing the supervisor window** ends the supervisor and its worker. Durable state is kept. Run `fw run` to
  continue; the interrupted task restarts from its last checkpoint.
- **After a stop or the expiry** there is no automatic resume. Only `fw resume` continues, and only before the
  expiry date.
- **The supervisor's own code is locked once armed.** If you edit `config.json`, the supervisor or `tools/dev`
  code, `CLAUDE.md` or the design pack, `fw resume` refuses. Re-arm deliberately with `fw arm ...`.
- **Where to look while it runs:**
  - `development/autonomy/HANDOVER.md` (current state)
  - `BLOCKERS.md`
  - `VISUAL_REVIEW.md`
  - `reports/DAILY-*.md`
  - `reports/FINAL_REPORT.md` (at the end)
  - `docs/DEVELOPMENT_STATUS.md`
- **Restoring from the backup:** `git clone --branch dev/fourward-autonomy https://github.com/SeanPlet/fourward.git`.
  Unreviewed work-in-progress is on `backup/fourward-autonomy-wip`.

## B2. Maintenance while armed (owner-approved controller changes)

1. `fw stop --reason "..."`. Then **wait until the supervisor process has exited** (`fw status` shows `not running`).
   While it is still finishing a session, any edit to `tools/**` or `config.json` is treated as a worker violation
   and gets restored (D-023).
2. Change the controller.
3. Run `fw test`. Commit and push the change.
4. Re-arm, keeping the in-progress task:
   `fw arm --until 2027-01-03T23:59:00+02:00 --confirm-remote https://github.com/SeanPlet/fourward.git --confirm-billing --keep-progress`.
   Add `--no-start`, then start it detached with the autostart launcher.

Usage: no new session starts at 97 % or more of the weekly limit. The rest is the owner's reserve (D-021). The
engine is a pinned private copy of Steam Godot 4.8 (D-024), so Steam updates no longer affect the mission.

## C. What the supervisor will never do

- Push to `main` or any ref other than `dev/fourward-autonomy` / `backup/fourward-autonomy-wip`.
- Force-push.
- Stash, reset or clean.
- Overwrite your uncommitted edits.
- Use an API key or another account.
- Enable or consume extra usage.
- Install, download, publish or deploy anything.
- Self-modify after arming.
- Start backlog work.
- Fall back to a different model or effort than the one assigned.
- Ask you to review screenshots or approve phases.
