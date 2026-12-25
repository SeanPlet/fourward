# Commands of task 01-status-docs-diagnose

Every command run by this task, from the repository root, one per call, with its real outcome.
HEAD `71e8c7abd177` on `dev/fourward-autonomy`; session 1 and session 2, both 2026-12-25.

## 1. Diff of the three tracked documents (population of the text this lineage wrote)

1. `git diff HEAD -U0 --output=development/autonomy/evidence/01-status-docs-diagnose/docs_diff_u0.txt -- README.md docs/DEVELOPMENT_STATUS.md docs/KNOWN_ISSUES.md`
   -> exit 128: `fatal: could not open '.../docs_diff_u0.txt' for writing: No such file or directory` (the folder did
   not exist yet; this file was written first to create it, then the command was repeated, see 1.2).
2. The same command again -> exit 0, no output; `docs_diff_u0.txt` written (hunks: README 13 hunks / 60 added lines,
   DEVELOPMENT_STATUS 22 hunks, KNOWN_ISSUES 9 hunks, among them `@@ -234,0 +247,55 @@` = section G).
3. Session 2, Grep tool, count of `^\+[^+]|^\+$` in `docs_diff_u0.txt` -> `279`. The sums of the `+c,d` counts of
   the hunk headers: README 60, DEVELOPMENT_STATUS 147 (131 of them in lines 1 to 171, 16 after line 172),
   KNOWN_ISSUES 72 (55 in section G); 60 + 147 + 72 = 279.

## 2. The reviewed snapshots exist locally

- `git cat-file -t 11ab6f2c6223875a72b9aa278891f44ae9d3a511` (snapshot of review 1) -> `commit`
- `git cat-file -t b7aff17dfcf53a92b4c9e723a8976f08b8d907a9` (snapshot of review 3) -> `commit`

## 3. Were the statements named by reviews 2 and 3 already in the text of review 1?

Each a single `git grep -n -F -e "<text>" 11ab6f2c6223875a72b9aa278891f44ae9d3a511 -- <file>`; every one matched (exit 0):

| Text searched | Named by | Match in snapshot 11ab6f2c |
|---|---|---|
| `warm-up` | S3-I6 | README.md:54 ("5 s warm-up and 20 s measured") |
| `Blender 5.3.0` | S3-I6 | docs/DEVELOPMENT_STATUS.md:61 (and :309, a task-log row) |
| `2027-01-03` | S3-I6 | docs/DEVELOPMENT_STATUS.md:150 |
| `no renderer change` | S3-I6 | docs/DEVELOPMENT_STATUS.md:29 |
| `stress_heavy` | S3-I6 | docs/DEVELOPMENT_STATUS.md:49 (and :263, :312, :313) |
| `33.3 m/s` | S3-I6 | docs/GAME_DESIGN.md:78 (line 83 now) |
| `grace of 12` | S3-I6 | docs/GAME_DESIGN.md:156 (line 163 now) |
| `four colour variants` | S2-I5 | docs/DEVELOPMENT_STATUS.md:43, :233, :309; docs/GAME_DESIGN.md:194 |
| `about 11 minutes` | S2-I5 | README.md:50 |
| `10 ticks` | S2-I5 | docs/GAME_DESIGN.md:93 |
| `one preset` | S2-I5 | docs/DEVELOPMENT_STATUS.md:50 (and :199) |
| `1 % low of at least 50 FPS` | S2-I5 | docs/DEVELOPMENT_STATUS.md:123 |
| `the ledger holds no review task for it` | S3-I1 | docs/DEVELOPMENT_STATUS.md:119 |

Session 2, the three statements of S2-I5 that session 1 had not searched (same command form, all exit 0):

| Command | Named by | Output |
|---|---|---|
| `git grep -n -F -e "about 65 s" 11ab6f2c... -- README.md` | S2-I5 | `README.md:48:` the row "One scripted race through the shell, headless (about 65 s)" |
| `git grep -n -F -e "as much" 11ab6f2c... -- docs/GAME_DESIGN.md` | S2-I5 | `docs/GAME_DESIGN.md:209:interaction. The HUD costs about as much p99 as the four racers in the stress corridor (entry 2 of` |
| `git grep -n -F -e "denied to three" 11ab6f2c... -- README.md docs/DEVELOPMENT_STATUS.md development/autonomy/evidence/01-status-docs/consistency_check.md` | S2-I5 | `consistency_check.md:51` (the row whose only source was `docs/KNOWN_ISSUES.md` KI-030), `docs/DEVELOPMENT_STATUS.md:62` and `:147` |

