# GATE-01 independent phase gate review (Phase 01: Runner fundamentals)

Reviewer: fresh session, claude-opus-5-5, effort max (D-028 fallback). Date 2026-12-25.
Reviewed snapshot: `ecc5563021e501bee46f4d30f634d66a7ac2f443` on `dev/fourward-autonomy`. `git status` at start:
only `development/autonomy/HANDOVER.md`, `RUN_LOG.jsonl` and `tasks.json` modified (supervisor bookkeeping;
`git diff HEAD` read in full: launch record of this gate, timestamps, `commit` of 01-status-docs).

## Commands run by this reviewer (repository root, one per call) and their outcomes

| # | Command | Outcome |
|---|---|---|
| 1 | `git status`; `git rev-parse HEAD`; `git diff HEAD --stat`; `git diff HEAD` | HEAD ecc5563...; three supervisor ledger files modified, nothing else |
| 2 | `git diff --stat <reviewed_sha> <commit>` for all 12 Phase 01 review/commit pairs (sim-core a995999/bbde801, collision 0967582/d44dec7, race-sim 5d808e1/87a509f, race-loop 3ea9bde/a162213, camera 9082768/a52db70, rig 3779332/f140348, hud d958c8f/3226a28, latency 2cf2a79/61f2372, corridor 27fc0ee/dc6b354, renderer 83be16c/e98fd61, perf 950d419/71e8c7a, status e406967/ecc5563) | Every pair differs only in `development/autonomy/` ledgers, handovers, review records and review evidence: each PASS verdict binds to the committed content |
| 3 | `tools/dev/import` | exit 0; `first_scan_filesystem` and `loading_editor_layout` DONE; no ERROR / SCRIPT ERROR / Parse Error |
| 4 | `tools/dev/run_tests` | exit 0; `TESTS_SUMMARY suites=86 tests=703 failed=0`; `TESTS_INFO passed=703 skipped=0 engine_warnings=0`; `TESTS_DURATION run_msec=57189`; only the three deliberate probe ERROR blocks (error-log test x2, missing racer model test) |
| 5 | `tools/dev/godot --headless -s res://tests/race/finish_runs.gd -- --out=res://development/autonomy/evidence/GATE-01/finish_runs_gate.jsonl` | exit 0; `FINISH_RUNS_SUMMARY races=10 clean=10 not_clean=0 tick_rate=60`; every line clean, 0 hits/falls/recoveries/stalled/overlap/engine errors, `hashes_equal` true, finish tick 3794; the ten final/sample hashes equal those quoted in `docs/DEVELOPMENT_STATUS.md` |
| 6 | `tools/dev/capture res://scenes/boot/boot.tscn --resolution 1920x1080 -- --run=race --script-runs=10 --out=res://development/autonomy/evidence/GATE-01/rendered_finish_runs_gate.jsonl` | rendered (D3D12, RTX 3080 Ti) ten-race run in the race screen; result in `rendered_finish_runs_gate.jsonl` and `rendered_run_summary.md` of this folder |
| 7 | `git diff --stat 71e8c7a ecc5563 -- scripts scenes resources tests project.godot export_presets.cfg assets` | empty: no code or data changed after the measured performance baseline |
| 8 | `git diff --stat e98fd61 71e8c7a -- scripts scenes resources project.godot export_presets.cfg assets` | only the benchmark recorder/harness and the new Phase 01 budget file (instrument change made before the exports, per entry 2 section 1) |
| 9 | `git log --oneline -40`; `git show --stat 9ca7e9c`; `git ls-files` (4 files) | D-028 owner decision for the Opus 5.5 max fallback; the 4 files with a user-profile path are tracked |

