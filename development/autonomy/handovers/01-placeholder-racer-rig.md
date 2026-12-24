# Handover: 01-placeholder-racer-rig

## Goal
The one placeholder racer of Phase 01 as a rigged, animated `.glb` made by a Blender Python generator
(TD-019), imported through the editor path (settles A-027, KI-014), drawn by a racer visual that chooses the
clip from `RacerState`, in four colour variants, used by the race screen; captures labelled TEMPORARY ASSET;
documents. Acceptance criteria: the task prompt.

## Session 1 END STATE (2026-12-24): status `partial` returned at the supervisor's wrap-up (context 81 %)
**Read this block first.** Session 1 was reading, one Blender probe and the design. Nothing of the
deliverable is built: no generator, no `.glb`, no game code, no test, no capture, no document.
`tools/dev/import` and `tools/dev/run_tests` were NOT run in session 1 (nothing that the engine reads
changed: only the empty `asset_sources/.gdignore` and files under `development/`).
A fresh session starts at "Exact next action" below; the sections "Facts found by reading", "Design
decided" and "Generator design details" hold everything needed, so the files they name need not be read
again (read only: `scripts/racers/racer_stand_in.gd`, `scripts/app/race_screen.gd`,
`scripts/capture/race_capture.gd` when the code that touches them is written).

HEAD `a52db70`; `git status` at the start showed only the supervisor's three files as modified.
**Written in session 1:** this file; `asset_sources/.gdignore` (empty, done); the probe
`development/autonomy/evidence/01-placeholder-racer-rig/blender_api_probe.py`;
`development/autonomy/evidence/01-placeholder-racer-rig/COMMANDS.md` (section 1.1 holds the probe run
with its whole output, section 1.2 what was not run; continue it with section 2 for session 2).
**Run in session 1 (ONE command, recorded in COMMANDS.md section 1.1):**
`tools/dev/blender --python development/autonomy/evidence/01-placeholder-racer-rig/blender_api_probe.py`
-> exit 0, `PROBE_DONE`. Its facts (Blender 5.3.0, hash 02f0899d78e3):
- glTF exporter has 116 options; `export_animation_mode` default `ACTIONS`, items
  `ACTIONS,ACTIVE_ACTIONS,BROADCAST,NLA_TRACKS,SCENE`; `export_merge_animation` default `ACTION`
  (items `NLA_TRACK,ACTION,NONE`); `export_nla_strips` default True; `export_force_sampling` True;
  `export_anim_slide_to_zero` False; `export_optimize_animation_size` True;
  `export_optimize_animation_keep_anim_armature` True; `export_rest_position_armature` True;
  `export_reset_pose_bones` True; `export_materials` items `EXPORT,PLACEHOLDER,VIEWPORT,NONE`;
  `export_vertex_color` items `MATERIAL,ACTIVE,NAME,NONE`; `export_format` must be passed (`"GLB"`).
  Every option name of the probe's `WANTED` list exists.
- Actions are slotted: `Action` has `slots` and `layers`, NO `fcurves`. `keyframe_insert` on a pose bone
  with an action assigned works and creates and assigns a slot named after the object; an NLA strip made
  with `track.strips.new(name, start, action)` takes that slot by itself.
- A new material has a node tree with `ShaderNodeBsdfPrincipled` at once. Reading `material.use_nodes`
  prints a DeprecationWarning WITH AN ABSOLUTE PATH (user name): never touch `use_nodes`, and redact
  absolute paths (`<repo>`) wherever Blender output is copied into COMMANDS.md (public remote, D-003).
- The first output line of that run is a harmless `bpy.rna WARNING ... 'export_format', 'default'` from
  reading the operator properties (probe only).
**The generator is NOT written yet.** No `.glb` exists. No Godot command was run.

## Facts found by reading (do not read these files again)
- **`RacerStandIn` must survive as a type.** `scripts/debug/collision_display.gd` (lines 119 to 151) and
  `tests/debug/test_collision_display.gd` (line 123) declare `var racer: RacerStandIn = _screen.get_racer()`
  and call `get_drawn_route/s/lateral/height`. Both files are OUTSIDE the write scope. So the object that
  `RaceScreen.get_racer()` returns must be a `RacerStandIn` at run time. Decision: the rigged racer is
  `class_name RacerVisual extends RacerStandIn` (`scripts/racers/racer_visual.gd`); it hides the box of the
  base class once the model is instanced (the box stays as the fallback if the model does not load, with
  `push_error`). `RaceScreen.get_racer()` keeps the return type `RacerStandIn`. Record this in
  ARCHITECTURE/KNOWN_ISSUES and propose a follow-up task (rename with `scripts/debug`, `tests/debug` in
  scope). `tests/racers/test_racer_stand_in.gd` (5 tests) stays valid for the base class.
