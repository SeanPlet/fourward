# Handover: 00-technical-plan-fix1-1 (repair of review findings, cycle 1)

## Goal
Fix ISS-1 (`arch-module-phase-tables-disagree`, `docs/ARCHITECTURE.md`) and ISS-2
(`plan-phase09-evidence-includes-c19`, `docs/TECHNICAL_PLAN.md` section 3) of review `REV-00-technical-plan`.
Change nothing else. Then re-run the builder's `interface_probe.gd` and `api_names_probe.gd`, update the builder's
`COMMANDS.md` and `api_names_probe_output.txt`, add a row to the Phase 00 task log of
`docs/DEVELOPMENT_STATUS.md`, and keep own evidence in `development/autonomy/evidence/00-technical-plan-fix1-1/`.

## State at the end of session 1 (2026-12-22, HEAD f5c0906): PARTIAL, stopped at the supervisor's request (76 % context)
The repair is designed completely and applied in part. **No probe, import or test has been run after the edits.**
Session 1 log: `development/autonomy/evidence/00-technical-plan-fix1-1/COMMANDS.md`.

### Done (4 edits, all neutral in backticked tokens)
- `docs/TECHNICAL_PLAN.md` section 3, evidence cells only (ISS-2, complete): row 09 now begins "Captures C01 to
  C18 with state variants, and the sampled sequences V01 and V02; ..."; row 10 now begins "Capture C19 (tutorial
  with a contextual prompt); full test and capture regression; ...".
- `docs/ARCHITECTURE.md` section 1.3: the row of `scenes/obstacles`, `scenes/pickups` is split into two rows
  (obstacles 01; pickups 04); the "First phase" cell of the `assets/...` row now reads "01 for the characters
  folder (the temporary rig of TD-019); each other folder in the phase that makes its first file".

### Still to do in `docs/ARCHITECTURE.md` (ISS-1). Exact texts; apply one Edit at a time
A. Section 1.3, row `tests/<area>`: last cell `01` becomes
   `Each folder with the first suite of its area: 01 for the first code folders`.
   (Reason for A and for the `assets/...` cell: the same pattern as the flagged pickups row, one number for
   several folders, while section 5 starts FLOW, audio and others later than 01.)
B. Section 2.2 intro, replace the two lines after the heading by:
   `Every row is **not implemented**. "Phase" repeats section 5, which decides the phases: it lists the phases in`
   `which the system is built or grows. A row that names two systems with different phases gives each its own list.`
C. Section 2.2, last cells: PlayerController / MovementComponent `01` becomes
   `PlayerController: 01, 10; MovementComponent: 01, 03`; Momentum / FlowComponent `01, 02` becomes
   `Momentum: 01; FlowComponent: 02`. No other 2.2 cell changes.
D. Section 2.3: the line "Every row is **not implemented**." becomes
   `Every row is **not implemented**. "Phase" repeats section 5, as in section 2.2.`; last cells: Camera
   `01, 03, 09`; Interface `01, 02, 05, 06, 09, 10`; Debug tools `01 onward`; Capture fixtures `01 onward`;
   Benchmark harness `00, then every phase`.
E. Section 5 intro: keep the existing paragraph and add after it:
   `**This table decides the phases.** Sections 2.2 and 2.3 repeat them, and a phase is changed here first. "Systems"`
   `names the rows of sections 2.2 and 2.3 that a module covers. Where they do not all have the phases of the module,`
   `brackets give each of them its own list; without brackets each of them has the phases of the module. The first`
   `phase of a folder in sections 1.2 and 1.3 is the phase in which this table first builds what the folder holds.`
