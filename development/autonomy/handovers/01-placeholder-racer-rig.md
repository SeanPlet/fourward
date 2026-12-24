# Handover: 01-placeholder-racer-rig

## Goal
The one placeholder racer of Phase 01 as a rigged, animated `.glb` made by a Blender Python generator
(TD-019), imported through the editor path (settles A-027, KI-014), drawn by a racer visual that chooses the
clip from `RacerState`, in four colour variants, used by the race screen; captures labelled TEMPORARY ASSET;
documents. Acceptance criteria: the task prompt.

## State at the supervisor's checkpoint of session 1 (2026-12-24, context 65 %)
**Nothing is written yet except this file. No command was run. Session 1 so far was reading only.**
HEAD `a52db70`; `git status` at the start showed only the supervisor's three files as modified.
No evidence folder exists yet (`development/autonomy/evidence/01-placeholder-racer-rig/`).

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

## Exact next action
1. Write `asset_sources/.gdignore` (empty) and the generator script (design item 1); run it with
   `tools/dev/blender --python asset_sources/characters/placeholder_racer/generate_placeholder_racer.py`;
   fix until it prints its result line; run it a second time and compare the SHA-256.
2. Start `development/autonomy/evidence/01-placeholder-racer-rig/COMMANDS.md` with every command and its
   real output from the first command on.
3. `tools/dev/import`, read the generated `.import`, `git status --short`; then design items 2 to 7 in order.
4. Update this file after each step.

## Open problems
- Unknown until tried: Blender 5.3 action API for several clips, whether the export is byte-identical
  twice, what the editor import makes of the file (node names, track paths, loop modes), whether an edited
  `.import` file triggers a re-import.
- A locked desktop blocks the captures and the rendered ten-finish run: hardware blocker, never headless.
