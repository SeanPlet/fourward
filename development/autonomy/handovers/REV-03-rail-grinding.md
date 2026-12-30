# Handover: REV-03-rail-grinding (independent review of 03-rail-grinding)

Reviewed snapshot: 3ae562876c4a20fd08e1b2d4d21ce2c432ace980 (reviewed_task_id 03-rail-grinding). It differs from the
snapshot of session 1 (4f5ad66...) only in supervisor ledgers and this file (`git diff 4f5ad66 3ae5628 --stat`).
Reviewer is read-only; it wrote this file (on the supervisor's instruction) and files in
development/autonomy/evidence/REV-03-rail-grinding/ only.

## STATE AT THE END OF SESSION 2 (returned partial on the supervisor's wrap-up at 76 % context). READ THIS BLOCK ONLY.

**All checks are done. One defect of the task is found (minor, seen once by the probe, cause read in the code, NOT
yet reproduced in isolation). Left for session 3: the small reproduction, the hygiene run, the notes, the verdict.
Recommended verdict: NEEDS_FIX with one minor issue if the reproduction confirms it; PASS if it does not.**

### The defect (fingerprint `missed-transfer-record-loses-id-at-rail-end`)
A lane press towards the transfer of a rail, outside its window, in the tick in which the racer reaches the
designated end of that rail: the skill log gets `route_transition` / `outside_window` with `opportunity_id -1`
instead of the id of the transfer (711 on the fixture). Seen in `probe_calm_output.txt`: `60 ticks/s, 12.0 m/s,
seed 63, tick 298` (both blocker variants; 4 PROBE_FAIL lines, one case: "a record route_transition /
outside_window of -1 that the rules do not ask for" and "no record route_transition of 711").
Cause by reading: `MovementIntegrator._press_transfer` writes the missed transfer into `report.transfer_id`; in the
same tick `_ride` reaches the end of the rail and `_release_rail` overwrites `report.transfer_id` with
`grind.transfer_id` (NONE); `GrindJudge._judge_rail` (branch `TRANSFER_MISSED`) then records
`report.transfer_id`. `_lose_rail` (a hit) does the same. No FLOW, no state and no hash is affected.
What it is measured against: AC4 "every outcome has a reason in the skill log" and 01 "Each event logs reason for
qualification/rejection": the refusal is logged under no opportunity (id -1, so a reader that asks for the records
of 711, as `Rails.reasons` and table 2 of the builder's rail windows tool do, does not find it).
docs/FLOW_SYSTEM.md lines 1552 to 1554 say only "writes one record `route_transition` / `outside_window`" and do
not name the id, so AC6 is NOT failed by this case (checked in session 2).
Fix hypothesis: give the missed transfer its own field in `StepReport` (or do not overwrite `report.transfer_id`
in `_release_rail` when the grind has no running transfer), and add a test: on rail A half a tick before its end,
LANE_RIGHT gives `route_transition` / `outside_window` of 711 at both rates and speeds. Files:
scripts/movement/movement_integrator.gd, scripts/movement/step_report.gd, scripts/flow/grind_judge.gd,
tests/race/test_rail_grinding.gd.

### Commands of session 2 and their outcomes (repository root)
- `tools/dev/import`: exit 0, no error line.
- `tools/dev/run_tests`: exit 0, `run_msec=58600`, `suites=132 tests=963 failed=0`, `engine_warnings=0`; the seven
  rail suites 52 tests, each `failed=0`. (Builder 58373 ms, session 1 58843 ms.)
- Rail windows tool into `RAIL_WINDOWS_reviewer.md`: exit 0, `RAIL_WINDOWS_SUMMARY rows=12 holds=12`.
- `probe.gd --seeds=140` (second version; the first had two mistakes of its own, see its head comment): exit 0,
  `PROBE_SUMMARY failures=0`: 1120 random runs (about 915,000 ticks) plus 1120 rewinds; cases 1 and 2 `ok` in all
  8 rows (hop from rail A at 58 m: gate 0 once, stage 1, rail paid once at the landing; the line: 40 FLOW, both
  gates, equal hashes). Output: `probe_output.txt`.
- `probe_calm.gd --seeds=140` (same observer, rare presses, so racers ride to rail ends and complete transfers):
  exit 1, `PROBE_SUMMARY failures=4`: only the case above; everything else holds (258 rail ends in the air, 82 on
  the ground, 68 transfers completed, 62 `rail_grind / hit`, 8 `rail_grind / fell`, 367 falls recovered at 86 m
  or 2 m, 264 gates crossed on a rail, 1120 rewinds with equal hashes and logs). Output: `probe_calm_output.txt`.
- Read in session 2: 01 (rails, perfect actions, inputs), docs/plans/PHASE_03.md sections 1 to 5, the new scripts
  in full, the diffs of the changed scripts, tests/race/rail_kit.gd, rail_windows_tool.gd, test_rail_entry.gd,
  the row KI-075. Nothing contradicts session 1.

### Per-criterion result
- AC1, AC2, AC3, AC5, AC6: PASS (session 1 by reading every suite; session 2 by the runs, the tool and the probes).
- AC4: rewards, once per id, caps, ledger, combo, `fell` / `hit` unpaid hold in every run; the one record above
  has no opportunity id: FAIL (minor) if the reproduction confirms it.

### Observations for the verdict notes (no criterion fails by them)
1. `RaceCourse._rail_clearance_problems` covers each rail at its own height; a transfer between rails of different
   heights passes heights that no check covers (I5, `03-traversal-validation`). Read only.
2. KI-075 (builder): judge paths driven by no suite; a snap out of an E-held lane change unverified.
3. Default run margin thin (58.4 to 58.8 s of 60 s): KI-066.

### EXACT NEXT ACTION (session 3; do not re-read the code, keep outputs small)
1. Write `repro.gd` in the evidence folder (SceneTree; pattern and helpers: `tests/race/rail_kit.gd`): for both
   rates and speeds, `Rails.put_on_rail(sim, Rails.RAIL_A, Rails.A_END - 3.5 * step, speed)`, step with
   LANE_RIGHT, print the last record of that tick (control: `route_transition / outside_window` of 711); then the
   same from `Rails.A_END - 0.5 * step` (the finding says: of -1, with `grind_ended` 701 `completed` in the tick).
   Run: `tools/dev/godot --headless -s res://development/autonomy/evidence/REV-03-rail-grinding/repro.gd`.
2. `tools/dev/run_tests -- --filter=tests/hygiene/` with the probe files present (expect exit 0, 7 tests).
3. Rewrite `REVIEW_NOTES.md` in the evidence folder (it is a stub): commands, outcomes, the defect.
4. Return the verdict (reviewed_sha 3ae562876c4a20fd08e1b2d4d21ce2c432ace980, reviewed_task_id 03-rail-grinding,
   task_id REV-03-rail-grinding): NEEDS_FIX with the one issue above (severity minor) if step 1 confirms it.

### Not run / not verified
- The isolated reproduction of the defect (step 1). `tools/dev/run_tests -- --long` (builder: 980 tests,
  failed=0). The hygiene suite with the probe files present. Human feel (KI-007): external.