Grep/Read checks (no command): `clean_finish_checker.gd` implements every clause of plan 4.1; the ten clean
scripts differ (e.g. clean_02 vs clean_03 timings and actions); `tests/data/test_movement_defaults.gd` pins the 12
baseline values of 01 plus 5 lanes and checks each citation against the pack text; `tests/camera/test_stable_view.gd`
uses the plan 4.3 limits unchanged; MASTER 6 camera ranges confirmed (follow camera 7.2 m / 4.5 m / FOV 62 /
pitch 15.5 inside them); latency `INDEX.md` and `latency_summary_output.txt`; `PERFORMANCE_BUDGETS.md` (all) and
`PERFORMANCE_REPORT.md` entry 2 (sections 1-15); `QUALITY_ISSUES.json`; `BLOCKERS.md` (empty); DECISIONS D-003,
D-027, D-028; `docs/plans/PHASE_01.md` (PLAN-01 deliverable, examined directly as the gate's duty, KI-041).

## Criteria

| ID | Status | Basis |
|---|---|---|
| AC1 10 consecutive clean finishes | PASS | Rows 5 and 6; earlier logs of 01-race-simulation, 01-playable-race-loop, 01-follow-camera, 01-placeholder-racer-rig, 01-hud-shell, 01-status-docs; recovery scripts finish (`test_recorded_scripts.gd` 9 tests pass) |
| AC2 Responsive input, latency recorded | PASS | `evidence/01-input-latency-tick-rate/latency/INDEX.md`: exported release build, frame cap 120, 60 tps: p99 25.573 and 17.821 ms (300 presses each, spread over frame and tick phase, no allowance) against 33.3 ms; L1 lost/doubled 0 in all 16 files; L2 exceptions are presses during a minor recovery; tests/input and test_race_screen pass (row 4). Not re-measured here (exported build writes outside this folder); device/display latency and feel unverified (KI-007) |
| AC3 Stable view and recoveries | PASS | Row 4: tests/camera 3 suites 26 tests (V2-V7), tests/data/test_camera_defaults 7 (V1), test_camera_avoidance (V6), tests/movement 18 suites 163 tests incl. test_recovery 14, test_sweep_cases 5, test_no_tunnelling 5, test_lane_change_hits 6, test_slide_volume 5 |
| AC4 Baseline frame-time and stress-scene report | PASS | `docs/PERFORMANCE_REPORT.md` entry 2: exported release build, 104 valid runs indexed; baseline p99 2.562 ms, mean 1.630 ms, 1 % low 346.78 FPS, 0 hitches; layers, profiles, 720p/1080p/proxy, sweep, cold runs, full race and 5 consecutive races, capture `evidence/01-performance-baseline/captures/baseline.png` |
| AC5 All tasks PASSED with independent review; no open critical/major | PASS | tasks.json: PLAN-01 and the 12 builds PASSED; 11 major builds + 01-status-docs have PASS records bound to their commits (row 2); PLAN-01 examined here; QUALITY_ISSUES: all Phase 01 issues minor and closed; BLOCKERS empty; no KNOWN_ISSUES entry judged critical/major for this phase |
| AC6 Import and tests on the gate snapshot | PASS | Rows 3 and 4 |
| AC7 Performance vs budgets; no regression; no relaxation | PASS | BUDGETS sections 1-7 unchanged, section 8 derived by the section 6 method on the exported release build; 09 targets and 4.165 ms unreserved share unchanged (A-053 on measured reserved cost 0.962 ms); 3/3 baseline runs inside all 17 limits; entry 2 vs entry 1 differences explained by scene; instrument defects KI-061/KI-062 explained by control data; row 7 shows the measured code is the gate code |
| AC8 DEVELOPMENT_STATUS accurate, no unverified claims, no backlog scope | PASS | Every per-area suite count in "What exists" equals row 4; final verification rows match rows 3-5; ledger states are explicitly dated "while this file was written"; unverified items labelled; nothing of Phases 02-10 or the backlog described as built |
| EXT1 Lower-spec hardware | EXTERNAL_UNVERIFIED | No second machine; recorded as unverified/blocked (KI-003, report entry 2 section 15); `low` profile and render scale 2.0 labelled proxies only |

## Visual and performance matrix (13 section 3; 08 section 7, Phase 01-02 scope)

| Area | Status | Notes |
|---|---|---|
| UI and HUD (pitch 2, 6) | PASS at shell scope, not final | Corner layout of 08 section 5 at 1920x1080, 1280x720 and 2560x1080: large rank + four ordered rows with athlete accent and local highlight top-left; RACE n, authoritative time and slim progress top-right (no LAP 1/3); angled dark FLOW panel with segmented empty meter bottom-left; large italic speed with KM/H bottom-right (12 m/s = 043, 18 m/s = 065); clear centre; 08 palette. Open by design: portraits/emblems (07), licensed display type (KI-008, 09), FLOW values (02), module slot (06). Not accepted as final art |
| Athletes (1,4,5,6) | N/A for Phase 01 | Phase 07 owns athletes; the racer is a labelled temporary placeholder (red/purple/yellow/blue variants) used for mechanics only |
| Metro Madness (5-8) | N/A for Phase 01 | Phase 08 owns production scenery; the stress corridor is a labelled PROTOTYPE whose warm pink/purple/peach/cyan palette does not contradict the direction |
| Motion and VFX (5-8,12) | N/A for final; camera stability covered by AC3 | Camera framing within MASTER 6 ranges; the gap to the 17_live_race framing (horizon 26.9 % vs 40 %) is recorded as KI-049 for the athlete/scenery phases |
| Performance (09) | PASS at Phase 01 scope | Exported release benchmarks, four-racer stress corridor, distributions, cold/warm, race-to-race; no target claimed met; lower-spec EXT1 unverified |

## Findings

- **Minor (new): user-profile path in tracked files beyond KI-039.** A path that contains the owner's first name
  (redacted here) stands in `development/autonomy/reviews/REV-01-renderer-repeat-1.json` lines 198 and 202,
  `development/autonomy/reviews/REV-01-stress-corridor-1.json` line 214 and
  `development/autonomy/evidence/REV-01-stress-corridor/COMMANDS.md` line 13 (absolute `--out=` paths of earlier
  reviewers), besides `development/autonomy/handovers/01-placeholder-racer-rig.md` line 280, which KI-039 already
  names. D-003 says home paths are redacted. The first name is already public through the remote URL and commit
  identity, so the added exposure is negligible; it does not fail a gate criterion.
- **Minor (known, KI-063):** report entry 2 section 12 has no build column; section 14 item 6 says twelve
  zero-headroom limits where the table shows eleven.
- Not defects for this gate: KI-049 (pitch framing), KI-057 (stress racers share a lane), KI-059 (57.2 s of the
  60 s test budget), KI-061/KI-062 (instrument follow-ups), KI-043 (first-frame hitches).

## Images inspected

`Fourward_Development_Pack_V5_3/references/approved_pitch/page-02.png`, `page-06.png`, `17_live_race.png`;
`development/autonomy/evidence/01-hud-shell/comparisons/cmp_c05_page-06_1920x1080.png`;
`.../01-hud-shell/captures/c05_race-hud_four-racers-after-swap_1920x1080.png`,
`c05_race-hud_long-name_1280x720.png`, `uw_c05_race-hud-four-racers-after-swap_2560x1080.png`;
`development/autonomy/evidence/01-follow-camera/comparisons/cmp_k01_17-live-race_1920x1080.png`;
`development/autonomy/evidence/01-performance-baseline/captures/baseline.png`.
