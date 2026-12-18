# Fourward autonomy supervisor

This is a local, deterministic controller for unattended development. It implements
`Fourward_Development_Pack_V5_3/11_AUTONOMOUS_DEVELOPMENT.md`, `12_GIT_BACKUP_AND_COMMITS.md` and
`13_AUTONOMOUS_QUALITY_AND_VISUAL_REVIEW.md`. It uses Python 3.11 and the standard library only.

- Owner instructions: [development/autonomy/PREFLIGHT.md](../../development/autonomy/PREFLIGHT.md).
- Design decisions: [development/autonomy/DECISIONS.md](../../development/autonomy/DECISIONS.md).

## Layout

| Path | Purpose |
|---|---|
| `fourward.cmd`, `fourward.py` | Launcher. It pins the uv Python 3.11 interpreter and runs it isolated (`-I`). |
| `fwa/cli.py` | Commands: status, preflight, test, smoke, backup-smoke, token-store/remove, dry-run, arm, run, stop, resume, autostart. |
| `fwa/supervisor.py` | The control loop: task DAG, launch, monitor, outcome handling, review/repair loop, usage waits, checkpoints, stop/expiry, reconcile after a crash. |
| `fwa/worker.py`, `fwa/telemetry.py` | Builds the `claude -p` invocation (model, effort, tools, permission rules, Stop hook). Parses the stream-json telemetry: model, effort, context, rate limits and billing. |
| `fwa/gitops.py` | Git operations: snapshot commits that leave the index alone, scoped green commits, fast-forward-only pushes to the two approved refs, `ls-remote` verification, the pre-push guard. |
| `fwa/review.py`, `fwa/prompts.py`, `fwa/schema.py`, `fwa/checks.py` | Validates verdicts and plans, and holds the worker and reviewer prompts. |
| `fwa/tasks.py`, `fwa/report.py` | The task ledger, plus the generated handover, status, blocker, quality and final reports. |
| `fwa/dpapi.py`, `fwa/proc.py`, `fwa/lock.py`, `fwa/clock.py` | Token encryption, the Windows Job object (kill the whole process tree), keep-awake, and the single-instance lock. |
| `fwa/mockworker.py`, `tests/` | The scripted mock worker, plus 79 deterministic tests on a simulated clock: `fourward.cmd test`. |
| `fwa/smoke.py` | The real-model smoke test in an isolated clone, and the real push/restore test on the approved remote. |
| `fourward.cmd arm ... --keep-progress` | Re-arms a **stopped** mission after an owner-approved controller change. In-progress work is kept, and only dirty paths that the mission itself recorded are accepted (D-023). |
| `hook_capture.py` | The Stop hook. It records the model and effort level the CLI actually used. |

## Tests

```powershell
tools\fourward_autonomy\fourward.cmd test            # mock suite (no network, no usage), ~10 min
tools\fourward_autonomy\fourward.cmd smoke           # real sessions on F/O/S/H, isolated clone, ~15 min of usage
tools\fourward_autonomy\fourward.cmd backup-smoke    # real push to the approved refs + clone/fsck/import restore
```

Each command writes a record that `preflight` checks. The `test` record is tied to the hash of the code, so any
code change means the tests must run again before arming.
