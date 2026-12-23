# Handover: PLAN-01 (Plan phase 01: Runner fundamentals)

_Session 2 ended on 2026-12-23 at the supervisor's 78 % context message with status **partial** (session 1
ended the same way). Repository HEAD `a731e76` on `dev/fourward-autonomy`._

## SESSION 3 PROGRESS (2026-12-23). Read this first; it supersedes the section "START HERE" below

- **Step 1 done:** `proposed_tasks.json` read in full (unchanged).
- **Step 2 done:** all six edits (a) to (f) are applied to `docs/plans/PHASE_01.md` (hand-off row of KI-032
  to KI-037; V7 and "V1 to V7" in sections 4.3, 5 and 7; the L3 allowance; "Debug tools" and "Fixed places"
  in section 4.4; table rows 1, 4, 8, 9 and 12 of section 5; the graph of section 6 with the edge 8 to 9).
- **Step 3 done:** `tools/dev/import` exit 0 without error lines; `tools/dev/run_tests` exit 0 with
  `TESTS_SUMMARY suites=14 tests=142 failed=0`. Both outputs are in `COMMANDS.md` sections 2 and 3.
- **Spot-checks done, no change needed:** the export command of task 8 equals the text of A-042
  (`docs/TECHNICAL_PLAN.md` line 77); `tools/dev/run_build` accepts `builds/*.exe`; `tools/dev/export` writes
  `builds/<name>/<name>.exe`; `/builds/` is git-ignored; `apply_plan` (`supervisor.py` lines 904 to 963) was
  read again and agrees with the check script (a task without prerequisites gets `PLAN-01` as its
  prerequisite, as row 1 of the table in plan section 5 says). `proposed_tasks.json` is **unchanged**; the
  check script was run again in session 3 and printed the same thirteen lines, ending with
  `PLAN_CHECK_OK tasks=12 max=12 protected_globs=26 fable_globs=7` (`COMMANDS.md` section 4).
- **`git status --short`** at the end: only the supervisor ledgers, this handover, the evidence folder
  `PLAN-01` and `docs/plans/PHASE_01.md`.
- **Step 4:** the structured output is returned with status complete and the twelve objects of
  `proposed_tasks.json` copied unchanged. **If this session ended without it** (no `plan_applied` event, no
  `01-*` task in the ledger): do nothing else, read `proposed_tasks.json` and return it; every other step is
  finished.

## START HERE (session 3). This section supersedes "State" and "Next action" further down

**On disk and verified:**

- `docs/plans/PHASE_01.md`: complete as written in session 1, but **not yet aligned** with six decisions of
  session 2 (the edits are listed in step 2).
- `development/autonomy/evidence/PLAN-01/proposed_tasks.json`: the 12 task objects, final.
- `development/autonomy/evidence/PLAN-01/check_proposed_tasks.gd`: applies the rules of `apply_plan`. Run in
  session 2: exit code 0, 12 `TASK` lines, `PLAN_CHECK_OK tasks=12 max=12 protected_globs=26 fable_globs=7`
  (complete output in `development/autonomy/evidence/PLAN-01/COMMANDS.md` section 1).
- **Not run in any session:** `tools/dev/import`, `tools/dev/run_tests`.
- **No `proposed_tasks` have been returned to the supervisor yet.**

**Keep the context small. Read only this section, then `proposed_tasks.json` in full (it must be copied into
the structured output). Do not read the pack, other documents or the notes further down: sessions 1 and 2
both ran out of context by reading.**

