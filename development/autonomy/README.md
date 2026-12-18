# development/autonomy: durable autonomy state

This folder holds the durable record of unattended development. Workers may not edit it. The supervisor writes
it, except for its own `handovers/<task>.md` and `evidence/<task>/` paths, which each task writes inside its scope.

| File | Written by | Content |
|---|---|---|
| `PREFLIGHT.md` | owner docs | One-time checklist and the arm/status/stop/resume commands. |
| `DECISIONS.md` | owner/supervisor setup | Decisions D-001..D-018, including owner overrides. |
| `config.json` | owner (changes require re-arm) | Expiry, refs, models and effort, budgets, permissions, checks, protected paths. |
| `tasks.json` | supervisor | Task DAG. It starts with PLAN-NN/GATE-NN for phases 00–10; plans add phase tasks, and reviews add repair tasks. |
| `schemas/` | owner | JSON schemas for the worker result and the review verdict (`--json-schema`). |
| `HANDOVER.md` | supervisor | Current/next task, recently passed tasks, open problems. |
| `RUN_LOG.jsonl` | supervisor | Append-only event log, redacted. |
| `BLOCKERS.md` | supervisor | Append-only blockers and the dependent tasks they stopped. |
| `QUALITY_ISSUES.json`, `VISUAL_REVIEW.md` | supervisor | Review findings and visual/gate verdict log. |
| `RECOVERY_MANIFEST.json` | supervisor | Sanitized recovery pointer: pending tasks, last green commit, verified remote state. |
| `reviews/` | supervisor | Validated review verdicts per task. |
| `reports/` | supervisor | Daily progress and `FINAL_REPORT.md`. |
| `handovers/`, `evidence/` | workers (own task only) | Per-task handover notes and evidence (command logs, captures, measurements). |
| `state.json`, `runtime/` | supervisor, **local only** | Ignored by git. Process and lock state, raw session streams, arm record. |

Phase 00-A evidence (supervisor tests, smoke, backup/restore) is in `evidence/00A-supervisor/`.
