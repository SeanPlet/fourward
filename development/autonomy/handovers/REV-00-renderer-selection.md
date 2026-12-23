# Handover: REV-00-renderer-selection

Independent review of task `00-renderer-selection`. Reviewed snapshot
`62e90d413a6949e6672d161f965d63cd31c46896`, working tree on HEAD `dc2d171` (`dev/fourward-autonomy`).
Read-only review: no file of the builder and no project file was changed.

## State at the end of session 1 (2026-12-23): returned as partial on the supervisor's instruction

Context reached 78 % of the working window. **No final verdict was issued. No defect was found.** On the
evidence gathered so far every criterion AC1 to AC8 holds; two confirmations by the reviewer's own hand are
still open (below). Nothing is blocked and nothing needs a repair.

Files this review wrote (nothing else): this handover;
`development/autonomy/evidence/REV-00-renderer-selection/verify_runs.gd` (own check script) and
`verify_runs_output.txt` (its report). `git status --short` at the end shows only these beside the reviewed
state.

### Verified in session 1 (do not repeat)

- **Diff and scope.** `git diff HEAD --numstat -- docs/TECHNICAL_PLAN.md project.godot tests scripts scenes
  resources docs/DEVELOPMENT_STATUS.md docs/BENCHMARKING.md tools`: only `5 2 docs/DEVELOPMENT_STATUS.md` and
  `46 0 docs/TECHNICAL_PLAN.md`. `git diff HEAD -- project.godot`: no output (AC6). `TD-026` is appended after
  `TD-025`, links `docs/RENDERER_DECISION.md`, additions only (AC7). The status document has the task's row
  (AC8).
- **Protocol and documents read in full:** TD-016 and TD-017 (`docs/TECHNICAL_PLAN.md` lines 473 to 545), the
  task definition (`development/autonomy/evidence/PLAN-00/TASK_DEFINITIONS.md` section 6),
  `docs/RENDERER_DECISION.md` (14 sections; every element of AC3 is there), `bench/INDEX.md`,
  `bench/RUN_NOTES.md`, `decision_tables.md`, `supplementary/INDEX.md`, the builder's handover, and
  `COMMANDS.md` sections 1 to 9 (lines 1 to 1090).
- **Own re-derivation** (`tools/dev/godot --headless -s
  res://development/autonomy/evidence/REV-00-renderer-selection/verify_runs.gd`, exit 0,
  `REVIEW_VERIFY checks=4227 problems=0`, `REVIEW_VERIFY_OK`). The script uses the engine's JSON parser only,
  no class of the project and no code of the builder:
  - 48 JSON files in `bench/`, exactly the 4 x 3 x 4 expected names; all 48 pass TD-017 item 3 (method and
    driver of the candidate, root viewport 1920x1080, VSync `disabled`, `max_fps` 0, valid measurement) and
    carry the intended preset, render scale (3D size 3840x2160 in the 16 files of C), profile `high`, seed
    20261222, 5 s + 20 s, run kind and label; window focus kept, no frame over 33 ms, no pipeline compiled
    inside a measurement; each file is consistent in itself (histogram sum = samples, mean x samples =
    measured seconds, percentile order, 1 % low between 1000/max and 1000/p99).
  - One machine and engine build in all 48; one composition hash per preset (`d95c160cd165`,
    `d3e12cf57f9d`).
  - Time order: twelve blocks in the stated order, each cold1, warm1, warm2, warm3; scenes ready 26 s or more
    apart, so no two runs overlapped.
  - Log: 48 of 48 commands are exactly `<command form of the candidate>[ --clear-shader-cache] -- <user
    arguments recorded in the file>` (the flag exactly on the cold runs); 48 of 48 `BENCH_RESULT` lines equal
    their files.
  - `bench/INDEX.md`: 48 run rows, each equal to its file (AC1).
  - Decision document against the files: 96 of 96 cells of sections 4.1 to 4.3, 96 of 96 cells of the cold
    table, section 6.1, 9 of 9 rows of the item 5 table, the three rows of the item 6 table, section 6.3
    (2.746 against 2.196 ms, lead 0.550 ms) (AC5).
  - TD-017 items 5 and 6 recomputed: Mobile -0.138 (A, overlap), +0.189 (B, overlap), -1.246 (C, ranges
    apart: material for the candidate, 1 % low 343.36 against 253.32); Vulkan -0.413, -0.385, -0.040 (never
    material); Compatibility +0.929 and +1.539 (A and B, material for the incumbent), -0.578 (C). Only Mobile
    meets the four measured conditions; it is stopped by the capability condition as TD-017 item 6 words it
    (AC4).
- **By eye against the log:** the table of section 6.2 equals the `--gpu-profile` blocks of `COMMANDS.md`
  section 7; rows 1 to 20 of the capability table equal the `CAP` lines of sections 9.2 to 9.5 (Mobile:
  TAA, FSR 1, FSR 2, SSAO refused with engine warnings, `fade_self` opaque to 11 m and gone at 13 m;
  Compatibility: FXAA, SMAA, TAA, FSR, `fade_self`; `CAP_BAKE verdict=unverified` on all four); the prose
  numbers of sections 4.4, 5, 10, 11, of `TD-026` and of the status row follow from the tables.
- **Images opened with the Read tool (8):** the four files of `captures/` and the four of `capture_crops/`.
  Forward+ on D3D12, Mobile on D3D12 and Forward+ on Vulkan show the same picture; Compatibility on OpenGL is
  clearly lighter and less saturated with the same composition and shadow shapes. Section 7 of the document
  describes this correctly. The short pale dashes are particles (emitter `streaks` in
  `scripts/benchmark/bench_actors.gd`), the lane lines are continuous boxes, the capture holds the scenario
  at 6.0 s (AC2).
- No statement in the decision document, in `TD-026` or in the status row says that the game meets a target;
  the limits (greybox corridor, reference PC, editor binary) are stated repeatedly (AC8).

### Open (small; a fresh session can finish in a few calls)

1. Reproduce `tools/dev/import` and `tools/dev/run_tests` (expect exit 0 and
   `TESTS_SUMMARY suites=13 tests=138 failed=0`), then `git status --short`. The builder's log was read for
   sections 1.1 and 1.2 only (both exit 0); its closing sections 10.4, 10.5, 11.5, 11.6, 12.3, 12.4 and 12.9
   were seen as headings, not read.
2. Grep the builder's evidence folder, its handover and `docs/RENDERER_DECISION.md` for a user name, a
   user-profile or drive path and an e-mail address (public remote). Not done by the reviewer.
3. Optional: open `probe/forward_plus_d3d12.png` and `probe/mobile_d3d12.png` (tile 20, the fade) and one
   probe JSON; optional, if the desktop is unlocked: one warm run of condition C on Forward+ on D3D12 and on
   Mobile on D3D12 with `--out=` into the reviewer's folder, to see the gap of about 1.2 ms again.

**Do not run the builder's `check_runs.gd`** (it rewrites `decision_tables.md` in the builder's folder); for
the index tool use `--out=` into the reviewer's folder.

## Next action

Fresh session: do open points 1 and 2 (3 if cheap), then return the final structured verdict with `task_id`
`REV-00-renderer-selection`, `reviewed_task_id` `00-renderer-selection`, `reviewed_sha`
`62e90d413a6949e6672d161f965d63cd31c46896`, one entry for each of AC1 to AC8. If points 1 and 2 are clean, the
evidence above supports PASS.
