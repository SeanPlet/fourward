# Handover: 01-placeholder-racer-rig

## Goal
The one placeholder racer of Phase 01 as a rigged, animated `.glb` made by a Blender Python generator
(TD-019), imported through the editor path (settles A-027, KI-014), drawn by a racer visual that chooses the
clip from `RacerState`, in four colour variants, used by the race screen; captures labelled TEMPORARY ASSET;
documents. Acceptance criteria: the task prompt.

## Session history
- Session 1: reading, one Blender probe, design (COMMANDS.md section 1).
- Session 2: killed by the usage limit after 14 min; left the generator, a `.glb`, the report and licence
  rows in `docs/ASSET_LICENSES.md` (section 2.5) but NO record. Nothing of it is taken as evidence.
- Session 3 (now, Opus 5.5): re-ran everything; see "State" below.

## State (session 3)
DONE and recorded in `development/autonomy/evidence/01-placeholder-racer-rig/COMMANDS.md` (sections 2, 3.1, 3.2):
- Generator `asset_sources/characters/placeholder_racer/generate_placeholder_racer.py` (written in session 2,
  reviewed in session 3, unchanged). Command:
  `tools/dev/blender --python-exit-code 1 --python asset_sources/characters/placeholder_racer/generate_placeholder_racer.py`
  Two runs: SHA-256 `6d55a5f76e2ade5a9c7763e2367a298fff5bf1fcd113883da68dee11ee67acc9`, 159 480 bytes, equal.
  Counts: 1 mesh, 4 surfaces, 704 triangles, 656 vertices, 4 materials (accent, dark, skin, boot), 1 skin,
  15 bones, 9 clips (idle 2.0 s loop, run 0.4 loop, jump 0.3, fall 0.4 loop, land 0.2, slide 0.5 loop,
  stumble 0.3333, crash 0.6, recover 0.5), no texture/image/external URI. Slide max height 0.691 m.
DONE, NOT YET WRITTEN INTO COMMANDS.md (write section 3.3 to 3.5 next):
- `tools/dev/import` (first, defaults): exit 0, no error line; it imported `placeholder_racer.glb` and wrote
  `assets/characters/placeholder_racer.glb.import` (47 lines, `_subresources={}`, `meshes/generate_lods=true`).
- Probe `development/autonomy/evidence/01-placeholder-racer-rig/import_probe.gd`, run with
  `tools/dev/godot --headless -s res://development/autonomy/evidence/01-placeholder-racer-rig/import_probe.gd`:
  scene root `placeholder_racer (Node3D)` > `Rig (Node3D)` > `Skeleton3D` > `Body (MeshInstance3D)`;
  `AnimationPlayer` (child of root, root_node `..`, one library `""`). Skeleton path `Rig/Skeleton3D`, 15 bones
  with the right parents; mesh ArrayMesh 4 surfaces 704 triangles, skin 15 binds, materials StandardMaterial3D
  named accent/dark/skin/boot; 9 clips, lengths right, 15 tracks each (1 position track `Rig/Skeleton3D:hips`
  type 1, 14 rotation tracks type 2; constant tracks removed), loop_mode 0 everywhere at first.
- Edited the `.import`: `meshes/generate_lods=false`, `_subresources` with `animations/<fall|idle|run|slide>/
  settings/loop_mode: 1`. `tools/dev/import` again: exit 0, no error line, it RE-IMPORTED the file (edited
  `.import` triggers a re-import: proven). Probe again: loop_mode 1 for fall, idle, run, slide; 0 for others.
  BUT the editor rewrote the `.import` to 8 273 lines / about 272 KB: it writes every default option of each
  animation subresource incl. 256 `slice_N/*` entries x 8 keys. Decision: keep it (engine behaviour, text,
  stable), record as a new KNOWN_ISSUES entry (KI-053) with the size.
- `git status --short --untracked-files=all` after the first import: only the expected files.
- `tools/dev/godot_docs` was run (docs in `.godot/engine_docs/`).

