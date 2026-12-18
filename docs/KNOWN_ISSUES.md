# Known issues

_Created by task `00-repo-audit` on 2026-12-18 at repository HEAD `324716b`. It lists what was known at audit
time: external items, blocked items, unverified facts and open items. No game code exists yet, so there are no
gameplay bugs to list._

Sources: `docs/REPOSITORY_AUDIT.md` (owner recommendations **O-n**, risks **A-n**), `docs/ASSET_LICENSES.md`,
`docs/plans/PHASE_00.md` section 9, the external criteria in `development/autonomy/tasks.json`, and the evidence in
`development/autonomy/evidence/00-repo-audit/` (`COMMANDS.md`, `engine_audit.json`).

## Status values

| Status | Meaning |
|---|---|
| BLOCKED | Cannot be done or verified inside the mission. It needs the owner, other hardware, other people, or something a worker may not obtain |
| UNVERIFIED | A fact that was reported or assumed and has not been checked. Nothing is built on it as if it were known |
| OPEN | Known, and a named later task or an owner decision resolves it |

Rules for later tasks: keep the ids; add new rows at the end of a section; change a status only with evidence, and
name the evidence in the row. An item is never removed because it is inconvenient. A BLOCKED or UNVERIFIED item is
never reported as done.

## A. External and blocked items

| ID | Item | Impact | Status | What unblocks it | Owning phase |
|---|---|---|---|---|---|
| KI-001 | Export templates | Reported not installed by the setup session, not re-verified; the real export command is run by task `00-performance-baseline`. Without templates no build can be exported: no exported-build benchmark (09, gate process step 1) and no packaged build (Phase 10 gate) | UNVERIFIED | The owner installs the Godot 4.8 stable export templates (`PREFLIGHT.md` step 4; it is a download, so a worker cannot do it, O-4). The export attempt of `00-performance-baseline` then records the fact with its log | Phase 00 (task `00-performance-baseline`); every performance gate; Phase 10 |
| KI-002 | Running an exported build | Workers may run only the `tools/dev/*` wrappers, and each wrapper starts the pinned editor binary. Even with templates, a worker cannot start an exported program. Performance is therefore measured on the editor binary's runtime, and "playable packaged local build runs" (gate 10) cannot be evidenced by a worker | BLOCKED | An owner-approved wrapper that starts an exported build (O-5; a change to `tools/dev` needs the owner to re-arm), or the owner runs the build after returning | Phase 00 (performance baseline); every performance gate; Phase 10 |
| KI-003 | Lower-spec hardware | The 60 FPS lower-spec target of 09 cannot be measured: the reference PC is the only machine. It is an external criterion of gates 00, 01, 08 and 10 in the task ledger | BLOCKED | A lower-spec machine and a person who runs the documented benchmark on it | Gates 00, 01, 08 and 10 |
| KI-004 | Agreement of a representative midrange PC | 09 asks to agree a representative midrange PC and a lower-spec target with the owner. The owner is away, so nothing is agreed. The only machine has an RTX 3080 Ti, far above midrange: results on it are reference-PC results, and the 120 FPS target cannot be claimed for a representative PC | BLOCKED | The owner names the representative PC and the lower-spec target (O-10). Until then task `00-technical-plan` records the choice of reference hardware and its limits as an assumption | Phase 00 (technical plan, budgets); every performance gate |
| KI-005 | Steam binding and real Steam tests | The engine has no Steam binding and the repository has none (`engine_audit.json` [`steam`], `binding_present` false); none can be downloaded. The Steam adapter, the friends and invite lobby and any Steam verification cannot be built or tested against a real interface. Local play over ENet is not affected. The slice can at most be called local-playtest-ready, not Steam-verified (`MASTER_PROMPT.md` section 16) | BLOCKED | The owner supplies a Steam binding that matches the pinned engine, and the accounts and build needed for real tests (O-8) | Phase 05 (external criterion of gate 05); Phase 10 (Steam status stated accurately) |
| KI-006 | Platform profilers | 09 asks for the Godot profiler and platform GPU and CPU tools where available. The editor's profiler is interactive, and a worker can start nothing but the wrappers. Whether any platform profiler is installed is unknown. What remains: instrumentation by script and the engine's `--gpu-profile` console output | BLOCKED | Profiling sessions run by the owner, or an owner-approved wrapper for a profiler | Phase 00 (task `00-benchmark-harness` documents the profiling setup); every performance gate |
| KI-007 | Human playtests | 06 schedules playtests with beginners, experienced players and groups of friends. Nobody is available during the mission. A review cannot certify fun, feel or perceived responsiveness, and no physical controller can be operated. It is an external criterion of gate 10 | BLOCKED | The owner organises playtests after returning. Automated runs and injected input cover what can be measured | Phase 10 (external criterion); 06 schedules playtests from the first greybox race (Phase 01) onward |
| KI-008 | Licensed fonts, music and voices | Workers cannot download, buy or record anything, and live external voice generation is excluded (`MASTER_PROMPT.md` section 1A). Third-party fonts and music and every voice recording (commentary, character reactions) can therefore not enter the project. Original work made with the installed tools stays possible; captions and the missing-audio fallback stay required | BLOCKED | The owner supplies licensed or recorded assets together with their licence. Each phase plan decides what is authored instead | Phase 09 (broadcast presentation, commentary); Phase 10 (audio, music) |

