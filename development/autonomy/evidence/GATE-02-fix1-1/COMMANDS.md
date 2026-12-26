# Commands of task GATE-02-fix1-1 (repair of GATE-02 review findings, cycle 1)

Run from the repository root on 2026-12-27 at HEAD `32666ca543ac` (`dev/fourward-autonomy`), each command as its own
call. **EVR** = this folder. The review is `development/autonomy/reviews/GATE-02-1.json`; its findings file is
`development/autonomy/evidence/GATE-02/FINDINGS.md`.

## 1. Facts behind GATE-02-1 (the lineage re-review of 02-phase02-performance-fix1-2)

### 1.1 `git log -1 --format="%H %ci %s" ebbf65c945ea261926bb84b869d82241feec85af`

```
ebbf65c945ea261926bb84b869d82241feec85af 2026-12-26 22:40:43 +0200 chore(wip): checkpoint mission snapshot for REV-02-phase02-performance
```

22:40:43 +0200 = 2026-12-26T20:40:43Z.

### 1.2 `git ls-tree --name-only ebbf65c945ea261926bb84b869d82241feec85af -- development/autonomy/evidence/02-phase02-performance-fix1-2/tables3.md development/autonomy/evidence/02-phase02-performance-fix1-2/COMMANDS.md development/autonomy/handovers/02-phase02-performance-fix1-2.md`

```
development/autonomy/evidence/02-phase02-performance-fix1-2/COMMANDS.md
development/autonomy/evidence/02-phase02-performance-fix1-2/tables3.md
development/autonomy/handovers/02-phase02-performance-fix1-2.md
```

### 1.3 `git diff --stat ebbf65c945ea261926bb84b869d82241feec85af 10729bc1cef6cdf5a8b37e5b7bc7ca638d8ef3a3`

```
 development/autonomy/HANDOVER.md                   |    6 +-
 development/autonomy/QUALITY_ISSUES.json           |   44 +-
 development/autonomy/RECOVERY_MANIFEST.json        |   25 +-
 development/autonomy/RUN_LOG.jsonl                 |    7 +
 .../probe/probe_rev2.json                          |  515 ++++
 .../REV-02-phase02-performance/regen_tables2.gd    |   40 +
 .../REV-02-phase02-performance/regen_tables3.gd    |   40 +
 .../report_and_budgets_diff.txt                    | 2897 ++++++++++++++++++++
 .../REV-02-phase02-performance/session2_notes.md   |   43 +
 .../REV-02-phase02-performance/tables2_regen.md    |  645 +++++
 .../REV-02-phase02-performance/tables3_regen.md    |  744 +++++
 .../handovers/REV-02-phase02-performance.md        |   50 +-
 .../reviews/REV-02-phase02-performance-2.json      |  212 ++
 development/autonomy/tasks.json                    |   49 +-
 14 files changed, 5248 insertions(+), 69 deletions(-)
```

Between the reviewed snapshot `ebbf65c` and the commit `10729bc` of `02-phase02-performance-fix1-2` only supervisor
ledgers and the files of the review itself changed: no document, script, test, resource or result file. The review
therefore reviewed the fix1-2 state.

### 1.4 Ledger and review record (Read / Grep, no command output beyond the lines quoted)

- `development/autonomy/tasks.json` lines 18012-18015 (history of `02-phase02-performance-fix1-2`, id at line 18279):
  `"at": "2026-12-26T20:39:29Z", "from": "RUNNING", "to": "PASSED", "note": "checks passed; awaiting lineage re-review"`.
- `development/autonomy/tasks.json` lines 17041-17043 (verdicts of `REV-02-phase02-performance`, id at line 17089):
  `"at": "2026-12-26T20:51:28Z"`, `"sha": "ebbf65c945ea261926bb84b869d82241feec85af"`,
  `"record": "development/autonomy/reviews/REV-02-phase02-performance-2.json"`; history lines 17060-17069: session 2
  started 20:40:40Z, `"to": "PASSED", "note": "review PASS"` at 20:51:28Z; line 17091 `under_review_sha` ebbf65c.
