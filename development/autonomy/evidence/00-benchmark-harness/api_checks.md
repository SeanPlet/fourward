# Engine API checks of task 00-benchmark-harness

Every engine API that the benchmark harness (`scripts/benchmark/`, `scenes/benchmark/`, `tests/benchmark/`),
its evidence scripts and `docs/BENCHMARKING.md` use or name, with the file of the engine reference in which it
was found. The reference is the dump of the pinned engine (Godot `4.8.stable.steam.6b1d9928d`) that
`tools/dev/godot_docs` writes to `.godot/engine_docs/`. All class files are in
`.godot/engine_docs/doc/classes/`; the table gives the file name only.

How it was checked (session 5, 2026-12-22): one search per file for
`(method|member|constant|signal) name="<name>"`; every name below was found in the file named beside it. The
dump holds the signatures of this build but empty description texts, so what an API *means* is taken from its
name and from what the logged runs show (`COMMANDS.md`), and is said so where it matters.

## 1. Measurement

| API | Kind | Found in | Used for |
|---|---|---|---|
| `Time.get_ticks_usec` | method | `Time.xml` | Frame time: difference between two process frames (`benchmark.gd`) |
| `Time.get_ticks_msec` | method | `Time.xml` | Start-up record: time to scene ready, time of the first frame |
| `Time.get_datetime_string_from_system` | method | `Time.xml` | `run.started_utc` |
| `Engine.max_fps` | member | `Engine.xml` | Set to 0 for the run; recorded |
| `Engine.get_frames_drawn`, `Engine.get_physics_frames` | methods | `Engine.xml` | Frames drawn and physics ticks in the measured interval |
| `Engine.physics_ticks_per_second` | member | `Engine.xml` | Recorded |
| `Engine.get_version_info` | method | `Engine.xml` | `context.engine_version` |
| `RenderingServer.viewport_set_measure_render_time` | method | `RenderingServer.xml` | Switches the render-time measurement of the root viewport on |
| `RenderingServer.viewport_get_measured_render_time_cpu` | method | `RenderingServer.xml` | Render CPU ms (first part) |
| `RenderingServer.get_frame_setup_time_cpu` | method | `RenderingServer.xml` | Render CPU ms (second part) |
| `RenderingServer.viewport_get_measured_render_time_gpu` | method | `RenderingServer.xml` | Render GPU ms |
| `RenderingServer.frame_post_draw` | signal | `RenderingServer.xml` | The capture waits for drawn frames |
| `Performance.get_monitor` | method | `Performance.xml` | Reads every monitor below |
| `Performance.TIME_PROCESS`, `TIME_PHYSICS_PROCESS` | constants | `Performance.xml` | Stored as maxima over the last second, never as frame times |
| `Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME`, `RENDER_TOTAL_PRIMITIVES_IN_FRAME`, `RENDER_TOTAL_OBJECTS_IN_FRAME` | constants | `Performance.xml` | Draw calls, primitives, objects in frame |
| `Performance.RENDER_VIDEO_MEM_USED`, `RENDER_TEXTURE_MEM_USED`, `RENDER_BUFFER_MEM_USED` | constants | `Performance.xml` | Video, texture and buffer memory |
| `Performance.MEMORY_STATIC` | constant | `Performance.xml` | Static memory |
| `Performance.OBJECT_NODE_COUNT`, `OBJECT_COUNT` | constants | `Performance.xml` | Node count, object count |
| `Performance.PHYSICS_3D_ACTIVE_OBJECTS`, `PHYSICS_3D_COLLISION_PAIRS`, `PHYSICS_3D_ISLAND_COUNT` | constants | `Performance.xml` | Physics-object counts |
| `Performance.PIPELINE_COMPILATIONS_CANVAS`, `_MESH`, `_SURFACE`, `_DRAW`, `_SPECIALIZATION` | constants | `Performance.xml` | Pipeline compilations |
| `OS.get_static_memory_peak_usage` | method | `OS.xml` | `memory.static_peak_bytes` |

## 2. Context of a run