- Also in scope and using the stand-in: `scripts/capture/camera_capture.gd` (`_body_corners` uses
  `get_drawn_body_height`), `scripts/capture/race_capture.gd` (`get_drawn_s`), `tests/app/test_race_screen.gd`
  (line 160). Keep `get_drawn_*` and `get_drawn_body_height` working on the subclass.
- Racer volume: 0.6 m wide, 0.6 m long, 1.8 m standing, 0.7 m sliding. Front of a racer = -Z of its node
  (centreline frame), right = +X. Build the model in Blender facing +Y (Blender +Y becomes glTF/Godot -Z),
  Z up, left side at -X.
- Motion (60 ticks/s): base speed 12 m/s, cap 18; lane change 0.16 s; jump 0.6 s in the air, apex 1.5 m;
  slide 0.7 s (`Mode.SLIDING`, `low_profile`); minor recovery 0.35 s (`recovery == MINOR`, racer keeps
  moving at half speed); major 1.2 s (`Mode.RECOVERING`, `recovery == MAJOR`, then placed in a free lane);
  fall: `Mode.AIRBORNE` going down, then put back at the anchor with `recovery == FALL`,
  `Mode.RECOVERING` for 1.5 s; protection 0.75 s. `MotionState` has no "ticks since landing": the clip
  `land` needs presentation memory. `MovementParams` holds `minor/major/fall_recovery_ticks`, `base_speed`,
  `tick_seconds`, `standing_height`, `sliding_height`.
- `RaceScreen.refresh_view` has `previous`/`current` `RaceState` (with `.tick`), `fraction`, and the
  `RacerState` of the slot (`before`, `now`): the visual can get the tick from there.
- Recorded scripts: `resources/maps/greybox_scripts/{clean_01..10,clean_18,recovery_minor,recovery_major,
  recovery_fall}.tres`. Capture fixtures to copy the pattern from: `scripts/capture/race_capture.gd` (shell,
  first pass, `_save_capture`, label) and `scripts/capture/camera_capture.gd` (passes, `--log`, sheets).
- Architecture suite: R6 is NOT scanned today ("read from the diff"). `tests/architecture/
  architecture_scan.gd` has `split_source`, `identifiers`, `script_paths`, `relative_path`; fixtures under
  `tests/architecture/fixtures/<tree>/scripts/...` with expected findings `"<path>:<line> <rule>: <what>"`
  in `test_architecture_scan.gd`; the project check goes into `test_layer_rules.gd`.
  `test_interface_document.gd` reads EVERY gdscript block of ARCHITECTURE.md: describe new classes in tables.
- Test time: the default run took 52.6 s of 60 s before this task (70 suites, 617 tests after the chase
  camera suite was deleted). About 7 s are left: keep the new suites cheap (no long race replays).
- Earlier Blender probe (proven API in Blender 5.3): `bpy.data.meshes.new` + `from_pydata`,
  `bpy.data.armatures.new`, `bpy.ops.object.mode_set(mode="EDIT")`, `edit_bones.new`, vertex groups
  `.add([...], w, "REPLACE")`, `modifiers.new("Armature", "ARMATURE")`, `body.parent = rig`,
  `pose.bones[..].rotation_mode = "QUATERNION"`, `bone.keyframe_insert("rotation_quaternion", frame=n)`,
  `rig.animation_data.action.name = ...`, `bpy.ops.export_scene.gltf(filepath=..., export_format="GLB")`.
  Not proven: several actions in one file, materials, a full humanoid, determinism of the bytes.
- Capture conventions (VISUAL_REFERENCE_MAP 4.3 and 4.6): file names
  `<id>_<subject>_<state>_<width>x<height>.png`; CAPTURES.md fields: id and file, reference (none here),
  scene, commit, seed, settings (requested and reached size, renderer, driver, engine), camera and
  lighting, game state, command, result (date, what was seen when opened).