## B. Unverified facts

| ID | Item | Impact | Status | What unblocks it | Owning phase |
|---|---|---|---|---|---|
| KI-009 | Origin and licence terms of the reference images | The 24 reference images and the pitch PDF are published in the public repository. `REFERENCES.md` calls them generated concepts; the tool and its terms are not documented. They never ship in the game | UNVERIFIED | The owner documents the origin and the terms (O-12), or makes the repository private (O-9) | Owner; Phase 10 (asset attribution) |
| KI-010 | Engine update mode | The engine is installed through a store client whose automatic update was on at kickoff (decision D-013). Whether the owner changed it (`PREFLIGHT.md` step 3) is unknown. A changed engine version blocks the mission before the next launch | UNVERIFIED | The owner sets the client to update only when the engine is launched (O-6). The supervisor checks the version before each launch | Whole mission |
| KI-011 | Tool versions and remote facts inherited from Phase 00-A | Git 2.49, Git LFS, Python 3.11, Claude Code 2.1.352, the remote address and its visibility, the push configuration and the content of the `pre-push` hook were recorded by the setup session. A worker cannot run `git remote`, `git config`, `git branch` or those version commands. The impact is low: the supervisor uses these tools, the game does not | UNVERIFIED | The supervisor or the owner re-runs the commands. Until then documents say "inherited from Phase 00-A, not re-verified" | Phase 00 (task `00-status-docs` keeps the label) |
| KI-012 | Local networking is proven by class presence only | `ENetMultiplayerPeer`, `SceneMultiplayer`, `MultiplayerSpawner` and `MultiplayerSynchronizer` exist, but no socket was opened and no connection was made | UNVERIFIED | The first loopback connection test | Phase 05 |
| KI-013 | Jolt determinism and single precision | Jolt is the active 3D physics engine and the build is single-precision. Whether physics results repeat across runs and machines is unknown; nothing has been simulated. The tick-based design cannot assume deterministic physics | UNVERIFIED | A decision in task `00-technical-plan`; determinism tests from Phase 01 | Phase 00 (technical plan); Phase 01 |
| KI-014 | Asset pipeline not exercised | Nothing has been exported from Blender and imported into the project, so that path is unproven (the engine has glTF and FBX import modules). The `opengl3_angle` driver was not started either | UNVERIFIED | The first authored asset. The driver matters only if the Compatibility renderer were selected | Phase 07 (first models); Phase 00 (task `00-renderer-selection`) for the driver |

## C. Open items

