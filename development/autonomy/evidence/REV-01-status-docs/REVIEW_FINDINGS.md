# REV-01-status-docs — findings

Reviewed task `01-status-docs`, snapshot `11ab6f2c6223875a72b9aa278891f44ae9d3a511`, HEAD `71e8c7abd177`
(uncommitted working tree). Reviewer: claude-opus-5-5, effort max. Verdict: **NEEDS_FIX** (seven minor issues).

## Commands run by the reviewer (repository root, one command per call)

| Command | Outcome |
|---|---|
| `git rev-parse HEAD` | `71e8c7abd1774bf6cae173e49b3e67bd7e92c057` |
| `git status --short` | README, roadmap, status, known issues modified; supervisor ledgers modified; evidence folder, handover, `docs/GAME_DESIGN.md` untracked |
| `git diff --stat HEAD` | 7 files: 4 scope documents + 3 supervisor ledgers; nothing under scripts/, scenes/, resources/, tests/, assets/; no TECHNICAL_PLAN, PERFORMANCE_REPORT or PERFORMANCE_BUDGETS change |
| `git diff HEAD -U0 --output=…/status_diff_u0.txt -- docs/DEVELOPMENT_STATUS.md` | Head rewritten; Phase 00/01 task-log rows unchanged; Phase 01 intro, one new row and "Where to look" edited |
| `git diff HEAD --output=…/known_issues_diff.txt -- docs/KNOWN_ISSUES.md` | Header note, KI-059/KI-040 sentences, KI-063 new, KI-035 moved to E, section G new |
| `git diff a731e76 -U0 --output=…/known_issues_phase01_diff.txt -- docs/KNOWN_ISSUES.md` | Shows KI-042 was opened in Phase 01 (task `01-collision-recovery` note: "KI-042 is new … 42 entries") |
| `git diff HEAD --output=…/roadmap_diff.txt -- docs/DEVELOPMENT_ROADMAP.md` | Only state columns, the section 2 intro and the paragraph after section 3 changed; deliverable, gate and owning-phase cells unchanged |
| `git log --format="%h %ad %s" --date=short -60` | Commit hashes quoted in the roadmap and STATUS G5 match |
| `tools/dev/import` | exit 0, no ERROR / Parse Error / SCRIPT ERROR line |
| `tools/dev/run_tests` | exit 0, `TESTS_SUMMARY suites=86 tests=703 failed=0`, `run_msec=56949`, `engine_warnings=0`; only the three deliberate probe ERROR blocks |
| `tools/dev/godot --headless -s res://tests/race/finish_runs.gd -- --out=res://development/autonomy/evidence/REV-01-status-docs/finish_runs_reviewer.jsonl` | exit 0, `FINISH_RUNS_SUMMARY races=10 clean=10 not_clean=0 tick_rate=60`; all ten `final_hash`/`samples_hash` equal to the builder's `finish_runs.jsonl` |
| `git ls-files development/autonomy/handovers` | Handovers are tracked (they will be committed to the public remote) |
| two `git grep` calls | Denied by the permission rules; not retried (Read/Grep used instead) |

## Files and images inspected
COMMANDS.md, consistency_check.md, handover, cut_old_head.gd, finish_runs.jsonl, rendered_finish_runs.jsonl,
race_run_headless.jsonl; README.md, docs/GAME_DESIGN.md, docs/DEVELOPMENT_STATUS.md (head, task-log intro, new row),
the diffs above; resources: movement/simulation/camera/hud configs, greybox course, five obstacles; project.godot input
map; scripts/input/input_settings.gd; scripts/racers/racer_clip_selector.gd; scripts/debug/debug_tools.gd;
tests/data/test_movement_defaults.gd, test_camera_defaults.gd, test_obstacle_data.gd; 01_FLOW_AND_MOVEMENT.md.
Images opened: g03 jump, g11 finish, g12 collision display, bench/stress_status_smoke.png — each carries its
TEMPORARY ASSET / PROTOTYPE label and matches the builder's description.

## Verified correct
All GAME_DESIGN tunable values against the data files; key bindings (A/D/arrows, W/up, Space+A, S/down+B); course data
(760 m, finish 720 m, checkpoints 190/370/550, start lanes 2/1/3/0, 3 s, 110 s, four anchors); script counts (core 9,
movement 10, race 11; 14 greybox scripts; 4 stress scripts; 9 clips); docs/*.md = 15; living documents 10 of 16; every
rendered-run fact of STATUS row 5; sampled matrix evidence paths (G1–G8, EXT1) exist; no document claims a met target,
a done external item or final art (search hits are all negations).

## Issues (all minor)
1. `ki-042-missing-from-phase01-opened` — KI-042 was opened by Phase 01 (`01-collision-recovery`) and closed by
   `01-race-simulation`. STATUS "Known issues" paragraph, KNOWN_ISSUES section G ("Opened by Phase 01 (21)") and
   consistency_check section 5 give 21 (KI-043 to KI-063). Correct: 22 (KI-042 to KI-063; 41 entries at the Phase 00
   gate, 63 now). Same count in the KNOWN_ISSUES header note and the STATUS task-log row if quoted.
2. `game-design-tunable-test-overclaim` — GAME_DESIGN line 13: "a test compares each default with a table that cites
   its source". True for movement, simulation, camera, course and obstacles; false for `InputSettings` (4 values; script
   defaults, no data table test) and `HudConfig` (3 values; only range checks).
3. `game-design-hud-no-interaction-wrong` — GAME_DESIGN section 8: "the HUD asks for no interaction". The HUD end
   panel holds a Restart button (`scripts/ui/hud_end_panel.gd`; `RaceScreen.offer_restart`; TECHNICAL_PLAN line 2144),
   visible in `captures/g11`. The restart is also not described in section 5 or 8.
4. `game-design-scheduled-blocker-returns-omitted` — GAME_DESIGN section 4 describes the scheduled blocker as one move
   of 24 m in 2.0 s after 0.5 s; the data has `returns = true` ("back and forth without end", TD-031 item 10;
   asserted by `tests/data/test_obstacle_data.gd`).
5. `consistency-check-incomplete-and-indirect` — consistency_check rows 78–80 support the input defaults, camera ranges
   and event types only by TECHNICAL_PLAN text (AC3 forbids support only by another document; the data files and
   tests exist and agree). Counts of the four documents missing from the check: 14 recorded scripts, 4 stress
   scripts, 9 clips, "10 of 16" / "six other" living documents. The 21-opened count is endorsed from "the ranges".
6. `status-phase00-log-sd-references-stale` — the head now defines SD as `evidence/01-status-docs/`, but the kept
   table above the Phase 00 task log still says "Present state … 14 suites, 142 tests … SD section 3" (now 86/703 in
   the new SD section 3) and the Phase 00 rows cite "SD section n" of `00-status-docs`. Needs a scoping note.
7. `handover-user-profile-path` — `development/autonomy/handovers/01-status-docs.md` line 19 holds a
   `C:\Users\<name>\AppData\Local\Temp\claude\…` path. Handovers are tracked and the remote is public (D-003;
   PHASE_01 convention 7: no file holds personal data). Redact to `%TEMP%\…` or drop the path.

Note (no issue): import was not re-run after the very last document edits (COMMANDS.md section 12 says so); the
reviewer's own import and test runs on the current tree pass, so AC9 holds on current evidence.
