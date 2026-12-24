# Review notes: REV-01-hud-shell (independent review of 01-hud-shell)

Reviewed snapshot `d958c8f63835693b8f4d6834de5d72518c4ab101` (HEAD `f1403486ad08` + the uncommitted files of
the task), 2026-12-24, reviewer claude-opus-5-5 effort max, read-only apart from this folder and the
handover the supervisor asked for.

## Commands run by the reviewer (repository root)

| Command | Outcome |
|---|---|
| `git status` / `git rev-parse HEAD` / `git diff HEAD --stat` | HEAD f1403486ad08; 14 modified tracked files, new scripts/ui, scenes/ui, resources/ui, capture fixture, tests/ui, evidence |
| `git diff HEAD -- scripts/app/race_screen.gd` | Old overlay (countdown/result labels with colour overrides, restart button) replaced by `RaceHud` on the Overlay layer; rival recordings added to `start_race` |
| `tools/dev/import` | Exit 0; `first_scan_filesystem` and `loading_editor_layout` end with `[ DONE ]`; no `ERROR:`, `SCRIPT ERROR:` or `Parse Error:` line |
| `tools/dev/run_tests` | Exit 0; `TESTS_SUMMARY suites=78 tests=661 failed=0`; `TESTS_DURATION run_msec=56200`; `engine_warnings=0`; only the three probe `ERROR:` blocks of test_scripted_race_runs (2) and test_racer_visual (1) that existed before; tests/ui 3 suites (5+8+6) and tests/capture/test_hud_capture (3) pass |
| `git status --short -- project.godot tests/project` | No output: unchanged |
| `git diff HEAD --stat -- docs/VISUAL_REFERENCE_MAP.md` | 1 line changed (the 4.1 ultrawide note only) |
| Grep `"clean": true` in evidence rendered_finish_runs.jsonl | 10 lines |
| Read evidence compare_finish_logs_output.txt | `COMPARE_RESULT lines=10 equal_lines=10 problems=0 node_counts=[187]`; every line `unequal_keys=0 unequal_to_earlier=0 clean=true dropped_ticks=0` |
| Grep `check=` / `check=[^o]` / `failed_checks=[1-9]` in hud_capture_*.log | 27 `check=` entries (9 per size), none other than ok, no failed checks |
| Grep docs for TD-040, ASSET_LICENSES 2.6, DEVELOPMENT_STATUS 01-hud-shell, ARCHITECTURE section 5 | All present |

## Images opened

References: `17_live_race.png`, `page-02.png`, `page-06.png`. All 27 captures (9 states at 1920x1080, 1280x720
and `uw_` 2560x1080) and all 6 comparison sheets of `development/autonomy/evidence/01-hud-shell/`.

## Findings

- Corner layout matches 08 section 5 and the reference by eye: rank plate (gold top edge, yellow ordinal,
  white "/ n") with compact rows and the local row filled in its athlete colour top left; RACE n, time
  mm:ss.mmm and a slim point-to-point progress bar with the three checkpoint marks and a yellow finish
  top right; angled dark FLOW panel with 10 unlit segments and no number bottom left; large italic speed
  with small KM/H bottom right (043 at 12 m/s); centred 3 / GO before and briefly after the start; end
  panel bottom centre below y 0.80. Relative positions within about 2 % of 17_live_race.png.
- Palette values in the theme equal the nine hex values of 08 section 3 (checked by hand and by test).
- Every capture carries the in-engine / temporary-assets label; sheets have 960x540 panels at equal
  aspect with the labels of VISUAL_REFERENCE_MAP 4.5 and a footer of differences with owning phases.
- Not HUD defects, outside the task scope (recorded in CAPTURES.md differences 3 and 8): the
  after-swap frame shows the placeholder rig in its rest pose in the air (rig/animation, Phase 07); in
  recovery-major the racer is hidden inside the purple crash obstacle (world/camera of other tasks).
- Phase 01 placeholders (engine font, flat panels, no portraits, greybox world) are valid for this shell
  task only; they are not final visual acceptance (13 section 3; Phase 09 owns the final HUD).

Verdict: PASS against AC1 to AC11.
