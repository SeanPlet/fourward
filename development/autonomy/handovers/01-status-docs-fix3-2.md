# Handover 01-status-docs-fix3-2 (checkpoint, session 1)

Goal: close the population of the claim-coverage index (S3-I6 + diagnosis plan `evidence/01-status-docs-diagnose/DIAGNOSIS.md`).
Method: machine-checked section 9 "Coverage index" of `development/autonomy/evidence/01-status-docs/consistency_check.md`.

## Files in `development/autonomy/evidence/01-status-docs-fix3-2/`
- `claim_coverage.gd`: tool, modes `skeleton` / `verify` / `control`. `--sources=a,b,c` takes several keyed sources files
  (`DOC:a-b | source`, DOC = RM GD ST KI, no `|` in the source, paths in backticks, `EV/` `SD/` expanded by the tool).
  Skeleton with `--out=<check file>` splices rows between `<!-- ROWS-BEGIN -->` / `<!-- ROWS-END -->` (add those markers and
  `## 9. Coverage index` + intro at the END of the check first). Verify prints `COVERAGE ...` and `COVERAGE_OK`.
  Run: `tools/dev/godot --headless -s res://development/autonomy/evidence/01-status-docs-fix3-2/claim_coverage.gd -- --mode=skeleton --diff=res://development/autonomy/evidence/01-status-docs-fix3-2/docs_diff_u0.txt --sources=res://.../sources_RM.txt,res://.../sources_GD.txt,... --out=res://<file>`
- `docs_diff_u0.txt`: made at HEAD 71e8c7a before my last doc edits -> MUST BE RE-MADE after the last document edit:
  `git diff 71e8c7a -U0 --output=development/autonomy/evidence/01-status-docs-fix3-2/docs_diff_u0.txt -- README.md docs/DEVELOPMENT_STATUS.md docs/KNOWN_ISSUES.md` (worked once; population first run: 476 units).
- `sources_GD.txt` DONE (all GD units keyed). `sources_RM.txt` DONE (all RM units keyed). `skeleton_0.md` = first skeleton (scratch).
- NOT YET: `sources_ST.txt` (STATUS lines 1-172 + added 177-180, 208-210, 318, 323-324, 327, 329, 332-333, 337-338) and `sources_KI.txt` (added lines of KNOWN_ISSUES per the diff: ~hunks at 102-110, 126-128, 134-135, 191, 195, 207, 211, 231, 236, 247-301 + my new edits).

## Document edits made this session (documents are NOT yet frozen)
Found: PERFORMANCE_REPORT section 14 item 6 says "twelve of the seventeen limits have no headroom"; `EV/01-performance-baseline/COMMANDS.md` lines 1217-1240 (and my rerun of compare_results on baseline_warm2.json) show ELEVEN zero-headroom limits, 17 limits. Fixed my documents (report not edited):
- STATUS G7 row: "eleven ... in the run baseline_warm2 (EV/01-performance-baseline/COMMANDS.md lines 1229 to 1239, repeated in EV/01-status-docs-fix3-2/COMMANDS.md section 5 ...) ... KI-063"; STATUS row `01-status-docs` (line 318): "Two wrong statements of entry 2 ..."
- KNOWN_ISSUES: KI-063 row (section C, ~line 195) gets a second-wrong-statement sentence; header note line 108; section G row title (line 279) and note (line 297-298) now say two statements.
- STILL TO DO for consistency: `consistency_check.md` section 3 row "Twelve of the seventeen limits..." must be changed to eleven with source COMMANDS.md lines 1229-1239; add finding F-8 (twelve vs eleven) and F-7 (coverage index) in section 8; section 5 row KI-063 wording ("the one wrong statement") if any; GAME_DESIGN unaffected. Also check STATUS head "KI-063" mentions in G8 ("A statement of another document ... KI-063") still true.

## Facts gathered (for COMMANDS.md of this task, section numbers I promised in sources)
Sources cite `EV/01-status-docs-fix3-2/COMMANDS.md` sections - WRITE THAT FILE with:
- section 2 File searches (Glob): `resources/obstacles/*.tres` (5: low_barricade, overhead_sign, full_blocker, gap, scheduled_blocker); `resources/maps/**/*.tres` (greybox_course, stress_corridor_course, 14 greybox_scripts: clean_01..10, clean_18, recovery_minor/major/fall; 4 stress_scripts); `resources/benchmark/*` (preset_representative, preset_heavy, preset_stress_representative, preset_stress_heavy, quality_low/medium/high, budget_09_reference_targets.json, budget_phase00_greybox_scene.json, budget_phase01_stress_corridor.json, stress_movement_config.tres, stress_race.tres); `docs/*.md` (15 files); `scripts/{core,movement,race}/*.gd` (9, 10, 11 files); fonts glob (ttf otf woff woff2 under assets/resources/scenes/scripts): none; `docs/plans/*` and `development/autonomy/reviews/REV-01-*.json` Globs still to run; `assets/` lists characters, environments.
- section 3 `ls` outputs: `ls scripts tests scenes assets resources`; `ls Fourward_Development_Pack_V5_3 development/autonomy`; `ls tests/data tests/movement tests/race tests/input ...`; `ls tools/dev` (to run); Greps: no `powerstep|active_card|boost` in scripts/movement, race, app; `PhysicsServer|get_world_3d|space_state|Jolt|RigidBody|CharacterBody` only in scripts/camera/follow_camera.gd and follow_camera_avoidance.gd; `rebind|remap` only scripts/input/race_input_sampler.gd:118; `func _process` list; fonts: resources/ui/fourward_theme.tres lines 3-5.
- section 4 Greps for `meets` in README (line 27 negation only) and GAME_DESIGN (none); still run for STATUS and KNOWN_ISSUES.
- section 5: compare_results of baseline_warm2.json against budget_phase01_stress_corridor.json (printed 17 limits, 11 with headroom 0, `BENCH_BUDGET_OK limits=17 breaches=0`).
- section 1 git: `git rev-parse --abbrev-ref HEAD` = dev/fourward-autonomy; `git diff a731e76 71e8c7a -Grendering --stat -- project.godot` = no output; `git ls-tree 71e8c7a docs/DEVELOPMENT_STATUS.md` = blob e1804409...; `git log --oneline -20` (as in gitStatus); the diff command above.
Denied: two Bash greps with `^#{1,3}` pattern (denied; used the Grep tool instead). Do not retry them.

