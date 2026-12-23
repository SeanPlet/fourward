# Handover: PLAN-01 (Plan phase 01: Runner fundamentals)

_Session 1 ended on 2026-12-23 at the supervisor's 78 % context message with status **partial**.
Repository HEAD `a731e76` on `dev/fourward-autonomy`._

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
- In progress: writing `development/autonomy/evidence/PLAN-01/proposed_tasks.json` (steps 3 to 5 below).

## Next action (exact, for a fresh session)

1. Read `docs/plans/PHASE_01.md` (sections 3, 4 and 5 are the source) and this handover. Do **not** re-read the
   pack or the Phase 00 documents in full; the plan document already holds the decisions.
2. One look-up: `docs/KNOWN_ISSUES.md` rows KI-032 to KI-037, to name the documents task 12 must repair
   (KI-036 is in `docs/PERFORMANCE_REPORT.md` and goes to task 11, which edits that file anyway).
3. Write `development/autonomy/evidence/PLAN-01/proposed_tasks.json`: the 12 tasks with the fields
   `id_suffix`, `title`, `description`, `class`, `major`, `visual`, `prereqs`, `scope`, `spec_refs`,
   `acceptance`, `evidence`, from the notes below.
4. Run `tools/dev/import`, then `tools/dev/run_tests`; write both outputs to
   `development/autonomy/evidence/PLAN-01/COMMANDS.md`.
5. Return status complete with the same 12 tasks as `proposed_tasks`.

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