1. Read `development/autonomy/evidence/PLAN-01/proposed_tasks.json` (it is long; nothing else is needed).
2. Edit `docs/plans/PHASE_01.md` with `Edit` (find each place with `Grep`; do not read the whole file):
   a. Section 2, last table row ("Stale state statements in five documents ..."): the owner cell `12` becomes
      `1 (KI-032 to KI-034), 10 (KI-037), 11 (KI-036), 12 (KI-035, `docs/GAME_DESIGN.md`)`.
   b. Section 4.3: after the `V6` bullet add: `- **V7.** Every point of the track surface from 10 m to 80 m
      ahead of the racer, across all five lanes, projects inside the viewport, and each hazard of the greybox
      course is inside the frame while it is between 27 m and 2 m ahead of the racer (1.5 s at 18 m/s; MASTER
      6: "enough look-ahead to read obstacles").` Change "V1 to V6" to "V1 to V7" wherever it occurs
      (sections 5 and 7).
   c. Section 4.2, bullet L3: append "Where an injection cannot be spread over the frame phase, the full
      frame interval of the condition is added to every sample as a labelled allowance, and the verdict is
      taken on that value."
   d. Section 4.4: in the bullet "Debug tools" add "The latency instrument of task 8 is not a debug tool: it
      is an instrument of the tools layer beside the benchmark harness, because it must run in an exported
      release build, where the debug module is not loaded (TD-014)." Add a bullet "**Fixed places.** The
      script of the race screen lives in `scripts/app`; recorded input scripts are data beside the course
      under `resources/maps/`; the ten-finish command is `tools/dev/godot --headless -s
      res://tests/race/finish_runs.gd -- --out=<file>`."
   e. Section 5 table: row 1 deliverable gains "; repair of KI-032 to KI-034"; in row 4 "read-only debug
      overlay" becomes "debug module with a read-only collision display"; row 8 starts "Latency instrument in
      the tools layer" and gains "; debug read-out of state and frame statistics"; row 9 prerequisites
      `5, 6, 7` become `5, 6, 7, 8`; row 12 deliverable becomes "Gate-ready status document, consolidated
      known issues, `README.md`, `docs/GAME_DESIGN.md`, roadmap state columns (KI-035)". The sentence before
      the table that mentions the hand-off of KI-032 to KI-037 to task 12, if any, is aligned with (a).
   f. Section 6: add under the graph "Task 9 also needs task 8: the tick rate and the hand-over in an exported
      build are settled before the corridor is built." (or draw the edge).
3. Run `tools/dev/import`, then `tools/dev/run_tests` (each as its own call); append both outputs (at least
   the last lines with the exit code and `TESTS_SUMMARY`) to
   `development/autonomy/evidence/PLAN-01/COMMANDS.md` as sections 2 and 3. Run the check script again only
   if `proposed_tasks.json` was changed.
4. Return the structured output: status complete; `proposed_tasks` = the twelve objects of
   `proposed_tasks.json` copied unchanged (fields `id_suffix`, `title`, `description`, `class`, `major`,
   `visual`, `prereqs`, `scope`, `spec_refs`, `acceptance`, `evidence`); changed files = the plan document,
   this handover and the three files of the evidence folder; commit message
   `docs(plan): plan phase 01 runner fundamentals`.

Everything below is the history of sessions 1 and 2 and the reasons behind the task texts.

## Goal

Write `docs/plans/PHASE_01.md` and return `proposed_tasks` (12 tasks, dependency order) that satisfy `GATE-01`.

## State

- **Done:** `docs/plans/PHASE_01.md` is written and complete (11 sections: gate, hand-offs, binding
  conventions, the definitions of clean finish / responsive input / stable view fixed before measuring, the
  12-task table, ordering, evidence per gate criterion, risks, external items, out of scope, effort).
- **Not done:** `development/autonomy/evidence/PLAN-01/proposed_tasks.json`, which the plan document names as
  the place of the exact task fields, **does not exist yet**. No `proposed_tasks` were returned.
- **Not run:** `tools/dev/import`, `tools/dev/run_tests` (session 1 changed no file that either reads).

## Session 2 log (2026-12-23)

- Verified on disk: `docs/plans/PHASE_01.md` complete (276 lines); evidence folder `PLAN-01` empty; `git status`
  shows only the supervisor ledgers, this handover and the plan document as changed.
- Re-read (cheap, needed for self-contained task texts): pack 01, 05, 08, 09, MASTER; ARCH sections 1 to 5;
  `KNOWN_ISSUES.md` rows KI-032 to KI-041; `supervisor.py` `apply_plan` (rules below confirmed; evidence paths
  are repo-relative and checked with `os.path.exists` unless they contain `*`).
- Also read for exact facts: TD-002, TD-004, TD-005, TD-009, TD-010, TD-014, TD-017, TD-019 to TD-021,
  TD-024 to TD-027; `RENDERER_DECISION.md` section 12; `PERFORMANCE_BUDGETS.md` sections 4 to 7;
  `BENCHMARKING.md` sections 2, 7, 12; `ART_ASSET_PLAN.md` sections 1.2 to 1.6, 3, 13; `VISUAL_REFERENCE_MAP.md`
  sections 3.3, 3.4, 4; D-022, D-025, D-027; 03 "Progress and finish"; 04 (race end, 110 s hard limit).