| ID | Item | Impact | Status | What unblocks it | Owning phase |
|---|---|---|---|---|---|
| KI-015 | UI base size | `project.godot` has no window size, so the 2D base is the engine default of 1152x648. 08 section 3 asks for a 1920x1080 base layout. A HUD designed on the wrong base would have to be redone | OPEN | A decision in task `00-technical-plan`, applied as an addition by `00-executable-baseline` | Phase 00 |
| KI-016 | No main scene and no automated tests | The project imports and has nothing to run. `tools/dev/run_tests` prints `tests/run_all.gd not present` and exits 0, so the supervisor's test check is not active yet | OPEN | Task `00-executable-baseline` adds the test entry point and a minimal main scene | Phase 00 |
| KI-017 | Input map and input contexts | The project defines no input action. Space is already bound to the built-in actions `ui_accept` and `ui_select` and is the planned jump key. An unfocused window ignores controllers (`ignore_joypad_on_unfocused_application=true`), which limits controller tests with several instances | OPEN | Phase 01 adds the gameplay actions as additions and keeps menu and race input apart. Phase 05 plans input for several instances | Phase 01; Phase 05; Phase 09 (menus) |
| KI-018 | The project icon is the engine logo | `icon.svg` appears to be the editor's default icon. It would ship as the application icon (`docs/ASSET_LICENSES.md` section 2.1) | OPEN | An original icon with a recorded decision that changes `application/config/icon`, or attribution under CC-BY-4.0 | Phase 09 or Phase 10 |
| KI-019 | Two non-default settings without an offline description | `gui/common/auto_focus_strategy=1` and `rendering/lights_and_shadows/multi_bounce_occlusion/enabled=true` are original settings. The offline API reference describes neither, so the focus behaviour and the rendering cost are unknown | OPEN | The cost is measured by `00-renderer-selection` and `00-performance-baseline`. Focus behaviour is tested with the first menus. A change needs a recorded decision | Phase 00 (measurement); Phase 09 (menus) |
| KI-020 | Large-file strategy | Git LFS is configured for no path, the supervisor refuses any file above 25 MB, and `.gitattributes` has explicit binary rules for 20 extensions only. A larger asset cannot be committed, every binary revision stays in history, and an unlisted binary type depends on Git's own detection, which misjudged the pitch PDF (decision D-017) | OPEN | Owner decisions O-1, O-2 and O-3. Workers cannot change `.gitattributes` or `.gitignore` | Phases 07 and 08 (first binary assets) |
| KI-021 | No licence file in the public repository | The repository is public and states no licence for the project's own code, documents and art | OPEN | The owner decides (O-11) | Owner; Phase 10 at the latest |
| KI-022 | Rendered runs need an unlocked desktop | Captures and benchmarks open a window and can fail when the desktop is locked. Rendered runs worked on 2026-12-18 (four probes of this task) | OPEN | The owner keeps the session unlocked (`PREFLIGHT.md` step 6). A task whose rendered run fails reports a hardware blocker and never substitutes a headless run | Every task with rendered evidence, from `00-executable-baseline` on |
| KI-023 | 09 metrics that need systems which do not exist yet | Network rates, full race and championship scenarios, load stalls and race-to-race memory growth cannot be measured before those systems exist | OPEN | The owning phases add the measurements. Until then reports list them as not applicable yet | Phase 01 onward; Phase 05 (network rates); Phase 06 (championship) |
| KI-024 | Starting several instances for network tests | A worker runs one wrapper command per call. How two to four local instances are started and driven inside those rules is not planned yet | OPEN | The Phase 05 plan, inside the wrapper rules. If no permitted way exists, it becomes a blocker of the multi-instance gate | Phase 05 |
| KI-025 | The offline API reference has no descriptions | `.godot/engine_docs` holds signatures and default values only. The meaning of a method or setting cannot be looked up offline | OPEN | Each task confirms behaviour with a small experiment and logs it (plan risk R9) | Every task |

## D. Not listed here

- Risks with their handling: `docs/REPOSITORY_AUDIT.md` section 10 and `docs/plans/PHASE_00.md` section 8.
- Accepted residual risks of the autonomous setup and the pace set by usage limits:
  `development/autonomy/DECISIONS.md` (D-015, D-016) and `docs/DEVELOPMENT_STATUS.md`.
- Blockers raised by the supervisor during the mission: `development/autonomy/BLOCKERS.md` (empty at audit time).