## Design (decided; build in this order)
1. `scripts/racers/racer_clip_selector.gd` `RacerClipSelector extends RefCounted` (pure): `configure(params,
   lengths)`, `reset()`, `choose(previous, current, current_tick, fraction) -> StringName`, `get_clip()`,
   `get_clip_time()`. Precedence: MAJOR -> crash then recover (ends with recovery); FALL -> recover held at
   frame 0 until it ends with the wait; SLIDING -> slide (before MINOR: only clip as low as the volume);
   MINOR -> stumble; AIRBORNE rising -> jump (time from vertical speed), else fall (time from -v/g, looped);
   GROUNDED: land for its length after AIRBORNE->GROUNDED (memory `_landed_tick`), idle below 0.5 m/s, else
   run with the cycle tied to distance (stride = base_speed * run length). Clock: drawn time
   `(current_tick - 1 + fraction) * tick_seconds`; elapsed in a recovery `(N - ticks_left) - 1 + fraction`.
2. `scripts/racers/racer_visual.gd` `RacerVisual extends RacerStandIn` (RaceScreen.get_racer() must stay
   typed `RacerStandIn`, used by `scripts/debug`, `tests/debug` outside the scope). Loads
   `scenes/characters/placeholder_racer.tscn` once (node count must not grow per race), hides the base box
   (`_body.visible = false`) or keeps it with `push_error` if the model fails. AnimationPlayer in
   `ANIMATION_CALLBACK_MODE_PROCESS_MANUAL`; each frame `play(clip)` + `seek(time, true)`. Variants
   `#EF4444 #A855F7 #FACC15 #38BDF8`: duplicate of the imported `accent` material, only `albedo_color`
   differs, `set_surface_override_material` on the accent surface. New method `show_racer(course, previous:
   RacerState, current: RacerState, current_tick, fraction)`.
3. Race screen: `RacerVisual.new()`, `set_variant(slot)`, `refresh_view` calls `show_racer` with `current.tick`.
4. Tests: `tests/racers/test_placeholder_racer_asset.gd`, `test_racer_clip_selector.gd`,
   `test_racer_visual.gd`; R6 scan `state_write_findings` in `tests/architecture/architecture_scan.gd` +
   fixture `tests/architecture/fixtures/r6_state_writes/` + project check in `test_layer_rules.gd` (folder
   `racers` only: `scripts/app` sets `RaceSetup.match_id` legitimately); race screen test.
5. Capture labels of `race_capture.gd`/`camera_capture.gd` -> "TEMPORARY ASSET: placeholder racer and greybox
   course blocks". New capture fixture `scripts/capture/racer_capture.gd` + `scenes/capture/racer_capture.tscn`
   + `tests/capture/test_racer_capture.gd`.
6. Rendered runs, then the documents (list in the old handover facts: ASSET_LICENSES section 2.5 references
   must be changed to COMMANDS sections 3.1/3.2; ART_ASSET_PLAN 1.2 and row 13 of section 11; ARCHITECTURE;
   TECHNICAL_PLAN A-050, TD-039; KNOWN_ISSUES KI-014 closed, KI-053 .import size, KI-054 RacerVisual extends
   RacerStandIn; DEVELOPMENT_STATUS log row after `01-follow-camera`; TESTING_GUIDE).

## Facts kept from session 1 (still valid)
- Racer volume 0.6 x 0.6 x 1.8 m (slide 0.7). Front = -Z of the node; model built facing Blender +Y -> -Z.
- 60 ticks/s, base 12 m/s; lane change 0.16 s; jump 0.6 s air, apex 1.5 m; slide 0.7 s; minor 0.35 s; major
  1.2 s; fall wait 1.5 s. `recovery_ticks_left` = N at the hit tick, counts down, recovery ends at 0.
- Test time budget: 52.6 s of 60 s before this task: keep new suites cheap.
- Never touch `Material.use_nodes` in Blender (prints an absolute path). Redact `<repo>` in copied output.
- Rendered runs need an unlocked desktop (hardware blocker otherwise, never headless).
- Ten rendered finishes: `tools/dev/capture res://scenes/boot/boot.tscn --resolution 1920x1080 -- --run=race
  --script-runs=10 --out=res://development/autonomy/evidence/01-placeholder-racer-rig/rendered_finish_runs.jsonl`
  then compare with a copy of `development/autonomy/evidence/01-follow-camera/compare_finish_logs.gd`.

## Exact next action
Write COMMANDS.md sections 3.3 (first import), 3.4 (probe), 3.5 (import settings, re-import, probe, .import
size); then build design items 1 to 6.