| API | Kind | Found in | Used for |
|---|---|---|---|
| `OS.get_cmdline_user_args` | method | `OS.xml` | The user arguments after `--` |
| `OS.get_processor_name`, `OS.get_processor_count` | methods | `OS.xml` | CPU name and logical cores |
| `OS.get_memory_info` | method | `OS.xml` | RAM (key `physical`) |
| `OS.get_name`, `OS.get_version` | methods | `OS.xml` | OS name and version |
| `OS.get_video_adapter_driver_info` | method | `OS.xml` | GPU driver name and version |
| `OS.is_debug_build` | method | `OS.xml` | Build type |
| `OS.has_feature` | method | `OS.xml` | `is_editor_build` (feature `editor`) |
| `RenderingServer.get_video_adapter_name`, `get_video_adapter_vendor`, `get_video_adapter_api_version` | methods | `RenderingServer.xml` | GPU name, vendor, API version |
| `RenderingServer.get_current_rendering_method`, `get_current_rendering_driver_name` | methods | `RenderingServer.xml` | Rendering method and driver |
| `DisplayServer.get_name` | method | `DisplayServer.xml` | `headless` marks a run that renders nothing |
| `DisplayServer.window_set_vsync_mode`, `window_get_vsync_mode` | methods | `DisplayServer.xml` | VSync off for the run; recorded |
| `DisplayServer.VSYNC_DISABLED`, `VSYNC_ENABLED` | constants | `DisplayServer.xml` | Values of the VSync mode |
| `DisplayServer.window_can_draw` | method | `DisplayServer.xml` | Validity: frames in which the window could not draw |
| `DisplayServer.window_is_focused` | method | `DisplayServer.xml` | Window focus record |
| `DisplayServer.window_get_size`, `window_get_mode`, `window_get_current_screen` | methods | `DisplayServer.xml` | Window size and mode, screen index |
| `DisplayServer.screen_get_size`, `screen_get_refresh_rate` | methods | `DisplayServer.xml` | Screen size and refresh rate |
| `Window.size` | member | `Window.xml` | Root viewport size |
| `Node.get_viewport`, `Node.get_tree` | methods | `Node.xml` | Root viewport, scene tree |
| `Viewport.get_viewport_rid` | method | `Viewport.xml` | The viewport whose render time is measured |
| `SceneTree.quit`, `SceneTree.root` | method, member | `SceneTree.xml` | Exit code of the run; root window |
| `SceneTree.process_frame` | signal | `SceneTree.xml` | `quality_probe.gd` only |
| `MainLoop` | class | `MainLoop.xml` | Named by the hygiene rule of TD-023 and TD-025 |

## 3. Quality profile, render scale and capture

| API | Kind | Found in | Used for |
|---|---|---|---|
| `Viewport.scaling_3d_scale` | member | `Viewport.xml` | `--render-scale` |
| `Viewport.msaa_3d`, `screen_space_aa`, `use_taa`, `use_debanding` | members | `Viewport.xml` | The four viewport settings of a profile |
| `Viewport.MSAA_DISABLED`, `MSAA_4X`, `SCREEN_SPACE_AA_DISABLED`, `SCREEN_SPACE_AA_FXAA` | constants | `Viewport.xml` | Profile values; probe |
| `Environment.ssao_enabled`, `ssil_enabled`, `sdfgi_enabled`, `glow_enabled`, `volumetric_fog_enabled` | members | `Environment.xml` | The five environment settings of a profile |
| `Light3D.shadow_enabled` | member | `Light3D.xml` | Directional shadow on or off |
| `DirectionalLight3D.directional_shadow_mode`, `directional_shadow_max_distance` | members | `DirectionalLight3D.xml` | Shadow splits and distance |
| `DirectionalLight3D.SHADOW_ORTHOGONAL` | constant | `DirectionalLight3D.xml` | Default of the profile resource |
| `RenderingServer.directional_shadow_atlas_set_size` | method | `RenderingServer.xml` | Shadow atlas size |
| `RenderingServer.directional_soft_shadow_filter_set_quality` | method | `RenderingServer.xml` | Shadow filter quality |
| `RenderingServer.SHADOW_QUALITY_HARD` | constant | `RenderingServer.xml` | Default of the profile resource |
| `ProjectSettings.get_setting` | method | `ProjectSettings.xml` | Puts the two shadow settings back after an embedded run (tests) |
| `Object.get`, `Object.set` | methods | `Object.xml` | Apply and read back a setting by name |
| `Viewport.get_texture` | method | `Viewport.xml` | Capture |
| `ViewportTexture` | class | `ViewportTexture.xml` | Type of the viewport texture |
| `Texture2D.get_image` | method | `Texture2D.xml` | Capture (inherited by `ViewportTexture`) |
| `Image.save_png`, `is_empty`, `get_width`, `get_height` | methods | `Image.xml` | Capture |
| `Image.load_from_file`, `get_size`, `get_pixel` | methods | `Image.xml` | `evidence_check.gd` only |