So all 14 statements named by S2-I5 (7) and S3-I6 (7) stood in the text that review 1 examined.

## 4. Size of the part of DIAGNOSIS.md that repair prompts receive

- Session 1: `wc -c development/autonomy/evidence/01-status-docs-diagnose/DIAGNOSIS.md` (plan section only, ASCII)
  -> `5603` (below the 6000 characters of `tools/fourward_autonomy/fwa/supervisor.py` line 1474).
- Session 2, after the revisions of the plan: `wc -c development/autonomy/evidence/01-status-docs-diagnose/DIAGNOSIS.md`
  printed `6252`, then `6019`, then `5956`, `5980` and, for the final plan part, `5965` (each measured before the
  evidence part was appended; the file has LF line ends, Grep for `\r` found none, and it is ASCII, so bytes equal
  characters). `tools/fourward_autonomy/fwa/util.py` line 136 reads the file as UTF-8 text; `supervisor.py` line 1474
  keeps `diag[:6000]`: the plan with its end marker (5965 characters) was inside. The evidence part was then appended
  below the marker with an Edit that kept the marker line unchanged.
- Session 2, after two later edits of the plan (the verifier bullet: a shorter rule for a direct source, bare names,
  `bad_ref` and `indirect` also over sections 1 to 5; step 5: the renderer-repeat lines and the second renderer
  row): `head -c 6000 development/autonomy/evidence/01-status-docs-diagnose/DIAGNOSIS.md` prints the whole plan, the
  line `<!-- END OF THE PART GIVEN TO REPAIR PROMPTS -->`, then `\n## Evidence\n\nEvery item` (24 characters) and
  stops. So the plan part is 5976 characters and a repair prompt receives all of it with the marker.

## 5. Read-only checks of session 2

