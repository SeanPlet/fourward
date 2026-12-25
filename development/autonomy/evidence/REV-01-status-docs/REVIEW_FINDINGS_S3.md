# REV-01-status-docs — session 3 findings (re-review after fix1-1, fix1-2, fix2-1)

**Review identity:**
- Reviewed task: `01-status-docs`
- Snapshot: `b7aff17dfcf53a92b4c9e723a8976f08b8d907a9`
- HEAD: `71e8c7abd177`, uncommitted tree
- Reviewer: claude-opus-5-5, effort max

**Verdict: NEEDS_FIX** (six minor issues).

## Commands run by the reviewer (repository root, one command per call)

| Command | Outcome |
|---|---|
| `git rev-parse HEAD` | `71e8c7abd1774bf6cae173e49b3e67bd7e92c057` |
| `git status --short`, `--untracked-files=all` | The four scope documents and the four supervisor ledgers are modified. The evidence, handovers, review records and `docs/GAME_DESIGN.md` are untracked |
| `git diff --stat HEAD` | 8 files: README, ROADMAP, STATUS, KNOWN_ISSUES, HANDOVER, QUALITY_ISSUES, RUN_LOG, tasks. Nothing under scripts/, scenes/, resources/, tests/ or assets/. TECHNICAL_PLAN, PERFORMANCE_REPORT and PERFORMANCE_BUDGETS are unchanged |
| `git diff HEAD --output=…/s3_roadmap_diff.txt -- docs/DEVELOPMENT_ROADMAP.md` | Only state columns, the section 2 intro and the paragraph after section 3 changed. Deliverable, gate and owning-phase cells are unchanged |
| `tools/dev/import` | Exit 0. Progress lines only: no ERROR, Parse Error or SCRIPT ERROR line |
| `tools/dev/run_tests` | Exit 0. `TESTS_SUMMARY suites=86 tests=703 failed=0`, `run_msec=57603`, `engine_warnings=0`. Only the three deliberate probe ERROR blocks |
| `tools/dev/godot --headless -s res://tests/race/finish_runs.gd -- --out=res://development/autonomy/evidence/REV-01-status-docs/finish_runs_reviewer_s3.jsonl` | Exit 0. `FINISH_RUNS_SUMMARY races=10 clean=10 not_clean=0 tick_rate=60`. All ten `final_hash`/`samples_hash` pairs equal the builder's COMMANDS.md section 5 and its `rendered_finish_runs.jsonl` |
| `git ls-files development/autonomy/handovers/01-placeholder-racer-rig.md`; `git log --oneline -1 -- …` | Tracked; last commit `f140348` |

**Grep and Glob checks:**
- **KNOWN_ISSUES sections:** A 6, B 9, C 29 + D 3 = 32 OPEN, E 16. That is 63 entries; section G lists 22.
- **Rendered log:** every line has `finish_tick` 3794, `dropped_ticks` 0 and nodes 190/190. `max_ticks_in_frame` is 3 in race 1 only.
- **Matrix evidence paths of G1 to G5:** each one sampled exists.
- **User-profile path search** (handovers, docs/, README): the only hit is `01-placeholder-racer-rig.md:280`.

**Image opened:** `evidence/01-status-docs/captures/g01_greybox-race_countdown_1920x1080.png`.
- Countdown "2" at tick 90.
- The corner HUD shell: 1ST / 1, BLAZE, RACE 1, 00:00.000, a progress bar with checkpoint ticks, an empty FLOW panel, 000 KM/H.
- The label "TEMPORARY ASSET … not production art".

## Repairs of session 2, checked on disk
- **S2-I1 fixed:** the fix1-2 handover line 10 holds no path.
- **S2-I2 fixed:** STATUS line 51 cites the README section "Documents", which exists at README line 68.
- **S2-I3 fixed:** STATUS line 128 points to the note of 2026-12-25 (KNOWN_ISSUES lines 102 to 109). Lines 126 to 129 are marked as history.
- **S2-I4 fixed:** STATUS "Where to look" lines 332 to 338.
- **S2-I5 fixed for the listed statements:** consistency_check rows 51 to 54, 69 to 71 and 112. Each source was spot-checked.