- **Checkpoint (supervisor message):** all twelve task texts are drafted in the session, **nothing of them is on
  disk yet**. No file besides this handover has been written in session 2. Import and tests not run yet.

### Decisions of session 2 that change the session 1 notes (apply them when writing the tasks)

1. **Known issues:** KI-032, KI-033, KI-034 go to task 1 (first Phase 01 task that edits `ARCHITECTURE.md` and
   `TECHNICAL_PLAN.md`, as the entries themselves say); KI-037 to task 10; KI-036 to task 11; KI-035 and the new
   `docs/GAME_DESIGN.md` to task 12. Task 12 (class S) therefore has only `docs/DEVELOPMENT_STATUS.md`,
   `docs/KNOWN_ISSUES.md`, `README.md`, `docs/GAME_DESIGN.md`, `docs/DEVELOPMENT_ROADMAP.md`,
   `docs/TESTING_GUIDE.md` in scope; an error it finds elsewhere becomes a KI entry.
2. **Latency instrument (task 8)** is a tools-layer instrument beside the benchmark harness
   (`scripts/benchmark`, `scenes/benchmark`), registered as a `--run` target, **not** part of the debug module:
   TD-014 loads the debug module only when `OS.is_debug_build()` is true, and L3 is measured on a release build.
   Frame-phase coverage: injection from a thread if an experiment allows it, otherwise a full frame interval is
   added to every sample as a labelled allowance and the verdict uses the larger value.
3. **Debug tools split:** collision display in task 4; state read-out with effective ticks and frame
   statistics in task 8.
4. **Prerequisite added:** task 9 also needs task 8 (tick rate decided, first export and the hand-over in an
   exported build verified before the corridor is built).
5. **`export_presets.cfg` is in the scope of tasks 8 to 11** (an export may rewrite it; a dirty file outside
   the scope is a `scope-violation` failure) with the acceptance point that its diff is empty at the end.
   `builds/**` stays in those scopes (for `builds/.gdignore`).
6. **Task 8 test scope** covers every test area (`tests/data`, `camera`, `racers`, `ui`, `environment`,
   `benchmark`, `boot`, `architecture` as well), because a changed default tick rate can touch any of them;
   it re-runs both ten-finish commands if the default changes.
7. **New criterion V7 (look-ahead, MASTER 6)** for task 5: track surface 10 to 80 m ahead across five lanes
   inside the viewport; every hazard in frame from 27 m to 2 m ahead (1.5 s at 18 m/s). Add it to plan
   section 4.3.
8. **Fixed places:** the script of the race screen lives in `scripts/app` (`scripts/race` is a simulation
   folder); recorded input scripts are data beside the course under `resources/maps/`; the ten-finish command
   is `tools/dev/godot --headless -s res://tests/race/finish_runs.gd -- --out=<jsonl>`.
9. **`spec_refs`** are printed as "Required reading" (`prompts.py`), so each task lists
   `docs/plans/PHASE_01.md` and the pack documents it needs; other documents are named in the description.
10. **Evidence paths:** literal files only where they exist in every outcome (`COMMANDS.md`, logs); index files
    of benchmark folders as `bench*/INDEX.md` (a `*` is not checked for existence).

11. **Scopes widened where a later task must be able to repair what it integrates** (a dirty file outside the
    scope fails the task): task 4 also has `scripts/core`, `movement`, `race`, `camera`, `benchmark` with their
    tests, `scenes/obstacles`, `scenes/track_segments`, `resources/maps`, `tests/hygiene`, `tests/capture`;
    tasks 5 to 7 have `scripts/capture`, `scenes/capture`, `tests/capture`, `tests/architecture`; task 7 has
    `docs/VISUAL_REFERENCE_MAP.md` (the ultrawide note of its section 4.1 only); task 9 has `scripts/racers`,
    `scenes/characters`, `scripts/app`, `scripts/boot`, `scenes/obstacles`, `resources/maps`,
    `resources/obstacles`, `assets/effects`; task 11 has the environment folders so that a regression can be
    fixed. Every F task has the five shared documents.
12. **Rendered ten-finish run (task 4)** lasts about nine minutes at real time (ten races of about 54 s): the
    task text tells the worker to give the command enough time or to run it in the background and never to
    change the time scale.

_Context checkpoint at 65 % (supervisor message, session 2). No more reading is needed._