- `development/autonomy/reviews/REV-02-phase02-performance-2.json`: line 2 `"recorded_at": "2026-12-26T20:51:28Z"`,
  line 8 `"reviewed_sha": "ebbf65c945ea261926bb84b869d82241feec85af"`, line 9 `"verdict": "PASS"`, lines 113-115
  criterion `G6-gate` `"status": "DEFERRED"` (R19 item 3, KI-071, D-030).

Order of events: fix1-2 checks passed 20:39:29Z, review session 2 started 20:40:40Z, snapshot 20:40:43Z, review PASS
20:51:28Z. The statement "-fix1-2 awaits the lineage re-review" was false when `02-status-docs` wrote it at HEAD
`10729bc`, which already held the review record (1.3).

## 2. Facts behind GATE-02-2 (README draw-call peak)

### 2.1 `tools/dev/godot --headless -s res://scripts/benchmark/tools/compare_results.gd -- --result=res://development/autonomy/evidence/02-phase02-performance-fix1-2/bench3/density_4_scale1_warm3.json --budget=res://resources/benchmark/budget_phase01_stress_corridor.json`

Exit code 1 (expected: the Phase 01 file has no room for the Phase 02 items, KI-069; the verdict is R19's).

```
Godot Engine v4.8.stable.steam.6b1d9928d - https://godotengine.org

BENCH_BUDGET result=res://development/autonomy/evidence/02-phase02-performance-fix1-2/bench3/density_4_scale1_warm3.json budget=res://resources/benchmark/budget_phase01_stress_corridor.json
budget: Phase 01 stress corridor scene budgets (provisional)
result: label=density_4_scale1_warm3 renderer=forward_plus/d3d12 build=release viewport=1920x1080 preset=stress_flow layers=all density=4 quality=high render_scale=1 run_kind=warm frames=10313 hash=ac8c13d58936
metric                                     limit      value  headroom  status
---------------------------------  -------------  ---------  --------  ------
frame_time_ms.p99                      max 4.165      3.058    +1.107      ok
render_counts.draw_calls.mean            max 267        282       -15  BREACH
render_counts.draw_calls.max             max 285        311       -26  BREACH
render_counts.primitives.mean         max 116552     118748     -2196  BREACH
render_counts.primitives.max          max 135392     138022     -2630  BREACH
render_counts.objects.mean               max 346        408       -62  BREACH
composition.distinct_materials            max 55         79       -24  BREACH
composition.mesh_surfaces                max 268        304       -36  BREACH
memory.texture_bytes.max           max 310738944  311001088   -262144  BREACH
memory.video_bytes.max             max 394166272  402554880  -8388608  BREACH
composition.lights                         max 1          1         0      ok
composition.shadow_casting_lights          max 1          1         0      ok
composition.particle_emitters             max 10         10         0      ok
composition.particle_count               max 376        376         0      ok
nodes.count.max                          max 482        566       -84  BREACH
colliders.collision_shapes                max 12         12         0      ok
colliders.physics_bodies                   max 4          4         0      ok
BENCH_BUDGET_BREACH limits=17 breaches=10
```

### 2.2 Grep of the result file and of the budgets

- `development/autonomy/evidence/02-phase02-performance-fix1-2/bench3/density_4_scale1_warm3.json`: line 757 and 968
  `"density": 4.0`, line 897 `"engine_build_type": "release"`, lines 954-956 `"render_scale": { "requested": 1.0,
  "applied": 1.0 }`, line 971 `"label": "density_4_scale1_warm3"`; the tool prints `render_scale=1` (2.1).
- `development/autonomy/evidence/02-phase02-performance-fix1-2/tables3.md` line 449 (read):
  `| density_4_scale1_warm3 | render_counts.draw_calls.max | 285 | 311 | +2 | +19 | +0 | +3 | +24 | 287 | **no** |`.
- `docs/PERFORMANCE_BUDGETS.md` lines 604-607 (section 9.6): "by R19 item 3, the highest draw calls of one warm run at
  density 4 and render scale 1.0 (`density_4_scale1_warm3`: 311 against the Phase 01 limit 285) are not accounted
  for by the additions measured at density 4 (+24), by 2 draw calls".
- `development/autonomy/evidence/02-phase02-performance-fix1-2/tables3.md` line 449: R19 item 3, 311 - 24 = 287
  against 285 (read by the review, GATE-02 FINDINGS #23).

311 - 24 = 287; 287 - 285 = 2 (arithmetic). The row is at render scale 1.0, not under the render-scale 2.0 proxy.

## 3. Edits (each line kept as one line; no line of the five documents moved)

| File | Line | Change |
|---|---|---|
| `docs/DEVELOPMENT_STATUS.md` | 25 | "`-fix1-2` awaits the lineage re-review" replaced by: `-2` is the lineage re-review of `-fix1-2` (PASS 20:51:28Z on `ebbf65c` of 20:40:43Z, which holds the fix1-2 work; checks of fix1-2 passed 20:39:29Z; G6 DEFERRED under D-030) |
| `docs/DEVELOPMENT_STATUS.md` | 117 | G4 record: the same fact with the review record and `git diff --stat ebbf65c 10729bc`; Open cell: only G6 (KI-071, deferred by D-030); the review of `02-status-docs` has passed since (`REV-02-status-docs-4`, PASS at `908f8ae`, 23:08:07Z) |
| `docs/DEVELOPMENT_STATUS.md` | 514 | task-log row of `02-status-docs`: the same false clause corrected ("the gate review was not done when this row was written"; the lineage re-review was already done) |
| `docs/DEVELOPMENT_ROADMAP.md` | 42 | Phase 02 state cell: the same fact as line 25 |
| `README.md` | 33-34 | "one peak of draw calls at density 4 and render scale 1.0, in the warm run `density_4_scale1_warm3`: 311 less the 24 of the Phase 02 additions is 287, against the Phase 01 limit of 285" |
| `development/autonomy/evidence/02-status-docs/consistency_check.md` | rows 45, 46; section 11; new section 13 | rows 45 and 46 corrected in place; the five index rows regenerated (below); section 13 records the repair |

`GATE-02` reads `"status": "PENDING"` in the ledger (`development/autonomy/tasks.json` line 748, read on 2026-12-27), so
"`GATE-02` is `PENDING`" in STATUS lines 25 and 150 and "`GATE-02` is pending" in ROADMAP line 42 stay true.
`development/autonomy/reviews/REV-02-status-docs-4.json`: line 2 `"recorded_at": "2026-12-26T23:08:07Z"`, line 8
`"reviewed_sha": "908f8ae18af42134c84876fbc7c05ec6ca803058"`, line 9 `"verdict": "PASS"`.

## 4. Coverage index of the consistency check

4.1 Before the edits:
`git diff 10729bc1cef6cdf5a8b37e5b7bc7ca638d8ef3a3 -U0 --output=development/autonomy/evidence/GATE-02-fix1-1/docs_diff_u0_before.txt -- README.md docs/DEVELOPMENT_STATUS.md docs/KNOWN_ISSUES.md docs/GAME_DESIGN.md docs/DEVELOPMENT_ROADMAP.md` (no output), then
`tools/dev/godot --headless -s res://development/autonomy/evidence/02-status-docs-fix2-1/claim_coverage.gd -- --mode=verify --diff=res://development/autonomy/evidence/GATE-02-fix1-1/docs_diff_u0_before.txt --out=res://development/autonomy/evidence/GATE-02-fix1-1/verify_before.txt` (exit 0):

```
UNITS_PER_DOC RM=39 GD=180 ST=157 KI=45 RD=10
COVERAGE units=431 rows=162 diff_stale=0 missing=0 stale=0 token_gaps=0 todo=0 bad_ref=0 indirect=0 no_claim=1 dup=0
COVERAGE_OK
```

4.2 After the edits: the same `git diff` with `--output=development/autonomy/evidence/GATE-02-fix1-1/docs_diff_u0.txt`
(no output), then verify with `--diff=res://development/autonomy/evidence/GATE-02-fix1-1/docs_diff_u0.txt --out=res://development/autonomy/evidence/GATE-02-fix1-1/verify_after_edit.txt`
(exit 1, as it must; the tool sees exactly the five changed rows):

```
STALE RM:30-38 (hash differs)
TOKEN_GAP RM:30-38: 1.0; 311; 24
STALE ST:25 (hash differs)
TOKEN_GAP ST:25: 2026-12-26; 20; 51; 28; 40; 43; 39; 29
STALE ST:117 (hash differs)
TOKEN_GAP ST:117: 908f8ae; 51; 28; 40; 43; 39; 29; 08; 07
STALE ST:514 (hash differs)
TOKEN_GAP ST:514: ebbf65c
STALE RD:41-42 (hash differs)
TOKEN_GAP RD:41-42: ebbf65c; 20; 39; 29; 51; 28
UNITS_PER_DOC RM=39 GD=180 ST=157 KI=45 RD=10
COVERAGE units=431 rows=162 diff_stale=0 missing=0 stale=5 token_gaps=5 todo=0 bad_ref=0 indirect=0 no_claim=1 dup=0
```

4.3 `tools/dev/godot --headless -s res://development/autonomy/evidence/02-status-docs-fix2-1/claim_coverage.gd -- --mode=skeleton --diff=res://development/autonomy/evidence/GATE-02-fix1-1/docs_diff_u0.txt --sources=res://development/autonomy/evidence/GATE-02-fix1-1/sources.txt --out=res://development/autonomy/evidence/02-status-docs/consistency_check.md` (exit 0):
`SKELETON units=431 rows=162 todo=0 bad_keys=0 diff_stale=0`. Then
`git diff --stat -- development/autonomy/evidence/02-status-docs/consistency_check.md README.md docs/DEVELOPMENT_STATUS.md docs/DEVELOPMENT_ROADMAP.md`:

```
 README.md                                                      |  4 ++--
 .../autonomy/evidence/02-status-docs/consistency_check.md      | 10 +++++-----
 docs/DEVELOPMENT_ROADMAP.md                                    |  2 +-
 docs/DEVELOPMENT_STATUS.md                                     |  6 +++---
 4 files changed, 11 insertions(+), 11 deletions(-)
```

(only the five index rows changed in the check at that point; rows 45/46 and section 13 were edited afterwards).

4.4 Verify with `--out=res://development/autonomy/evidence/GATE-02-fix1-1/verify_final.txt`, run after the skeleton and
again after section 13 was written (exit 0 both times):

```
UNITS_PER_DOC RM=39 GD=180 ST=157 KI=45 RD=10
COVERAGE units=431 rows=162 diff_stale=0 missing=0 stale=0 token_gaps=0 todo=0 bad_ref=0 indirect=0 no_claim=1 dup=0
COVERAGE_OK
```

## 5. Configured checks (after the last edit of the documents)

5.1 `tools/dev/import`: exit 0; `first_scan_filesystem` and `loading_editor_layout` reached `[ DONE ]`; no `ERROR:`,
`SCRIPT ERROR:` or `Parse Error:` line.

5.2 `tools/dev/run_tests`: exit 0. Last lines:

```
TESTS_LONG held_back=16 included=0
TESTS_DURATION run_msec=59710 since_engine_start_msec=59944
TESTS_INFO passed=868 skipped=0 engine_warnings=0 filter=<none>
TESTS_SUMMARY suites=118 tests=868 failed=0
```

Every `TEST_SUITE` line `failed=0`. The only `ERROR:` blocks are the three deliberate probes (`tests/app/test_scripted_race_runs.gd:201`
and `:209`, `tests/racers/test_racer_visual.gd:141`). No `SCRIPT ERROR:` or `Parse Error:` line. 59.710 s is 0.290 s under the
60 s rule of `docs/TESTING_GUIDE.md` section 1 (KI-066 stays OPEN; no test or code changed in this repair).

No code, test, tunable, budget, limit or measured value changed (`git diff --stat` in 4.3 lists only documents).