## 4. Corridor

| API | Kind | Found in | Used for |
|---|---|---|---|
| `Node.add_child`, `get_children`, `set_process`, `name` | methods, member | `Node.xml` | Building and walking the tree |
| `Node3D.position`, `rotation`, `rotation_degrees`, `scale` | members | `Node3D.xml` | Placement |
| `Environment.background_mode`, `sky`, `ambient_light_source`, `tonemap_mode`, `fog_enabled`, `fog_light_color`, `fog_density` | members | `Environment.xml` | Base environment |
| `Environment.BG_SKY`, `AMBIENT_SOURCE_SKY`, `TONE_MAPPER_FILMIC` | constants | `Environment.xml` | Base environment |
| `Sky.sky_material` | member | `Sky.xml` | Sky |
| `ProceduralSkyMaterial.sky_top_color`, `sky_horizon_color`, `ground_horizon_color`, `ground_bottom_color` | members | `ProceduralSkyMaterial.xml` | Sky |
| `WorldEnvironment.environment` | member | `WorldEnvironment.xml` | Base environment |
| `Light3D.light_energy` | member | `Light3D.xml` | Sun |
| `Camera3D.fov`, `far`, `current` | members | `Camera3D.xml` | Follow camera |
| `MeshInstance3D.mesh` | member | `MeshInstance3D.xml` | Mesh instances |
| `GeometryInstance3D.material_override`, `cast_shadow` | members | `GeometryInstance3D.xml` | Shared materials; shadow casting |
| `GeometryInstance3D.SHADOW_CASTING_SETTING_OFF` | constant | `GeometryInstance3D.xml` | Parts that cast no shadow |
| `MultiMesh.transform_format`, `use_colors`, `mesh`, `instance_count` | members | `MultiMesh.xml` | Crowd, trees, skyline |
| `MultiMesh.set_instance_transform`, `set_instance_color` | methods | `MultiMesh.xml` | Crowd, trees, skyline |
| `MultiMesh.TRANSFORM_3D` | constant | `MultiMesh.xml` | Transform format |
| `MultiMeshInstance3D.multimesh` | member | `MultiMeshInstance3D.xml` | Crowd, trees, skyline |
| `GPUParticles3D.amount`, `lifetime`, `local_coords`, `use_fixed_seed`, `seed`, `process_material`, `draw_pass_1`, `visibility_aabb` | members | `GPUParticles3D.xml` | Effects |
| `ParticleProcessMaterial.direction`, `spread`, `initial_velocity_min`, `initial_velocity_max`, `gravity`, `scale_min`, `scale_max`, `emission_shape`, `emission_box_extents` | members | `ParticleProcessMaterial.xml` | Effects |
| `ParticleProcessMaterial.EMISSION_SHAPE_BOX` | constant | `ParticleProcessMaterial.xml` | Streaks |
| `StandardMaterial3D` | class | `StandardMaterial3D.xml` | Every material of the corridor |
| `BaseMaterial3D.albedo_color`, `roughness`, `emission_enabled`, `emission`, `emission_energy_multiplier`, `shading_mode`, `vertex_color_use_as_albedo`, `vertex_color_is_srgb`, `transparency`, `blend_mode`, `cull_mode`, `billboard_mode` | members | `BaseMaterial3D.xml` | Flat greybox materials |
| `BaseMaterial3D.SHADING_MODE_UNSHADED`, `TRANSPARENCY_ALPHA`, `BLEND_MODE_ADD`, `CULL_DISABLED`, `BILLBOARD_PARTICLES` | constants | `BaseMaterial3D.xml` | Skyline and particle materials |
| `Resource.resource_name` | member | `Resource.xml` | Material key |
| `BoxMesh` (`size`) | class, member | `BoxMesh.xml` | Unit box |
| `CapsuleMesh.radius`, `height`, `radial_segments`, `rings` | members | `CapsuleMesh.xml` | Racers, spectators |
| `CylinderMesh.top_radius`, `bottom_radius`, `height`, `radial_segments`, `rings` | members | `CylinderMesh.xml` | Tree trunks |
| `SphereMesh.radius`, `height`, `radial_segments`, `rings` | members | `SphereMesh.xml` | Tree crowns, token |
| `QuadMesh.size`, `PlaneMesh.size` | members | `QuadMesh.xml`, `PlaneMesh.xml` | Particle meshes |
| `Mesh.get_surface_count`, `surface_get_material` | methods | `Mesh.xml` | Census of surfaces and materials |
| `StaticBody3D` | class | `StaticBody3D.xml` | Track collision |
| `AnimatableBody3D.sync_to_physics` | member | `AnimatableBody3D.xml` | Train and racer bodies |
| `CollisionObject3D` | class | `CollisionObject3D.xml` | Census of physics bodies |
| `CollisionShape3D.shape` | member | `CollisionShape3D.xml` | Collision shapes |
| `BoxShape3D.size` | member | `BoxShape3D.xml` | Track, barrier and train shapes |
| `CapsuleShape3D.radius`, `height` | members | `CapsuleShape3D.xml` | Racer shape |
| `RandomNumberGenerator.seed`, `randf`, `randf_range`, `randi_range` | member, methods | `RandomNumberGenerator.xml` | Seeded placement |
| `Object.get_instance_id` | method | `Object.xml` | Census of distinct meshes and materials |
| `Color.to_rgba32` | method | `Color.xml` | Instance colour in the composition manifest |
| `String.sha256_text` | method | `String.xml` | Composition hash |