**State after the checkpoint:** `development/autonomy/evidence/PLAN-01/proposed_tasks.json` **is written** (12
tasks, all fields, with the twelve decisions above applied). **Step 2 below is done.** Still open: steps 3 to 6
(validator script and its run, the plan-document edits, import and tests with `COMMANDS.md`, the structured
output with the twelve objects of that file copied unchanged).

## Next action (exact, for a fresh session)

1. Read `docs/plans/PHASE_01.md` and this handover. Do **not** re-read the pack or the Phase 00 documents in
   full; the facts are in the plan document and in the notes here.
2. Write `development/autonomy/evidence/PLAN-01/proposed_tasks.json`: the 12 tasks with the fields
   `id_suffix`, `title`, `description`, `class`, `major`, `visual`, `prereqs`, `scope`, `spec_refs`,
   `acceptance`, `evidence`, from the table below as changed by the ten decisions above.
3. Write `development/autonomy/evidence/PLAN-01/check_proposed_tasks.gd` (a `SceneTree` script that parses the
   file and applies the rules of `apply_plan`: 1 to 12 tasks, unique ids of at most 40 characters, valid class,
   non-empty scope and acceptance, no scope under `development/autonomy`, `tools/` or a protected glob, F class
   for the Fable scopes of `config.json`, known prereqs, no `10_FUTURE_BACKLOG` reference, evidence under
   `development/autonomy/evidence/01-<suffix>/`) and run it with
   `tools/dev/godot --headless -s res://development/autonomy/evidence/PLAN-01/check_proposed_tasks.gd`.
4. Edit `docs/plans/PHASE_01.md` to match: hand-off row of KI-032 to KI-037 (section 2), V7 (section 4.3 and the
   G3 row of section 7), the place of the latency instrument (section 4.4), rows 1, 4, 8, 9 and 12 of the table
   in section 5, the edge 8 to 9 in the graph of section 6.
5. Run `tools/dev/import`, then `tools/dev/run_tests`; write both outputs to
   `development/autonomy/evidence/PLAN-01/COMMANDS.md`.
6. Return status complete with the same 12 tasks as `proposed_tasks`.

## Notes for the task definitions (decided in session 1, not all in the plan document)

**Supervisor rules** (`supervisor.py` `apply_plan`): id = `01-<id_suffix>` (lower case, `[a-z0-9-]`, at most 40
characters); scope non-empty, never under `development/autonomy` or `tools/`; a scope matching `project.godot`,
`**/core/**`, `**/sim/**`, `**/net/**`, `**/netcode/**`, `**/*.gdshader`, `**/shaders/**` needs an F class;
each literal evidence path must exist at task end (use `*` for sets); prereqs are id_suffixes; `spec_refs`
never name `10_FUTURE_BACKLOG`. Descriptions must be self-contained: name the files to read
(`docs/plans/PHASE_01.md` sections 3 and 4, `docs/ARCHITECTURE.md`, `docs/TECHNICAL_PLAN.md`) and restate the
pack values the task needs.

**Docs in every F scope:** `docs/ARCHITECTURE.md`, `docs/TECHNICAL_PLAN.md`, `docs/DEVELOPMENT_STATUS.md`,
`docs/KNOWN_ISSUES.md`, `docs/TESTING_GUIDE.md`. **Evidence of every task:**
`development/autonomy/evidence/01-<suffix>/COMMANDS.md`.

