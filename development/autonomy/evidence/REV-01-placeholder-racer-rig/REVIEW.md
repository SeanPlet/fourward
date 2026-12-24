# Independent review REV-01-placeholder-racer-rig

Reviewed task `01-placeholder-racer-rig`, snapshot `3779332766322e9a0e2f0e3180d170012371ef50` (working tree on HEAD
`9ca7e9ce8f4967e8c8841f1b219ed124b7819e86`). Reviewer: claude-opus-5-5, effort max, session 1. Date 2026-12-24.
**Verdict: PASS** (AC1 to AC10 pass on current evidence; no open issue).

## Commands run by the reviewer (real outcomes)

| # | Command | Outcome |
|---|---|---|
| 1 | `git status` | Only the task files of the scope plus the five supervisor files |
| 2 | `git rev-parse HEAD` | `9ca7e9ce8f4967e8c8841f1b219ed124b7819e86` |
| 3 | `wc -c asset_sources/.gdignore assets/characters/placeholder_racer.glb assets/characters/placeholder_racer.glb.import` | 0, 159480, 279118 bytes |
| 4 | `sha256sum assets/characters/placeholder_racer.glb` | `6d55a5f76e2ade5a9c7763e2367a298fff5bf1fcd113883da68dee11ee67acc9` |
| 5 | `tools/dev/import` | Exit 0; steps `first_scan_filesystem`, `loading_editor_layout` only; no ERROR, WARNING, `SCRIPT ERROR:` or `Parse Error:` line |
| 6 | `tools/dev/run_tests` | Exit 0; `TESTS_DURATION run_msec=53455`; `TESTS_INFO passed=639 skipped=0 engine_warnings=0`; `TESTS_SUMMARY suites=74 tests=639 failed=0`; only the three deliberate `ERROR:` blocks (two probe errors of `tests/app/test_scripted_race_runs.gd`, the fallback of `tests/racers/test_racer_visual.gd:141`); no `SCRIPT ERROR:` / `Parse Error:` |
| 7 | `tools/dev/blender --python-exit-code 1 --python asset_sources/characters/placeholder_racer/generate_placeholder_racer.py -- --out=development/autonomy/evidence/REV-01-placeholder-racer-rig/regen_run1.glb` | Exit 0, `RACER_GEN_OK`, bytes=159480, sha256 `6d55a5f7...acc9`: a third run, byte-identical to the asset; counts 4 surfaces, 704 triangles, 656 vertices, 4 materials, 15 bones, 9 clips |
| 8 | `sha256sum` of `regen_run1.glb` and the asset | Identical |
| 9 | `git diff --stat HEAD` | 19 modified files, all in scope or supervisor files |
| 10 | Glob `**/*.blend*`; Glob `asset_sources/**/*`; Glob of the 28 captures | No `.blend`; `.gdignore`, generator, report only; 28 PNGs present |
| 11 | `tools/dev/capture res://scenes/boot/boot.tscn --resolution 1920x1080 -- --run=race --script-runs=10 --out=res://development/autonomy/evidence/REV-01-placeholder-racer-rig/rendered_finish_runs.jsonl` (background, nothing else running) | Exit 0; `RACE_RUNS_SUMMARY races=10 clean=10 not_clean=0 tick_rate=60 nodes_first=131 nodes_most=131 node_growth=0 max_ticks_in_frame=2 dropped_ticks=0`; every race `finish_tick` 3794, `hashes_equal` true, 0 hits/falls/recoveries/stalled/overlap ticks/engine errors |
| 12 | Grep of `final_hash`/`samples_hash` in `development/autonomy/evidence/01-race-simulation/finish_runs.jsonl` | All ten pairs equal to this reviewer's rendered run and to the builder's `compare_finish_logs.log` |

Denied (no approval surface): a Bash `grep` (the Grep tool was used instead) and `rm` of `regen_run1.glb`. That
file stays in this folder; it is byte-identical to `assets/characters/placeholder_racer.glb` (provenance in
`docs/ASSET_LICENSES.md` section 2.5) and may be dropped before a commit.

## Images opened

All 14 captures at 1920x1080 (r01 to r14) and r02, r13, r14 at 1280x720. Each carries the label "TEMPORARY
ASSET: placeholder racer of task 01-placeholder-racer-rig | not production art, not an athlete of Phase 07";
`scripts/capture/racer_capture.gd` sets the same label before every saved shot at both sizes. Content matches
`CAPTURES.md`: boxes-and-capsules figure with white boots and accent soles; front/side/rear; nine readable key
poses; four variants recoloured on the accent surface only (#EF4444, #A855F7, #FACC15, #38BDF8); rear view in
the greybox race at tick 240 with clip `run`. Placeholder only: not judged as athlete art (Phase 07), as the
task defines; 13 section 3 keeps such captures valid for mechanics gates only.

## Notes (no defect)

- "One skeleton" (AC7): each variant has its own `Skeleton3D` node (needed for its own pose) while the `Skin`,
  mesh and animation library are shared resources and the bone rests are equal (tested). TD-039 item 5 says
  "skeleton" for this; ART_ASSET_PLAN 1.2 states it exactly.
- `_expected` in `tests/racers/test_racer_clip_selector.gd` restates the selector rules, but the suite also
  asserts coverage (idle, run, lane change, jump, fall, land, slide on `clean_01`) and the clip order of the
  minor-hit, major-hit and fall scripts on real recorded races.
- The `.import` file is 8 273 lines (KI-053, recorded); `RacerVisual extends RacerStandIn` (KI-054, recorded).