## Issues (all minor)

### 1. `status-g5-says-no-review-for-this-task`
**Wrong text:**
- STATUS line 119 (G5): "the ledger holds no review task for it" and "`PLAN-01` and this task have none, so the gate reviewer examines … directly".
- STATUS line 318 (the row of this task): "no separate review is scheduled for it".

**Evidence:**
- The ledger holds `REV-01-status-docs` (tasks.json line 10578, `created_by` supervisor:01-status-docs).
- The records `REV-01-status-docs-1.json` and `-2.json` exist.
- PHASE_01 section 5 says this task "is reviewed like every S build" (D-008).

**Consequence:** the head will be wrong at the gate snapshot.

### 2. `known-issues-missing-committed-user-profile-path`
**Problem:** the committed `handovers/01-placeholder-racer-rig.md` line 280 (commit `f140348`) holds a user-profile temp path with the owner's first name. The remote is public (D-003).

**How the task handled it:** the repairs fix1-2 and fix2-1 found it and put it only in their handovers.

**Why that is not enough:**
- STATUS calls KNOWN_ISSUES "the complete list".
- The task rule says a defect found in another file is not edited but recorded as a known issue.
- KI-039 is the precedent for this class of issue.

### 3. `game-design-debug-tools-no-pack-clause`
**Problem:** GAME_DESIGN section 9 cites no pack clause. MASTER section 15, line 178, has the clause: "Developer-only debug UI: … frame/network stats, route/obstacle collision display … Disable in normal production clients".

**Why it matters:**
- AC6 requires the pack clause of each system.
- The STATUS row claims "each with its pack clause".

### 4. `status-g5-consistency-check-section-reference-wrong`
**Problem:** the evidence column of STATUS G5 cites `SD/consistency_check.md` section 3, but the ledger and review facts are in its section 2. Section 3 holds earlier measurements.

COMMANDS.md line 389 has the same wrong pointer.

### 5. `known-issues-phase00-items-paragraph-stale`
**Problem:** KNOWN_ISSUES lines 134 to 136 list "exported builds KI-026, KI-027, KI-030, KI-031 (and resolved KI-001, KI-002)". KI-026 has been resolved since 2026-12-24 (section E, line 233).

### 6. `consistency-check-incomplete-and-indirect` (residual, third occurrence)
**Problem:** these statements have no row in the check:
- README "5 s warm-up and 20 s measured" (`bench/stress_status_smoke.json` lines 9 to 10)
- GAME_DESIGN "finish grace of 12 s" (04 line 11)
- GAME_DESIGN "start speed 10 m/s, gravity 33.3 m/s^2" (arithmetic from 1.5 m and 0.6 s)
- STATUS "Blender 5.3.0 and ffmpeg 9.0" (00-status-docs COMMANDS.md lines 678 to 686)
- STATUS presets `representative`, `heavy`, `stress_representative`, `stress_heavy` (`resources/benchmark/preset_*.tres`)
- STATUS "project.godot has no renderer change"
- STATUS mission expiry 2027-01-03 23:59 SAST (D-014)

**What is fine:** the reviewer checked each statement against its source and found all of them correct. The defect is the listing only.

**Suggested fix:** a systematic pass over every number of the text this task wrote, not a patch of the listed rows.

## Verified as correct (no issue)

| Criterion | Result |
|---|---|
| AC1 | COMMANDS.md sections 1 to 5 and 12 hold the required outputs |
| AC5 | README commands are recorded in COMMANDS section 6, and desktop commands are marked |
| AC7 | Scope is clean |
| AC8 | No overclaim: performance and finality statements are negations; captures are labelled |
| AC9 | Import and tests pass on the current tree (reviewer run) |

Matrix rows G1 to G8 and EXT1 are present, and their sampled paths exist.

No code, test, decision, budget or measured value needs to change.