## Update (checkpoint 2)
- `sources_ST.txt` WRITTEN (all ST units keyed, incl. added lines). `docs_diff_u0.txt` RE-MADE after the twelve->eleven edits (KI units: diff lines 448-455, 459-461, 465-466, 469, 471, 474, 476-478 (KI-035 row is a '-'/'+' pair: + line 478 is KI-039), 481, 483, 486-539).
- NEXT: write `sources_KI.txt`: keys are KNOWN_ISSUES.md line numbers, found by Grep -n (`KI-059 |`, `KI-063 |`, `KI-039 |`, `KI-040 |`, `KI-035 |`, `^## G`, `^\| KI-0(4[2-9]|5|6)` rows of section G, the header note 102-109, lines 126-128 and 134-135, line 207). Use the units the tool lists: run skeleton once with all three sources and read the TODO KI keys from `--out`.
- Greps to run and log in FX COMMANDS section 4: `ACCEPTED|verdict|PASS` in STATUS matrix; `meets` in STATUS/KNOWN_ISSUES; D-025/D-014/D-016 in DECISIONS.md; `KI-061` in tasks.json titles; "Powerstep, perfect dodge/slide" in 05; `^# Entry` in PERFORMANCE_REPORT; `^## 5` in ARCHITECTURE; headings of RENDERER_DECISION; GAME_DESIGN scope grep (FLOW|Powerstep|boost|rails|cards|AI).

## Update (checkpoint 3, final of session 1; status partial)
KNOWN_ISSUES.md unit lines (new numbering, from the re-made diff): 102-109 (header note), 126-128, 134-135, 191 (KI-059), 195 (KI-063), 207, 211 (KI-039), 231 (KI-040), 236 (KI-035), then section G: 248 heading, 250-252, 254, 256 th, 258-279 (rows KI-042..KI-063; row k at 258+(k-42)), 281-285, 287-291, 293-295, 297-301.
Section-number checks of G rows done (headings exist): 01-playable-race-loop 6.2, 7.1, 8.2; 01-input-latency-tick-rate 5.2, 11.3; 01-performance-baseline 5; 01-placeholder-racer-rig 3.3, 3.5; 01-stress-corridor 4.2, 4.3, 5.2, 6.5.
OPEN FINDING (check, fix or record): section G row KI-042 (KI-258 line) cites `EV/01-race-simulation/COMMANDS.md` section 5.5, but that section is "Step cost and replay cost"; KI-042's mutation row is at line 770 of that file (table row 11, "KI-042: only up to the anchor") and the course test `tests/race/test_race_course.gd` line 219 (`test_a_gap_needs_an_anchor_with_nothing_between_the_two`) exists. Fix the pointer in docs/KNOWN_ISSUES.md (find its section heading near line 770 first), then re-make the diff.
Other open points: ST sources cite `EV/01-input-latency-tick-rate/latency/INDEX.md`, `EV/REV-01-*` dirs, `EV/01-follow-camera/CAPTURES.md` etc.: the verifier's BAD_REF will list any absent path; fix the source text, not the documents. Section 3 row "Twelve of the seventeen limits" of consistency_check.md still says twelve: change to eleven with source COMMANDS.md 1229-1239; add F-7 (coverage index) and F-8 (twelve vs eleven, KI-063 second statement) to section 8. No section 9 exists in the check yet; no skeleton run with ST/RM/GD sources yet (only the first no-source skeleton ran).
Nothing has been run for the final import/tests yet by this task.

## Remaining steps (in order)
1. Write `sources_ST.txt` and `sources_KI.txt` (re-read diff `docs_diff_u0.txt` hunk lines after re-making it; line numbers shift if documents are edited again).
2. Edit consistency_check.md: section 3 row twelve->eleven, F-8, F-7; append `## 9. Coverage index` intro (rule, both commands, HEAD 71e8c7a, date 2026-12-25, abbreviations CMD/SD/EV/FX, "any later edit of the four documents runs skeleton and verify again until COVERAGE_OK", summary line) + markers.
3. Re-make diff; run skeleton with all four sources + `--check=` + `--out=<check>`; run verify; fix MISSING / BAD_REF / INDIRECT (sections 1-5 rows 64, 65, 66, 69, 113 and others will be flagged INDIRECT: re-source per plan step 5: EV/01-performance-baseline/COMMANDS.md 1044,1051,1124,1147, tables.md 11,36,74,78-81; project.godot 15,407,409; EV/01-renderer-repeat/COMMANDS.md 800-810).
4. Negative control: `--mode=control --check=... --out=res://.../check_minus_row.md` then verify `--check=` that copy must exit 1.
5. Write `EV/01-status-docs-fix3-2/COMMANDS.md`; run `tools/dev/import`, `tools/dev/run_tests`, boot smoke `tools/dev/godot --headless -- --smoke-frames=120`, ten-finish headless command (out into fix3-2 folder); `git rev-parse HEAD`, `git status --short`, `git diff --stat`.
6. Return structured output only after `COVERAGE_OK` on the final text; else status partial.