- Documents to touch at the end: ASSET_LICENSES (row per generated file, template in its section 6, BEFORE
  first use), ART_ASSET_PLAN 1.2 (what was verified of the import path) and its row 13 of section 11,
  ARCHITECTURE (header note, 1.1 rows `assets/`, `asset_sources/`, `scenes`; 2.3 note; section 5 intro and
  row "Racer visual" at about line 2303, rows are one long line each: use Grep -o, never Read them whole),
  TECHNICAL_PLAN (append A-050 superseding A-027; append TD-039 racer visual, clip choice, import settings;
  never write the words "**added** to `project.godot`"), KNOWN_ISSUES (KI-014 to section E; new entries from
  KI-053 on; header note), DEVELOPMENT_STATUS (Phase 01 task log row after the row `01-follow-camera`),
  TESTING_GUIDE (new suites and the capture command).

## Design decided (not yet built)
1. **Generator** `asset_sources/characters/placeholder_racer/generate_placeholder_racer.py`, run as
   `tools/dev/blender --python asset_sources/characters/placeholder_racer/generate_placeholder_racer.py`.
   Writes `assets/characters/placeholder_racer.glb`. Prints size and SHA-256 (hashlib) and the counts
   (triangles, surfaces, materials, bones, clips) read back from the written file. No clock, no random.
   Also create the empty file `asset_sources/.gdignore`. No `.blend` is saved.
   - One mesh object of boxes and capsules, every vertex weighted 1.0 to one bone (rigid parts).
   - Bones (15, snake_case, no dots): `root`, `hips`, `spine`, `chest`, `head`, `upper_arm_l/r`,
     `lower_arm_l/r`, `upper_leg_l/r`, `lower_leg_l/r`, `foot_l/r`.
   - Materials (4 surfaces): `accent` (jacket, boot soles and trim), `dark` (trousers, gloves), `skin`
     (head), `boot` (light boot shells, large and clearly visible).
   - Clips, exact names: `idle`, `run`, `jump`, `fall`, `land`, `slide`, `stumble`, `crash`, `recover`;
     in place (no root motion); `slide` at most 0.7 m high; keyed with `keyframe_insert` per action; several
     actions exported in one file: try `export_animation_mode="ACTIONS"` with every action stashed on an
     NLA track, else `"NLA_TRACKS"` (CONFIRM BY EXPERIMENT and log it).
   - Determinism: run twice, compare the SHA-256 (also `FileAccess.get_sha256` in Godot).
2. **Import**: first `tools/dev/import` with defaults, read the generated
   `assets/characters/placeholder_racer.glb.import`; then set loop modes of `idle`, `run`, `fall`, `slide`
   through `_subresources` -> `animations` -> `settings/loop_mode` in that file and import again (check by
   test that the loop mode arrived; if an edited `.import` does not trigger a re-import, record it).
   `git status --short` after it: only expected files.
3. **Racer visual** `scripts/racers/racer_visual.gd` (`RacerVisual extends RacerStandIn`) +
   `scenes/characters/placeholder_racer.tscn` (instances the imported `.glb`), and
   `scripts/racers/racer_clip_selector.gd` (`RacerClipSelector extends RefCounted`, pure, headless):
   idle = grounded and not moving; run = grounded and moving (speed scale from `forward_speed`);
   jump = airborne rising; fall = airborne not rising; land = the first ticks after airborne -> grounded
   (memory in the selector, counted in ticks); slide = `Mode.SLIDING`; stumble = `recovery == MINOR`;
   crash = `recovery == MAJOR` until the last `recover` length; recover = end of MAJOR and the FALL wait,
   position taken from `recovery_ticks_left` so that it ends with the wait. The animation clock is the
   drawn simulation time (tick + fraction), `AnimationPlayer` in manual mode with `advance`: nothing
   depends on wall-clock time, and no script under `scripts/racers` writes simulation state.
   Four colours `#EF4444`, `#A855F7`, `#FACC15`, `#38BDF8`: one material per colour, a duplicate of the
   imported accent material that differs in `albedo_color` only, set with
   `set_surface_override_material` on the accent surface; mesh, skin and animation library stay shared.
4. **Race screen**: `_racer = RacerVisual.new()`; `refresh_view` also hands the `RacerState`s and the tick.
5. **Tests**: `tests/racers/test_placeholder_racer_asset.gd` (skeleton, bone names, skinned mesh, nine clips
   with length > 0, loop modes, size under 25 MB), `tests/racers/test_racer_clip_selector.gd` (the state
   sequences of the acceptance criteria), `tests/racers/test_racer_visual.gd` (placement, shared resources
   of four variants, colour only differs), R6 scan for `scripts/racers` in `tests/architecture` with a
   fixture tree, `tests/capture/test_racer_capture.gd`, `tests/app/test_race_screen.gd` (rigged racer).
