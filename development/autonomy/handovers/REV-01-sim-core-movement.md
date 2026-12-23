# Handover: REV-01-sim-core-movement (independent review of 01-sim-core-movement)

_Reviewer session 1, model `claude-fable-5-2`, effort max, 2026-12-23. Rewritten at the supervisor's second
context checkpoint (79 %). **Session 1 returns status partial. No final verdict has been given.**_

Reviewed snapshot: `babefade5634c779d1576dc4dcfa51ca7a0c3efd`. Reviewed task: `01-sim-core-movement`.
Repository HEAD: `b71c817` on `dev/fourward-autonomy`.

**For the next session: do not repeat sections 1 and 2. Do section 4, then return the verdict.** No defect has
been found. All eleven criteria pass on the evidence below; what is left is reading a few changed files that
no criterion rests on alone.

## 1. What this session wrote

Read-only review: no file of the task under review was modified. Written by the reviewer:

- this handover (on the supervisor's instruction);
- `development/autonomy/evidence/REV-01-sim-core-movement/review_probe.gd`: an independent probe that steps the
  integrator at 60 and 120 ticks per second against the numbers of 01 written as literals;
- `development/autonomy/evidence/REV-01-sim-core-movement/probe_output.txt`: its command and complete output.

`git status --short` after all runs: the 17 lines of the task under review plus these two reviewer paths.

## 2. Verified, with the command or file that shows it

| What | How | Result |
|---|---|---|
| The working tree holds the snapshot | `git ls-tree -r -l babefade... -- scripts/core scripts/movement resources/movement tests/...` against `ls -l --time-style=full-iso`; `git diff --stat babefade...` | Every blob size equals the file size; every modification time is before the snapshot commit (16:55:27 +0200); tracked files differ only in two supervisor ledgers. `git hash-object` was **denied** and not retried |
| Import | `tools/dev/import` | Exit 0; two progress blocks end with `[ DONE ]`; no `ERROR:`, `SCRIPT ERROR:` or `Parse Error:` line |
| Tests | `tools/dev/run_tests` | Exit 0; 37 suites each `failed=0`; `TESTS_DURATION run_msec=6323`; `TESTS_INFO passed=335 skipped=0 engine_warnings=0`; `TESTS_SUMMARY suites=37 tests=335 failed=0` |
| Independent probe | `tools/dev/godot --headless -s res://development/autonomy/evidence/REV-01-sim-core-movement/review_probe.gd` | Exit 0. At 60 and at 120: lane change 10 and 19 ticks, exactly 2.2 m, monotonic, no overshoot; three presses end two lanes on (completions at L-1 and 2L-1); no change from the last lane; a change pressed in the air completes airborne; apex 1.5 m exactly, landing after 0.6 s; presses 0 to B ticks before the landing tick jump on it and B+1, B+2 do not; presses 1 to C ticks after the edge tick jump and C+1 to C+3 do not; 42 and 84 low states; 12 m/s reached at 0.95 s, strictly rising, no overshoot; highest speed 18.0 under seeded multipliers up to 50; 10 s cover 120 m and 180 m within 4e-12 m; opposite presses give no event; a scripted minute hashes equal twice |
| Code | Read in full: nine scripts of `scripts/core`, five of `scripts/movement`, both `.tres` files | Typed throughout; no node, clock, device or unseeded random call. Checked by hand: the 32-bit limb arithmetic of `sim_hash.gd` (FNV-1a 64 and the splitmix64 finalizer), the exact parabola samples, the buffer and coyote windows, the trapezoid distance, the lane queue. The reverted mutation sites of the builder hold the right code (`coyote_ticks` without `- 1`, `left != right`, `lead >= 0xC2`, `is_finite`) |
| Tests read in full | `tests/movement`: fixture, two stub grounds, lane change, jump, slide, speed, press semantics, free run, motion-state bytes, ground profile. `tests/data`: all three. `tests/core/test_random_streams.gd`, `script_fields.gd`. `tests/architecture`: five scripts, fixtures `r2_engine_use` and `r1_other_layers` | Tick counts come from `fx.ticks(seconds)`; every kinematic test loops over `[60, 120]`; the published vectors in `test_sim_hash.gd` are the right ones (`cbf29ce484222325`, `af63dc4c8601ec8c`, `85944171f73967e8`; `e220a8397b1dcdaf`, `6e789e6aa1b965f4`, `06c45d188009454f`, `f88bb8a8724c81ec`) |
| `docs/TECHNICAL_PLAN.md` | `git diff HEAD -- docs/TECHNICAL_PLAN.md`, read in full | Added: rows A-046 and A-047, the note under TD-018, TD-028, TD-029, TD-030. Changed lines: row A-021 (the note "Superseded by A-046" appended) and the two summary rows of KI-034. No decision changed. A-046 supersedes A-021 and names `tests/core/test_random_streams.gd` |
| `docs/KNOWN_ISSUES.md`, `docs/DEVELOPMENT_STATUS.md` | `git diff HEAD -- <file>`, read in full | KI-032, KI-033, KI-034 stand in section E as resolved with evidence; the "Phase 01 task log" exists with this task's row |
| `docs/ARCHITECTURE.md` | Read in full (1175 lines); `git blame -s -L 225,262`, `-L 65,90`, `-L 137,147`, `-L 1127,1166` | Rules R1 to R12 and section 2.1 have no uncommitted line; section 1.2 changed only in the row `scripts/boot`; section 5 changed only in its opening paragraph and first five rows. Section 4 holds a block for each of the fourteen classes and section 4.13 lists the refinements. A plain `git diff -U0` of this file is too large for the tool, and its stored copy cannot be read |
| Builder's `COMMANDS.md` | Search for `TESTS_SUMMARY`, `run_msec=`; lines 577 to 606 and 753 to 859 read | 6.7 holds the final import record (first line verbatim, two blocks ended with `[ DONE ]`, no error line) and the complete test output (`run_msec=6247`). 6.5 holds `run_msec=6253`, the run that the status row cites |

## 3. Per-criterion state (provisional, all PASS)

AC1 PASS, AC2 PASS, AC3 PASS, AC4 PASS, AC5 PASS, AC6 PASS, AC7 PASS, AC8 PASS, AC9 PASS, AC10 PASS, AC11 PASS.

Notes to carry into the verdict (none is a defect):

- AC2: the number 30 stands in TD-006 item 1, not in TD-002; the table cites it there and says so, and
  `COMMANDS.md` 6.6 records it. The fragments for 60 and 4 stand in TD-002 items 2 and 3.
- AC11: the import output of the final run is recorded in abridged form in `COMMANDS.md` 6.7; the reproduction
  printed exactly what it describes. The test output is verbatim.
- The status row quotes `run_msec=6253` (run 6.5) and the builder's closing claim 6247 (run 6.7): both are
  recorded runs.
- A racer that has fallen below the surface does not land on ground that returns; ARCHITECTURE section 4.10 and
  TD-028 leave it to task `01-collision-recovery`. A slide press kept in the air starts one tick after the
  landing tick; the table of section 4.12 says so.
- `MovementParams` calls `exp()` once at set-up; bit-identical results on other machines are not required (A-023).
- The builder's mutation checks cannot be repeated by a read-only reviewer.

## 4. Next action (what is left)

1. `git diff HEAD -- docs/TESTING_GUIDE.md` (109 added, 3 removed): read section 9 and check that its rules
   match the suites (rule 2: no literal tick count; the re-pinning rule of the free-run hashes).
2. Search `^func test_` in `tests/core` and in `tests/movement/test_movement_config.gd` and
   `test_movement_params.gd`: confirm that each class of AC1 has behaviour tests (the nine suites pass in the
   reproduced run; their bodies were not read, except the vectors of `test_sim_hash.gd`).
3. Optional: the fixtures `r5_network`, `unlisted_folder`, `clean`; the builder's handover.
4. Return the structured verdict: `task_id` `REV-01-sim-core-movement`, `reviewed_task_id`
   `01-sim-core-movement`, `reviewed_sha` `babefade5634c779d1576dc4dcfa51ca7a0c3efd`. **PASS unless step 1 or 2
   finds a defect.** Cite the commands of section 2 as reproduced by session 1, or run `tools/dev/import` and
   `tools/dev/run_tests` again (about 20 s together).

Tool limits met: each Bash call must be one plain command; `git hash-object` is denied; a tool output above
about 30 KB is stored where it cannot be read, so use `git blame -s -L a,b <file>` or a narrower command.