| Command or tool | Outcome |
|---|---|
| `git status --short` | The same 8 modified and 16 untracked paths as the snapshot at the start of the session (no other writer) |
| `git diff a731e76 71e8c7a -Grendering --stat -- project.godot` | No output, exit 0: no line of `project.godot` that changed between the Phase 00 gate commit and HEAD matches `rendering` |
| `git diff a731e76 71e8c7a --stat -- project.godot` | ` project.godot \| 366 +++...` and `1 file changed, 366 insertions(+)`: additions only, no deletion |
| Grep `rendering\|Forward Plus` in `project.godot` | line 15 `config/features=PackedStringArray("4.8", "Forward Plus")`, line 407 `[rendering]`, line 409 `rendering_device/driver.windows="d3d12"` |
| Grep `consistency-check-incomplete-and-indirect` in `development/autonomy/*.json` | `tasks.json:9143` `"review:consistency-check-incomplete-and-indirect": 3`; `reviews/REV-01-status-docs-1.json:179`, `-2.json:193`, `-3.json:185`; `QUALITY_ISSUES.json:143`, `:271`, `:384` |
| Grep `"id": "(01-status-docs[^"]*\|REV-01-status-docs)"` in `tasks.json` | 9224 `01-status-docs`, 10604 `REV-01-status-docs`, 10770 `-fix1-1`, 10951 `-fix1-2`, 11144 `-fix2-1`, 11324 `-diagnose`, 11510 `-fix3-1`, 11589 `-fix3-2` (the `id` key closes each object) |
| Read `tasks.json` 11513 to 11591 (`01-status-docs-fix3-2`) | class `S`, prereqs `01-status-docs-diagnose`, scope the four documents, ROADMAP, TESTING_GUIDE and `evidence/01-status-docs/consistency_check.md`; issue S3-I6 only; acceptance = the nine of the root plus "All listed defects are fixed with fresh evidence"; status `PENDING`, sessions 0 |
| Read `tasks.json` 9093 to 9143 (`01-status-docs`) | class `S` (9093), AC3 (9113) "Every count, result or state in the four documents appears in consistency_check.md ...", status `REVIEW`, sessions 2 (9136) |
| Read `tasks.json` 3788 to 3831 (`00-status-docs`) | class `F0` (3788), sessions 4 (3831); its check criterion (3812) names categories: "engine version, hardware, renderer decision, budgets, paths, task ids, command forms, links" |
| Grep the history entries of the repairs in `tasks.json` | fix1-1 RUNNING 06:20:28Z (10744) -> PASSED 06:24:16Z (10750); fix1-2 06:25:22Z (10928) -> 06:26:52Z (10934); fix2-1 06:37:24Z (11119) -> 06:40:09Z (11125); each "session 1 claude-sonnet-5-5/high" |
| Read `tasks.json` 11146 to 11148 (`last_result` of fix2-1) | "S2-I5: `consistency_check.md` now cites a file or command output for each of the seven statements the reviewer named" |
| Read `reviews/REV-01-status-docs-1.json` 176 to 187, `-2.json` 190 to 201, `-3.json` 182 to 193 | I5, S2-I5, S3-I6 with their `actual_evidence`; `fix_hypothesis` of I5 and S2-I5 begins "Add the missing rows" |
| Read `tools/fourward_autonomy/fwa/review.py` 106 to 162 | line 110 `max_cycles` (config 3), 116 count >= 3 is recurring, 120 to 121 block when diagnosed and a count > 3, 124 to 139 one diagnose task, 151 class of a repair = root class (S), 155 acceptance template |
| Read `tasks.py` 151 to 170, `supervisor.py` 213 to 242 | sort by phase, priority, ledger index (168 to 169); `task = eligible[0]` (235): one task at a time, so fix3-1 runs before fix3-2 |
| Read `supervisor.py` 1462 to 1477, Grep `diagnosis` in `prompts.py` | 1471 to 1474 every task of the lineage gets `diag[:6000]`; `prompts.py` 124 to 125 use it in `build_prompt` only; `review_prompt` (164) does not |
| Grep `config.json` | 38 S = `claude-sonnet-5-5` / `high`; 41 `budget_guard_usd` S 15; 52 `max_wall_s` S 5400; 57 `max_repair_cycles` 3 |
| Glob `development/**/.gdignore`; Read `tests/hygiene/test_scripts.gd` 1 to 130 | `development/.gdignore` exists; the hygiene suite scans `res://scripts`, `res://scenes`, `res://tests` only (line 8): an evidence script cannot break import or tests |
| Grep `consistency_probe` in `evidence/00-status-docs/` | run as `tools/dev/godot --headless -s res://development/autonomy/evidence/00-status-docs/consistency_probe.gd` (COMMANDS.md 357 and 883, exit 0) |
| Grep and Read `evidence/01-performance-baseline/` | `COMMANDS.md` 257 (R9 = "No relaxation (section 7 of that document)"), 1124 `DECISION R6 cost_ms=0.962 bound_ms=1.011 reserved_share_ms=4.165 unreserved_ms=4.165 outcome=confirmed`, 1147 `RUN_INTEGRITY files=104 problems=0 ...`, 1221 to 1240 the comparison table ending `BENCH_BUDGET_OK limits=17 breaches=0`, 1257 "Zero headroom in 12 rows is expected"; `tables.md` 11 ("all 104 result files"), 36 (p99 2.562), 74 (R6 0.962 ms), 78 to 81 (R9 (1) to (4), "no breach"); `bench/INDEX.md` 124 (E1 `baseline` p99 2.562) |
| Grep of the unlisted statements (E5) in the documents and in `consistency_check.md` | in the documents: README 3, 4, 35, 56; GAME_DESIGN 48, 49, 92, 142, 150, 172, 210, 227; STATUS 116, 117. In the check: no match except an `F4` inside the colour `#EF4444` (line 52, not a claim) |
| Grep counts: `\S` and `^\|[-\|: ]+\|\s*$` in `docs/GAME_DESIGN.md` and `README.md` | GAME_DESIGN 189 non-blank lines, 16 `\|---\|` separators plus 7 empty header rows `\| \| \|` (23 matches): 173 units; README 83 non-blank, 3 separators: 80 units |
| Grep `"reviewed_sha"` in `reviews/REV-01-status-docs-*.json` | line 8 of each: `-1` `11ab6f2c6223...`, `-2` `bac4d8dad281...`, `-3` `b7aff17dfcf5...` (so `11ab6f2c` is the tree of review 1) |
| Read `evidence/01-renderer-repeat/COMMANDS.md` 800 to 811 | `$ git diff HEAD -- project.godot export_presets.cfg` / "Exit 0, no output: neither file changed."; the numstat shows only `docs/RENDERER_DECISION.md` (436 added, 1 removed) |
| Grep `files=100 \|files=4 ` and related in `evidence/01-performance-baseline/*.md` | `COMMANDS.md` 1044 `BENCH_INDEX_OK files=100 valid=100 ...bench/INDEX.md`, 1051 `BENCH_INDEX_OK files=4 valid=4 ...bench_debug/INDEX.md`, 1036 "100 release files = 25 configurations ... 4 debug" |
| Grep `"id": "(REV-)?00-status-docs[^"]*"` in `tasks.json`; Read 3829 to 3840 | only `00-status-docs` (3910), no review task of its own; `status` `PASSED` (3830), `fingerprints` `{}` (3833), `verdicts` `[]` |
| Read `handovers/01-status-docs.md` 8 to 11 | line 10: "`consistency_check.md` (complete except rendered-run rows depend on CMD 7)"; line 11: "NOT yet done: `docs/DEVELOPMENT_STATUS.md` is still the OLD Phase 00 head" |
| Grep `^#{1,3} \|^\| KI-0(35\|40\|59\|63) ` in `docs/KNOWN_ISSUES.md` | `## Status values` 111, sections A 138, B 149, C 163, D 197, E 215, F 238, G 248; with `-o`: KI-059 at 191 and KI-063 at 195 (section C), KI-040 at 231 and KI-035 at 236 (section E), KI-059 at 275 and KI-063 at 279 (section G) |
| Grep `^#{1,3} ` in `docs/DEVELOPMENT_STATUS.md` | `## Phase 00 task log` 173, `## Phase 01 task log` 205, `## Where to look` 320: the head is lines 1 to 172 |