| id_suffix (class, prereqs) | Scope beside the docs | Extra evidence; acceptance points not spelled out in the plan |
|---|---|---|
| `sim-core-movement` (F0; none) | `scripts/core/**`, `scripts/movement/**`, `resources/movement/**`, `tests/core/**`, `tests/movement/**`, `tests/architecture/**`, `tests/data/**` | Pack values of 01 as data defaults: 12 m/s base, 18 m/s cap, lane 2.2 m, lane change 0.16 s, jump apex 1.5 m, slide 0.7 s, buffer 0.10 s, coyote 0.08 s. Closed-form checks at 60 and 120 ticks per second. Press edges kept until used; one queued adjacent shift; airborne change. Architecture suite scans R1, R2, R5. Golden generator values (A-021). The motion state type lives in `scripts/movement` (R12); record it in ARCH section 4. Standings and options keys never enter `InputFrame` |
| `collision-recovery` (F0; 1) | `scripts/movement/**`, `scripts/core/**`, `resources/movement/**`, `resources/obstacles/**`, `tests/movement/**`, `tests/core/**`, `tests/data/**`, `tests/architecture/**` | Recovery values of 01: minor 0.35 s, major 1.2 s, fall 1.5 s, protection 0.75 s (until safe if needed). Tags: blocks, low, overhead, gap, major. Sweep covers the whole tick including a lane change in progress and a proxy moving on a linear tick schedule. Safe actions (jump over low, slide under overhead, switch) never hit; too-late actions hit. No second hit at the recovery place |
| `race-simulation` (F0; 2) | `scripts/race/**`, `scripts/core/**`, `scripts/movement/**`, `resources/maps/**`, `resources/movement/**`, `resources/obstacles/**`, `tests/race/**`, `tests/core/**`, `tests/movement/**`, `tests/data/**`, `tests/architecture/**` | Evidence `finish_runs.jsonl`. One command writes the run log (a `-s` script under `tests/race/`). Hard tick limit so a race always ends. Snapshot, restore and replay of 30 ticks give the same hash. Events: race started, checkpoint passed, hit, fell, recovered, finished, race ended; a repeated id is dropped by the bus. Step cost for 4 racers and replay cost, headless, labelled |
| `playable-race-loop` (F0; 3) | `project.godot`, `scripts/boot/**`, `scenes/boot/**`, `scripts/app/**`, `scenes/app/**`, `scripts/input/**`, `scripts/racers/**`, `scripts/environment/**`, `scripts/capture/**`, `scenes/capture/**`, `scripts/debug/**`, `scenes/debug/**`, `scenes/race/**`, `scripts/benchmark/**`, `tests/run_all.gd`, `tests/harness/**`, `tests/boot/**`, `tests/app/**`, `tests/input/**`, `tests/racers/**`, `tests/environment/**`, `tests/debug/**`, `tests/project/**`, `tests/architecture/**`, `docs/BENCHMARKING.md` | Evidence `rendered_finish_runs.jsonl`, `captures/*`. All ten actions of 01 as `input/<action>` keys written by the engine's own writer and named in one `TD` entry; `git diff` shows additions only; KI-038 test tightened. L1 and L2 of plan section 4.2 as tests with injected events. Driver: accumulator, at most 4 ticks per frame, two states, fraction. Proxy-against-mesh test. `--run=benchmark` verified; `--smoke-frames` still prints `BOOT_OK`. `UserArgs` moved to `scripts/app` |
| `follow-camera` (F0; 4) | `scripts/camera/**`, `resources/camera/**`, `scripts/app/**`, `scenes/app/**`, `scenes/race/**`, `scripts/capture/**`, `scenes/capture/**`, `tests/camera/**`, `tests/app/**` | Evidence `CAPTURES.md`, `captures/*`. V1 to V6 of plan section 4.3 as tests. Captures at 1920x1080 and 1280x720 at fixed ticks (run, jump apex, slide, lane change, each recovery) and one labelled framing comparison with `17_live_race.png` |
| `placeholder-racer-rig` (F2; 4) | `asset_sources/**`, `assets/characters/**`, `assets/animations/**`, `scenes/characters/**`, `scripts/racers/**`, `scripts/app/**`, `scenes/app/**`, `scenes/race/**`, `tests/racers/**`, `docs/ASSET_LICENSES.md`, `docs/ART_ASSET_PLAN.md` | Evidence `CAPTURES.md`, `captures/*`. Generator script is the source, no `.blend` committed, `.glb` under 25 MB, budget class of `docs/ART_ASSET_PLAN.md` sections 1.5 and 3. Test loads the import and checks skeleton and named animations. Animation follows `RacerState`, never the reverse. Licence row before first use. Labelled temporary |
| `hud-shell` (F2, visual; 5, 6) | `scripts/ui/**`, `scenes/ui/**`, `resources/ui/**`, `assets/ui/**`, `scripts/app/**`, `scenes/app/**`, `scenes/race/**`, `scripts/capture/**`, `scenes/capture/**`, `project.godot`, `tests/ui/**`, `tests/project/**`, `tests/app/**`, `docs/ASSET_LICENSES.md` | Evidence `CAPTURES.md`, `captures/*`, `comparisons/*`. Palette of 08 section 3; rank "3RD / 4" form with ordered rows and local highlight; RACE label (never LAP), time from ticks, slim progress from stage progress; speed = m/s × 3.6; module slot hidden; countdown centred before GO only; nodes updated on change, not rebuilt per frame; view-model tests headless; captures with 1, 2 and 4 racers, a rank swap, a long name; ultrawide records the size reached; `CAPTURES.md` lists every difference from the reference with its owning phase |
| `input-latency-tick-rate` (F0; 4) | `scripts/debug/**`, `scenes/debug/**`, `scripts/app/**`, `scripts/input/**`, `scripts/racers/**`, `scripts/boot/**`, `scripts/core/**`, `resources/movement/**`, `tests/core/**`, `tests/movement/**`, `tests/race/**`, `tests/app/**`, `tests/input/**`, `tests/debug/**`, `builds/**`, `docs/BENCHMARKING.md` | Evidence `latency/INDEX.md`, `latency/*`. The probe sets its own frame cap by argument. Conditions: 60 and 120 ticks per second × cap 120, cap 60, uncapped × editor binary and exported release build. `tools/dev/export release "Windows Desktop" <name>` tried once (KI-030); if denied, the engine command of A-042. New `TD` entry on the rate; A-024 and A-025 superseded with evidence |
| `stress-corridor` (F2; 5, 6, 7) | `scripts/environment/**`, `resources/environment/**`, `scenes/track_segments/**`, `scenes/maps/**`, `scripts/benchmark/**`, `scenes/benchmark/**`, `resources/benchmark/**`, `assets/environments/**`, `asset_sources/**`, `tests/benchmark/**`, `tests/environment/**`, `tests/architecture/**`, `builds/**`, `docs/BENCHMARKING.md`, `docs/ASSET_LICENSES.md` | Evidence `bench/INDEX.md`, `CAPTURES.md`, `captures/*`. Metric definitions and the result schema unchanged (TD-014 item 4, TD-025). Counts from `docs/ART_ASSET_PLAN.md` section 13.4; `heavy` is twice the scenery. Racers at 18 m/s through a benchmark tunables resource. Layers extended so simulation, racers and HUD can be switched off one by one. MultiMesh chunked per segment; near and far crowd tiers; tier B and C carry no collider or script (test, R11). Same seed gives the same composition hash. The Phase 00 corridor keeps working |
| `renderer-repeat` (F2; 9) | `docs/RENDERER_DECISION.md`, `docs/TECHNICAL_PLAN.md`, `docs/DEVELOPMENT_STATUS.md`, `docs/KNOWN_ISSUES.md`, `docs/BENCHMARKING.md`, `project.godot`, `tests/project/**`, `scripts/benchmark/**`, `tests/benchmark/**`, `builds/**` | Evidence `bench/INDEX.md`. At least 48 valid runs; every run file kept; the capability conditions of section 12 answered one by one; `project.godot` changes only if TD-017 item 6 selects a candidate |
| `performance-baseline` (F2; 8, 10) | `docs/PERFORMANCE_REPORT.md`, `docs/PERFORMANCE_BUDGETS.md`, `resources/benchmark/**`, `scripts/benchmark/**`, `tests/benchmark/**`, `docs/TECHNICAL_PLAN.md`, `docs/BENCHMARKING.md`, `docs/DEVELOPMENT_STATUS.md`, `docs/KNOWN_ISSUES.md`, `builds/**` | Evidence `bench_exported/INDEX.md`. All 09 statistics; cold apart from warm; layer by layer; quality profiles; density sweep at render scale 1.0 and 2.0 on the exported build; full race and at least five consecutive races for hitches, stalls and memory growth; new budget file with a test; comparison tool against entry 1; new `A` entry on the reserved share; no statement that the game meets a target; KI-036 repaired |
| `status-docs` (S, not major; 11) | `docs/DEVELOPMENT_STATUS.md`, `docs/KNOWN_ISSUES.md`, `README.md`, `docs/GAME_DESIGN.md`, `docs/ARCHITECTURE.md`, `docs/DEVELOPMENT_ROADMAP.md`, `docs/TESTING_GUIDE.md`, `docs/ART_ASSET_PLAN.md`, `docs/ASSET_LICENSES.md` (adjust after the KI-032 to KI-037 look-up) | Evidence `consistency_check.md`. Re-runs import, tests, the boot smoke run and the ten-finish command on the final tree; gate-readiness matrix with one row per G1 to G8 and EXT1; every statement names a command or an evidence path; no decision, budget or measured value edited (`git diff` shown) |

Classes follow 11 section C: F0 core runner, movement and timing; F2 rendering, performance, asset and UI
integration; S documentation with review (D-027).