6. **Captures** `scenes/capture/racer_capture.tscn` + `scripts/capture/racer_capture.gd`: r01 front, r02
   side, r03 rear, r04 to r12 one key pose per clip, r13 four colour variants, r14 rear view in the race;
   label "TEMPORARY ASSET" in every picture; at 1920x1080 and 1280x720; then CAPTURES.md with every file
   opened and described.
7. **Rendered ten finishes** (about 11 minutes, in the background, nothing beside it):
   `tools/dev/capture res://scenes/boot/boot.tscn --resolution 1920x1080 -- --run=race --script-runs=10
   --out=res://development/autonomy/evidence/01-placeholder-racer-rig/rendered_finish_runs.jsonl`, then a
   copy of `development/autonomy/evidence/01-follow-camera/compare_finish_logs.gd` in this task's evidence
   folder (read its head for the usage).

## Generator design details decided after the probe (write it this way)
- Poses are computed in Python per frame (30 fps, frames 0..N, loop clips use phase = frame mod N) and
  keyed on EVERY frame for all 15 bones (`rotation_quaternion`) plus `location` of `hips`.
- A pose is given as angles in degrees about the armature axes in the parent's frame (`rx`, `ry`, `rz`;
  `D = Rz @ Rx @ Ry`); the bone-local quaternion is `(R_rest^-1 @ D @ R_rest).to_quaternion()` with
  `R_rest = armature.bones[name].matrix_local.to_3x3()`; hips offset `loc = R_rest^-1 @ v`.
  Signs (model faces +Y, up +Z, right +X): hanging limbs `rx > 0` swing forward, `ry > 0` moves the end
  toward -X; upright bones `rx > 0` lean back, `rx < 0` forward; knee bends with `rx < 0`, elbow with
  `rx > 0`; foot `rx > 0` toes up; flat sole: `foot = -(hips_rx + thigh + knee)`.
- Two passes: pass 1 without any animation data sets each pose, calls `view_layer.update()`, reads the
  evaluated mesh (`body.evaluated_get(depsgraph).to_mesh()`) for the bounds and for grounding; pass 2
  creates one action per clip, keys the stored values, stashes it on an NLA track of the same name
  (`strips.new(name, 0, action)`), then sets `animation_data.action = None`.
- Grounding per clip: `frame` (lowest vertex at z = 0 in every frame: idle, land, slide, stumble, crash,
  recover) or `cycle` (one shift so that the lowest vertex of the whole clip is at 0: run, jump, fall).
  Self-check: the `slide` clip must stay at or below 0.70 m, else exit code 1.
- Clip lengths in frames: idle 60 (loop), run 12 (loop), jump 9, fall 12 (loop), land 6, slide 15 (loop),
  stumble 10, crash 18, recover 15. Slide: butt on the ground, legs forward and slightly up, arms out.
- Parts: capsules for the limbs (8 segments), boxes for the rest; arms at x = +-0.245 (width 0.59 m);
  rest height exactly 1.80 m; bones as listed in "Design decided" item 1, vertical at rest.
- Export: `export_format="GLB"`, `export_animation_mode="ACTIONS"`, `export_nla_strips=True`,
  `export_anim_slide_to_zero=True`, `export_texcoords=False`, `export_vertex_color="NONE"`, no cameras,
  lights or extras. Then read the GLB back (JSON chunk) for counts, clip names and durations, print
  `RACER_GEN...` lines, SHA-256 and size, and write `placeholder_racer_report.json` beside the script
  (no absolute path, no time stamp). Option `-- --out=<repo-relative .glb>` writes a second copy
  elsewhere (only for a byte comparison if two runs differ).

## Exact next action
1. `asset_sources/.gdignore` exists. Write the generator script (design item 1 and the details above); run it with
   `tools/dev/blender --python asset_sources/characters/placeholder_racer/generate_placeholder_racer.py`;
   fix until it prints its result line; run it a second time and compare the SHA-256.
2. Continue `development/autonomy/evidence/01-placeholder-racer-rig/COMMANDS.md` (it exists; section 1 is
   session 1) with a section 2: every command of session 2 with its real output, absolute paths of
   Blender output replaced by `<repo>`.
3. `tools/dev/import`, read the generated `.import`, `git status --short`; then design items 2 to 7 in order.
4. Update this file after each step.

## Open problems
- Unknown until tried: Blender 5.3 action API for several clips, whether the export is byte-identical
  twice, what the editor import makes of the file (node names, track paths, loop modes), whether an edited
  `.import` file triggers a re-import.
- A locked desktop blocks the captures and the rendered ten-finish run: hardware blocker, never headless.
