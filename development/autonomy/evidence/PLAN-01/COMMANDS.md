# PLAN-01: commands and their real output

Repository HEAD `a731e76` on `dev/fourward-autonomy`. Every command was run from the repository root.

## 1. Check of `proposed_tasks.json` against the rules of `apply_plan` (session 2, 2026-12-23)

The script `check_proposed_tasks.gd` in this folder parses `proposed_tasks.json` and `development/autonomy/config.json`
and applies the rules that `tools/fourward_autonomy/fwa/supervisor.py` (`apply_plan`) applies to proposed tasks:
3 to 12 tasks; unique ids that are slugs of at most 40 characters; a valid class; a non-empty scope and acceptance
list; no scope under `development/autonomy`, under `tools/` or matching a protected glob; an F class for every
scope that matches `fable_required_scopes`; every prerequisite is an earlier task of the plan; no reference to
`10_FUTURE_BACKLOG`; every `spec_refs` file exists; every evidence path lies in the evidence folder of its task
and `COMMANDS.md` is among them.

Command:

```
tools/dev/godot --headless -s res://development/autonomy/evidence/PLAN-01/check_proposed_tasks.gd
```

Output (complete), exit code 0:

```
Godot Engine v4.8.stable.steam.6b1d9928d - https://godotengine.org

TASK 01-sim-core-movement class=F0 major=true visual=false prereqs=0 scope=12 fable_scopes=2 spec_refs=4 acceptance=11 evidence=1 description_chars=3976
TASK 01-collision-recovery class=F0 major=true visual=false prereqs=1 scope=13 fable_scopes=2 spec_refs=4 acceptance=11 evidence=1 description_chars=3247
TASK 01-race-simulation class=F0 major=true visual=false prereqs=1 scope=16 fable_scopes=2 spec_refs=5 acceptance=12 evidence=2 description_chars=4029
TASK 01-playable-race-loop class=F0 major=true visual=false prereqs=1 scope=44 fable_scopes=3 spec_refs=4 acceptance=12 evidence=4 description_chars=4920
TASK 01-follow-camera class=F0 major=true visual=false prereqs=1 scope=19 fable_scopes=0 spec_refs=3 acceptance=11 evidence=3 description_chars=3352
TASK 01-placeholder-racer-rig class=F2 major=true visual=false prereqs=1 scope=21 fable_scopes=0 spec_refs=4 acceptance=10 evidence=3 description_chars=3314
TASK 01-hud-shell class=F2 major=true visual=true prereqs=2 scope=22 fable_scopes=1 spec_refs=5 acceptance=11 evidence=4 description_chars=3846
TASK 01-input-latency-tick-rate class=F0 major=true visual=false prereqs=1 scope=39 fable_scopes=2 spec_refs=5 acceptance=12 evidence=3 description_chars=4751
TASK 01-stress-corridor class=F2 major=true visual=false prereqs=4 scope=35 fable_scopes=0 spec_refs=4 acceptance=11 evidence=4 description_chars=5358
TASK 01-renderer-repeat class=F2 major=true visual=false prereqs=1 scope=14 fable_scopes=1 spec_refs=4 acceptance=10 evidence=3 description_chars=3700
TASK 01-performance-baseline class=F2 major=true visual=false prereqs=2 scope=18 fable_scopes=0 spec_refs=5 acceptance=12 evidence=3 description_chars=4408
TASK 01-status-docs class=S major=false visual=false prereqs=1 scope=6 fable_scopes=0 spec_refs=3 acceptance=9 evidence=3 description_chars=3387
PLAN_CHECK_OK tasks=12 max=12 protected_globs=26 fable_globs=7
```

Not run in session 2: `tools/dev/import`, `tools/dev/run_tests` (the session was ended by the supervisor's
context message before them). The next session appends them as sections 2 and 3.
