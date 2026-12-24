# REV-01-playable-race-loop: reviewer working notes (session 2)

Reviewed snapshot: 5ecdc22ccc24c9badb0d4f93614988ae7ccc1286 (working tree on HEAD 87a509f).
Session 2: 2026-12-24, 11:45 to about 12:40 SAST. The full state and the next action are in
`development/autonomy/handovers/REV-01-playable-race-loop.md`; this file is the short form.

## Result of session 2
- All twelve criteria AC1 to AC12 judged PASS; no issue found.
- Returned with status partial on the supervisor's wrap-up message (75 % context): the reviewer's own
  repeat of the rendered ten-race run was still running (4 of 10 races written, all clean and equal to the
  headless log).

## Commands run (outcomes)
- tools/dev/import: exit 0, no error line.
- tools/dev/run_tests: exit 0, suites=66 tests=584 failed=0, run_msec=53414, engine_warnings=0.
- tools/dev/godot --headless -- --smoke-frames=120: BOOT_OK, exit 0.
- tools/dev/godot --headless -- --run=bogus: BOOT_FAILED unknown target, exit 1.
- tools/dev/godot --headless -- --run=benchmark --warmup=0 --duration=1: one BENCH_RESULT line, exit 0.
- git diff HEAD --numstat -- project.godot: 366 0.
- git status --short -- scripts/core scripts/movement scripts/race scripts/benchmark resources: empty.
- find ... -newer <g01 capture>: only tests/app/test_scripted_race_runs.gd (evidence is current).
- tools/dev/capture res://scenes/boot/boot.tscn --resolution 1920x1080 -- --run=race --script-runs=10
  --out=res://development/autonomy/evidence/REV-01-playable-race-loop/rendered_finish_runs_review.jsonl
  (background): 4 of 10 lines seen, each clean, hashes equal to the headless log, nodes 111/111.
- tasklist: denied (not needed).

## Images opened (24)
captures/g01 to g12 of development/autonomy/evidence/01-playable-race-loop/captures at 1920x1080 and at
1280x720. Each shows the state that CAPTURES.md names and the complete TEMPORARY GREYBOX label.

## Hash comparison done by eye (builder's rendered log against the headless log of 01-race-simulation)
clean_01 23abd347a94d1d27 / 0b6eb0e8f9e399b0; clean_02 66782f5c00fb5108 / 28289a6bbee6d5a7;
clean_03 66782f5c00fb5108 / 6b9e1217b5f0e421; clean_04 400ce517152ac8ad / 43ee7d28faabbbda;
clean_05 772d7d0535dd12fb / 34c376f1302a571d; clean_06 6fc88bcfbbf6a706 / 45f01b7daf0a0040;
clean_07 63771fbae7ed0387 / 183c91cc4786fec6; clean_08 1600036b8d4fce03 / 5a8306f68d99c6bf;
clean_09 1752a8da8b33681f / 1a140f633ab56b48; clean_10 1bae848fb88b7d61 / 0b0e419f369285fb.
Equal in both files, with finish tick 3794 and fraction 0.537312303970785 in every line.
