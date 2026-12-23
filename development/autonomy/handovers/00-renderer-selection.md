# Handover: 00-renderer-selection

## Goal
Measure the four renderer candidates on the benchmark corridor (three conditions, one cold and at least three
warm runs each), apply TD-017 of `docs/TECHNICAL_PLAN.md` unchanged, write `docs/RENDERER_DECISION.md`, append
the decision entry to `docs/TECHNICAL_PLAN.md`, add the row to `docs/DEVELOPMENT_STATUS.md`.
Evidence folder (EV): `development/autonomy/evidence/00-renderer-selection/`.

## State at the end of session 4 (2026-12-23; returned as partial at the supervisor's 75 % context notice)

**Every deliverable is written and every closing check passed. What is left is one read-through (next
action).** Nothing has to be measured, probed or re-run.

On disk:
- EV: `COMMANDS.md` (sections 1 to 10, ends with "End of the log."), `bench/` (48 valid result files,
  `INDEX.md` regenerated in session 4, `RUN_NOTES.md`), `captures/` (four PNGs, opened in sessions 2 and 4),
  `check_runs.gd` + `decision_tables.md`, `capability_probe.gd` + `probe/` (four `.json`, four `.png`, all
  from session 4, sheets opened), `supplementary/` (condition D, outside TD-017), `preflight/`.
- `docs/RENDERER_DECISION.md` (new, 14 sections). **Decision: the incumbent Forward+ on D3D12 stays;
  `project.godot` and `tests/project/` are untouched.** Mobile on D3D12 meets the four measured conditions of
  TD-017 item 6 (C: 2.587 against 3.833 ms p99) and fails the capability condition (lightmap bake unverified
  on every configuration; fade of visibility ranges shown absent on Mobile). Vulkan: never material.
  Compatibility: the incumbent has material advantages in A and B. Phase 01 repeats for all four (section 12).
- `docs/TECHNICAL_PLAN.md`: `### TD-026` appended after TD-025 (45 lines added, 0 removed), links the decision.
- `docs/DEVELOPMENT_STATUS.md`: the row `00-renderer-selection` in the Phase 00 task log, a pointer under
  "Where to look", the date line and the Phase 00 row of the summary (5 lines added, 2 removed).
- `docs/BENCHMARKING.md`, `scripts/`, `scenes/`, `resources/`, `tests/`: not changed (no defect fixed, no
  procedure changed).

Closing checks of session 4 (all logged in `COMMANDS.md` section 10, all exit 0):
- `tools/dev/godot --headless -s res://development/autonomy/evidence/00-renderer-selection/check_runs.gd`:
  `DOCUMENT_CHECK table_rows=48 found_unchanged=48`, `RUN_INTEGRITY files=48 problems=0 ...`, `CHECK_RUNS_OK`
  (run again after the last edit of `COMMANDS.md`: same lines).
- `git diff HEAD -- project.godot`: empty. `git diff HEAD --numstat -- docs/TECHNICAL_PLAN.md`: `45 0`.
- Index tool: `BENCH_INDEX_OK files=48 valid=48 invalid=0 unreadable=0 warm_configurations=12`.
- `tools/dev/import`: exit 0, no error line. `tools/dev/run_tests`: `TESTS_SUMMARY suites=13 tests=138
  failed=0`.
- Grep search for a user name, profile path, drive path, e-mail address, environment variable or machine name
  in EV, the three docs and this handover: no match.

## Next action (a short session)
1. **Read `docs/RENDERER_DECISION.md` once from top to bottom** (it was written in one pass and only spot-
   corrected) against `EV/decision_tables.md` and `EV/COMMANDS.md` section 9.6 and against the acceptance list
   of the task prompt. Correct only sentences that say something the tables or the probe do not show. Do not
   touch a line that begins with `| ` in sections 4, 5, 6.1 and 10 (they are checked rows).
2. If the document was edited: run the `check_runs.gd` command above again (it must print
   `DOCUMENT_CHECK table_rows=48 found_unchanged=48` and `CHECK_RUNS_OK`) and add a short section 11 to
   `COMMANDS.md` with the command and its output. If a tracked file outside `docs/` was changed (not
   expected): `tools/dev/import` and `tools/dev/run_tests` again.
3. Return status complete. Commit header used so far: `docs(renderer): record the Phase 00 renderer decision
   and keep Forward+ on D3D12`.

## Notes for whoever continues
- Do not read the result files one by one, and do not repeat benchmark or probe runs.
- Never copy the usage line of `tools/dev/godot --help` or any absolute path into a file (public remote).
- The decision rests on TD-017 item 6 as written: "a capability marked unverified blocks replacement". The
  document says plainly that the measured numbers alone would have selected Mobile on D3D12, that the bake of
  lightmaps could not be exercised by any worker (no script method: `LightmapGI.xml` lists none; no option in
  `tools/dev/godot --help`; the editor window cannot be operated), and which evidence would lift the block in
  Phase 01 (section 12). Do not weaken or strengthen that statement.
- Diagnostics reported beside the protocol and labelled as outside it: the `--gpu-profile` runs (section 6.2)
  and the supplementary condition D at `--quality=medium` (Mobile ahead by 0.550 ms, below 0.83; section 6.3).
- Open observation, reported and not examined further: on Compatibility the call
  `set_uses_spherical_harmonics(false)` on a `LightmapGIData` without textures prints two engine errors
  (probe line 824); the lightmap is displayed correctly.