## 6. Gate checks (session 2)

Run twice: first after the evidence part was appended, then again after the last edit of DIAGNOSIS.md (the later
edits of plan steps 3 and 5 and of E1, E4, E6 and E7). Both runs gave the same result; the numbers below are of the first run, the second run's
differ only in the duration.

1. `tools/dev/import` -> exit 0. Output: the banner `Godot Engine v4.8.stable.steam.6b1d9928d -
   https://godotengine.org`, the steps of `first_scan_filesystem` and `loading_editor_layout`, each ending `[ DONE ]`.
   No `ERROR:`, `Parse Error:`, `SCRIPT ERROR:` or `WARNING:` line.
2. `tools/dev/run_tests` -> exit 0. Last lines:
   ```
   TESTS_DURATION run_msec=57364 since_engine_start_msec=57551
   TESTS_INFO passed=703 skipped=0 engine_warnings=0 filter=<none>
   TESTS_SUMMARY suites=86 tests=703 failed=0
   ```
   86 `TEST_SUITE` lines, each `failed=0 skipped=0`. Three `ERROR:` blocks, the probes that tests provoke on purpose:
   `tests/app/test_scripted_race_runs.gd:190` ("probe error of the error log test"), `:198` ("probe error after the log
   was removed") and `tests/racers/test_racer_visual.gd:141` (the missing model scene `no_such_racer.tscn`).
3. After the last edit of DIAGNOSIS.md: `tools/dev/import` -> exit 0, the same output, no error or warning line;
   `tools/dev/run_tests` -> exit 0, `TESTS_DURATION run_msec=56660 since_engine_start_msec=56844`,
   `TESTS_INFO passed=703 skipped=0 engine_warnings=0 filter=<none>`, `TESTS_SUMMARY suites=86 tests=703 failed=0`,
   the same three probe `ERROR:` blocks.

This task changed no game file: its writes are this folder and `development/autonomy/handovers/01-status-docs-diagnose.md`.