## 5. Files, data and helpers

| API | Kind | Found in | Used for |
|---|---|---|---|
| `ResourceLoader.exists` | method | `ResourceLoader.xml` | Is there a preset or profile with this name |
| `FileAccess.open`, `store_string`, `close`, `get_open_error`, `file_exists`, `get_file_as_string` | methods | `FileAccess.xml` | Result file, index file |
| `FileAccess.WRITE` | constant | `FileAccess.xml` | Result file, index file |
| `FileAccess.get_file_as_bytes` | method | `FileAccess.xml` | `evidence_check.gd` only |
| `DirAccess.dir_exists_absolute`, `make_dir_recursive_absolute`, `get_files_at` | methods | `DirAccess.xml` | Output folder; files of a result folder |
| `JSON.stringify`, `parse`, `get_error_line`, `get_error_message`, `data` | methods, member | `JSON.xml` | Result and budget files |
| `String.get_base_dir`, `get_file`, `path_join` | methods | `String.xml` | Paths |
| `PackedInt64Array.sort`, `bsearch` | methods | `PackedInt64Array.xml` | Percentiles; histogram bins |
| `PackedFloat64Array` | class | `PackedFloat64Array.xml` | Value series |
| `snappedf`, `is_finite`, `posmod`, `fposmod`, `error_string` | functions | `@GlobalScope.xml` | Rounding, checks, wrapping, error texts |
| `get_basename`, `get_extension`, `rpad`, `lpad`, `trim_suffix`, `trim_prefix`, `substr`, `begins_with`, `ends_with`, `contains`, `replace`, `split`, `join`, `to_lower`, `rstrip`, `repeat` | methods of `String` | `String.xml` (one counted search: 16 of 16 names found) | Texts, paths, tables |
| `clampi`, `clampf`, `ceili`, `floori`, `roundi`, `maxi`, `mini`, `maxf`, `minf`, `absf`, `deg_to_rad`, `sin`, `typeof`, `str` | functions | `@GlobalScope.xml` (one counted search: 14 of 14 names found) | Arithmetic and type checks |
| `RegEx.create_from_string`, `search_all`; `RegExMatch.get_string` | methods | `RegEx.xml`, `RegExMatch.xml` | `evidence_check.gd` only |