F. Section 5 table: new second column `Systems (sections 2.2 and 2.3)` (six columns in header and separator).
   Value per row, in table order: Test harness: `Test harness`; Boot scene: `Boot`; Benchmark harness:
   `Benchmark harness`; Core types: `Core types`; Movement and collision: `MovementComponent, Momentum`; Race:
   `RaceManager, RaceProgressTracker, RaceEventBus`; Input: `PlayerController`; Application shell and driver:
   `GameManager, SceneTransitionManager, SettingsManager, Simulation driver`; Racer visual: `Racer visual`;
   Camera: `Camera`; Interface: `Interface`; Environment: `Environment`; Debug tools: `Debug tools`; Capture
   fixtures: `Capture fixtures`; FLOW and skills: `FlowComponent, SkillActionValidator`; Audio: `AudioManager`;
   Track generation: `TrackGenerator / Registry`; AI: `AIController`; Networking and session:
   `SessionManager, NetworkManager, SteamService, LobbyManager`; Match: `MatchManager`; Upgrades:
   `AbilityController, UpgradeManager / ModifierSystem / OfferGenerator`; Broadcast and commentary:
   `BroadcastDirector, CommentaryScheduler`; Steam adapter: `–`.
   Rows whose phase cell and text change (all other rows keep both cells word for word):
   - Movement and collision: `01, 03 (MovementComponent: 01, 03; Momentum: 01)`; text `01: MovementComponent:
     lanes, jump, slide, buffers, swept collision, the three recoveries; Momentum: speed. 03: MovementComponent:
     rails, transfers, route connectors`.
   - Race: `01, 03, 04, 05 (RaceManager: 01, 04, 05; RaceProgressTracker: 01, 03, 04; RaceEventBus: 01, 05)`;
     text: keep the 01 entry; `03: RaceProgressTracker: branches and checkpoints across them. 04: RaceManager and
     RaceProgressTracker: manifest-driven hazards, pickups, recovery rules. 05: RaceManager: start on a shared
     future tick, finish grace and hard limit; RaceEventBus: events received from the host`.
   - Application shell and driver: `01, 05, 09, 10 (GameManager: 01, 05, 09; SceneTransitionManager: 01, 09;
     SettingsManager: 09, 10; Simulation driver: 01)`; text `01: GameManager and SceneTransitionManager: shell
     that starts a race; simulation driver. 05: GameManager: host, join and leave flows. 09: GameManager,
     SceneTransitionManager and SettingsManager: the whole journey of MASTER 4. 10: SettingsManager: saved
     settings`.
   - Interface: `01, 02, 05, 06, 09, 10`; insert after the 02 entry `05: first working menu, lobby and results
     screens on the skeleton.` (backed by `docs/ART_ASSET_PLAN.md` section 12, row 05).
   - FLOW and skills: `02, 03 (FlowComponent: 02; SkillActionValidator: 02, 03)`; text `02: FlowComponent: FLOW,
     combo, boost, Overdrive; SkillActionValidator: Powerstep, perfect dodge and slide, one trick and landing.
     03: SkillActionValidator: grind, transfers, slipstream, route transitions`.
   - Networking and session: `05, 07, 09 (SessionManager: 05; NetworkManager: 05; SteamService: 05, boundary
     only; LobbyManager: 05, 07, 09)`; keep the 05 entry and add `07: LobbyManager: AI fill and AI difficulty.
     09: LobbyManager: the host settings of the lobby screen`.
- Deliberately unchanged: Environment stays `01, 08` in sections 2.3 and 5 (its greybox work of phases 03 and 04
  is in the art plan and is not gate-proven work of that module). Sections 1.1, 1.2, 1.4, 3, 4 and 6, the 2.2
  cells not named above and `docs/DEVELOPMENT_ROADMAP.md` are untouched.

### Constraints (do not re-derive)
- `api_checks.md` and `interface_probe_generated.txt` are outside the write scope. `api_checks.md` says "840
  tokens", so every edit must be neutral in backticked tokens: after the edits the names probe must print
  `backticked_tokens=840` and the counts 15 / 14 / 0 / 33 / 3 / 42 / 79. Keep every existing backticked token of
  the section 5 rows; write the system names without backticks; add no engine name.
- No `gdscript` block may change: `interface_probe_generated.txt` must keep blob id
  `6b0ff696df023b65aafc05d726a67acd890b5bed` after `interface_probe.gd` rewrites it.
- The reviewed snapshot is commit `dfe532c5b060f8a87076c2a1fd2662dc429c42d9`. Exact diff of a file against it,
  also for untracked files: `git diff dfe532c5b060f8a87076c2a1fd2662dc429c42d9:docs/ARCHITECTURE.md docs/ARCHITECTURE.md`
  (blob against file). `git diff <commit> -- <path>` is useless here: it shows untracked files as deleted.
- Never copy the owner column of `ls -l` or the `Usage:` line of `--help` into evidence.

## Exact next action
1. Apply A to F above to `docs/ARCHITECTURE.md` (file reads needed: only lines 88 to 190 and 622 to 660).
2. Write `development/autonomy/evidence/00-technical-plan-fix1-1/phase_tables_probe.gd` (typed GDScript,
   `extends SceneTree`, reads only `res://docs/ARCHITECTURE.md`): for every row of sections 2.2 and 2.3 find the
   one row of section 5 whose "Systems" cell names it (the two-part rows of 2.2 by each part), take the bracket
   list of that system or else the module list, and compare the two-digit phase numbers (and the words "onward"
   and "every phase") with the cell of 2.2 or 2.3; check that the module list is the union of its systems; print
   one line per system and `PHASE_TABLES_PROBE_OK` or a failure with exit code 1. Run it with
   `tools/dev/godot --headless -s res://development/autonomy/evidence/00-technical-plan-fix1-1/phase_tables_probe.gd`.
3. Run the builder's `interface_probe.gd` and `api_names_probe.gd` (expect `BLOCKS found=12`,
   `INTERFACE_PROBE_OK`, `backticked_tokens=840`, `API_NAMES_PROBE_OK missing_members=0 setting_like_unknown=0`).
4. Run the blob-against-file diffs of the three documents (the roadmap must print nothing), `tools/dev/import`,
   `tools/dev/run_tests`, `git status --short`.
5. Update the builder's `COMMANDS.md` (intro lines, section 8 with the new runs, a new section 12 for this
   repair), add the row of this task to the Phase 00 task log of `docs/DEVELOPMENT_STATUS.md` (and its "Last
   updated" line), extend `COMMANDS.md` of this task's evidence folder, update this handover and return the
   structured output with status complete.

## Open problems
- None. Observation for the re-review, not changed: `docs/TECHNICAL_PLAN.md` section 4 starts the script-hygiene
  suite in Phase 00, while section 1.3 lists `hygiene` among the `tests/<area>` folders; step A words that cell
  so that it no longer gives one number for all of them.