## 6. Engine command-line flags

The flags are no class members, so the class reference does not hold them. Source: the output of
`tools/dev/godot --help`, logged by task `00-technical-plan`
(`development/autonomy/evidence/00-technical-plan/COMMANDS.md`, lines 267 to 277 of that file, read in session 5
of this task). Each flag was also used in a logged run of this task.

| Flag | In the `--help` log | Logged run of this task (`COMMANDS.md`) |
|---|---|---|
| `--rendering-method <renderer>` | yes | Sections 5.1, 5.2, 13 |
| `--rendering-driver <driver>` | yes | Sections 5.2, 13 |
| `--resolution <W>x<H>` | yes | Sections 8 to 14 |
| `--disable-vsync` | yes | Sections 8 to 14 |
| `--gpu-profile` | yes | Section 12 (`gpu_profile_excerpt.log`) |
| `--clear-shader-cache` | yes | Section 14.1 |
| `--headless`, `-s <script>` | not searched for in that log | Sections 2, 11, 15, 16, 17 |

## 7. What the reference could not settle

- **Which quality settings a rendering method lacks.** Not in the class reference. Taken from the warnings of
  the engine in three probe runs (`quality_probe.gd`, `COMMANDS.md` section 6).
- **That `Performance.TIME_PROCESS` is a maximum over the last second.** Taken from
  `docs/plans/PHASE_00.md` section 2.4 (a probe of the planning task); the description text of the dump is
  empty. The harness stores the value as a monitor and never as a frame time.
- **`RenderingServer` frame-profile methods** are not exposed to scripts in this build
  (`docs/plans/PHASE_00.md` section 2.4); the harness does not use them. A per-pass GPU breakdown comes from the
  engine flag `--gpu-profile` only.
- **Units of the render-time getters.** The harness treats the three values as milliseconds
  (`docs/plans/PHASE_00.md` section 7.4). The logged runs fit that reading: 0.48 ms CPU and 0.81 ms GPU beside
  a frame time of 1.41 ms (`COMMANDS.md` section 8). No independent profiler was available to confirm it.

## 8. The APIs that `docs/BENCHMARKING.md` names (session 6, 2026-12-22)

`docs/BENCHMARKING.md` was written in session 6, after this list. One search of the document for every text of
the form `<Class>.<member>` with one of the engine classes of sections 1 to 5 gave 69 hits with 57 different
names (at the time of the search); each was compared with the tables above by the worker, and each is listed
there:

- section 1: `Time.get_ticks_usec`, `Time.get_ticks_msec`, `Engine.max_fps`, `Engine.get_frames_drawn`,
  `Engine.get_physics_frames`, `Engine.physics_ticks_per_second`, `Engine.get_version_info`, the four
  render-time methods of `RenderingServer`, `Performance.get_monitor` with the monitors it names,
  `OS.get_static_memory_peak_usage`;
- section 2: the `OS` methods for processor, memory, system, driver, build type and feature; the
  `RenderingServer` methods for adapter, rendering method and driver; the `DisplayServer` methods and the
  constant `VSYNC_DISABLED`; `Window.size`;
- section 3: `Viewport.scaling_3d_scale`, the four viewport settings, `Light3D.shadow_enabled`, the two members
  of `DirectionalLight3D`, the two shadow methods of `RenderingServer`;
- section 4: `String.sha256_text`, and the classes that the document names without a member (`StaticBody3D`,
  `AnimatableBody3D`, `GPUParticles3D`, `WorldEnvironment`, `MultiMesh`, `CollisionShape3D`,
  `CollisionObject3D`);
- section 6: the engine flags `--resolution`, `--disable-vsync`, `--rendering-method`, `--rendering-driver`,
  `--clear-shader-cache`, `--gpu-profile`, `--headless` and `-s`.

The document names no engine API that this list lacks, so no row was added. `TD-025` of
`docs/TECHNICAL_PLAN.md` names `SceneTree` only.
