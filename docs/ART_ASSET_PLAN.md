# Art asset plan

_Written by task `00-visual-reference-map` on 2026-12-18 at repository HEAD `ca58dcb`. It fulfils the second half
of the Phase 00 duty of `08_APPROVED_ART_AND_UI.md` section 7 ("document a reference-to-scene mapping and art asset
plan"). The first half is `docs/VISUAL_REFERENCE_MAP.md`, called "the map" below._

This plan says, for every category of art and audio the slice needs, how it is budgeted, how it can be made with
the tools that are installed, which phase makes it, and how its origin is recorded. It also names what cannot be
made inside the mission's permissions and what the specification allows instead. It changes nothing in the approved
direction, the scope or any acceptance criterion. Where this document and the design pack differ, the design pack
is right.

Short names:

- **MASTER** is `MASTER_PROMPT.md`; 01, 02, 03, 05, 07, 08, 09, 10 and 13 are the other documents of
  `Fourward_Development_Pack_V5_3/`. **Page N** is `references/approved_pitch/page-NN.png`.
- **Capture ids** (C01, A01, E01, V01) are defined in the map, section 3.3.
- **KI-nnn** is an entry of `docs/KNOWN_ISSUES.md`; **D-nnn** is an entry of `development/autonomy/DECISIONS.md`.
- **Evidence** is in `development/autonomy/evidence/00-visual-reference-map/`: `COMMANDS.md` (section 5 holds the
  tool checks), `blender_probe.json`, `glb_probe.json`, `font_probe.json`.

## Overview

| Asset category | Section | 09 tier or budget class | Owning phase | Blocked or external part |
|---|---:|---|---|---|
| The four athletes and their power boots | 2 | Tier A (09 lists racers in the playable corridor) | 07 | None. Quality risk, section 1.6 |
| Rig and animation set | 3 | Tier A; one shared set of rig and animation resources | 07 | Motion capture and animation packs |
| Environment of the seven districts | 4 | Tiers A, B and C for each district | 08 | Texture libraries, scanned or photographed material |
| Hazards and trains | 5 | Tier A; decorative trains tier B or C | 08 (greybox 01, 03, 04) | None |
| Props, crowd and sponsor assets | 6 | Tiers B and C | 08; 09 for the paddock and podium props | Trademark clearance of invented names |
| VFX | 7 | Capped effects | 02 first, 07, 09 final, 10 | None |
| UI theme, fonts and icons | 8 | UI | 01 and 02 skeleton, 09 final, 10 | Licensed fonts; studio identity |
| Module card art | 9 | UI | 06 placeholders, 09 final | Commissioned or externally generated illustration |
| Audio, music and commentary voices | 10 | Audio | 02 first cues, 09 commentary, 10 audio and music | Licensed music; recorded voices |

Section 11 lists every blocked or external item with its permitted fallback. Section 12 lists the assets by phase.
The last section is the stress-scene composition estimate that task `00-benchmark-harness` uses.

## 1. Rules that hold for every asset

### 1.1 Provenance and licence

The rule is section 5 of `docs/ASSET_LICENSES.md`. In short:

| Rule | Source |
|---|---|
| **Original or licensed only.** A file enters the repository only if a worker made it for this project with the installed tools, or the owner supplied it together with a licence that allows its use | MASTER sections 5, 13 and 15; 08 section 2; `docs/ASSET_LICENSES.md` section 5, rule 1 |
| **Recorded before use.** The row in `docs/ASSET_LICENSES.md` (template in its section 6) is written in the same task that adds the file, before any scene, script or resource refers to it | Rule 2 |
| **Workers download and buy nothing.** Every asset of the mission is authored in the repository. A third-party asset can come only from the owner, with its licence | Rule 4; worker contract |
| **Committing is publishing.** The remote is public (D-003), so a third-party file is committed only if its licence allows redistribution of the file itself | Rule 3 |
| **The references are a target, never a source.** No pitch page or reference image is used as a texture, sprite, UI art, font source or audio source. Nothing is copied from the games named as inspiration. No recognisable copyrighted character is imitated | MASTER sections 1, 1B and 13; rule 5 |
| **Derived files follow their sources.** A baked texture, an atlas, an exported model, a rendered portrait or a converted audio file is listed with the script and the source files it was made from | Rule 8 |
| **Placeholders and engine content get rows too.** A placeholder row names the phase that replaces it. An engine-bundled font that the shipped game relies on is third-party content | Rules 6 and 7 |

Every category below is planned as **original work**. Its provenance entry is therefore always the same: origin
"task id, tool and version, generator script", licence "the project's own work" (the repository has no licence file
yet: KI-021, the owner's decision), and one row per file or folder before first use.

### 1.2 The installed tools and what was checked

Only three tools make assets: Godot 4.8, Blender through `tools/dev/blender`, and ffmpeg through `tools/dev/ffmpeg`.
A worker runs one wrapper command per call. No interactive editor can be operated, so **every asset is produced by a
script or written as a text file**; nothing is sculpted, painted or keyed by hand in a user interface.

| Tool | Used for | Checked in this task | Not checked |
|---|---|---|---|
| Godot `4.8.stable` (pinned: D-013, D-024) | Scenes, materials, shaders, particles, the UI theme, renders of 3D scenes into image files, sound synthesis by script | Every engine class and member named in this plan exists in `.godot/engine_docs` (`COMMANDS.md` section 5.5). A skinned, animated `.glb` written by Blender loads at run time through `GLTFDocument.append_from_buffer` and `generate_scene` and yields a `Skeleton3D` with 2 bones, a skinned `MeshInstance3D` and an `AnimationPlayer` with the animation (`glb_probe.json`). The engine's built-in font was identified (`font_probe.json`, section 8.2) | **The editor import path** for `.glb` files: import settings, LOD generation (`meshes/generate_lods`), shadow meshes, materials and animation libraries. It stays unproven until the first asset is imported (KI-014). Lightmap baking from a script. Any render of a real asset |
| Blender `5.3.0`, started in background mode with factory settings; its Python is 3.13 with `numpy` 2.3 and the `wave` module | Models, rigs, skin weights and keyframes written by Python; glTF export; texture baking; still renders | Operators `export_scene.gltf` and `export_scene.fbx` are registered. A mesh with an armature, skin weights and an animation was exported to `.glb` (4,916 bytes; 1 mesh, 1 skin, 2 joints, 1 animation). A Cycles ambient-occlusion bake ran in background mode (the image changed from 0 to a mean of 0.90). Still renders with Cycles and with EEVEE ran in background mode (`blender_probe.json`) | Normal-map baking, textures inside a `.glb`, shape keys, a rig with a full humanoid bone set, and the time a real asset takes |
| ffmpeg `9.0` | WAV to Ogg Vorbis, evidence clips and contact sheets, simple signal generation | The encoder `libvorbis` and the filter `aevalsrc` exist. The filter `flite` (offline speech synthesis) exists and lists five voices (`COMMANDS.md` section 5.1) | No file was encoded. The licence of the `flite` voices (section 10.4) |

Exported builds are possible since D-022 (`tools/dev/export`, `tools/dev/run_build`). No asset has been through an
export yet, so what an exported build shows of any asset is unverified until the first task that exports one.

**Verified by task `01-placeholder-racer-rig`** (2026-12-24; evidence
`development/autonomy/evidence/01-placeholder-racer-rig/COMMANDS.md` sections 3.1 to 3.5 and 4), with the first
game asset, the TEMPORARY placeholder racer `assets/characters/placeholder_racer.glb`:

- Blender 5.3.0 in background mode builds a humanoid of 24 parts with an armature of 15 bones, rigid skin weights
  and nine actions, and its exporter writes the nine as separate animations of one self-contained `.glb`
  (`export_animation_mode="ACTIONS"`, each action stashed on an NLA track of its name). Two runs of the generator
  gave the same bytes (SHA-256 `6d55a5f7...acc9`, 159 480 bytes): scripted assets can be reproducible.
- **The editor import path works** for such a file (KI-014 and A-027 closed): `tools/dev/import` imported it
  without an error line; the imported `PackedScene` holds one `Skeleton3D` with the 15 bones and their parents,
  one skinned `MeshInstance3D` (`ArrayMesh`, `Skin` of 15 binds, the four `StandardMaterial3D` named as in
  Blender) and an `AnimationPlayer` whose one library holds the nine clips at their lengths.
- With the default `animation/remove_immutable_tracks=true` a clip keeps only the channels that change (here 15
  tracks of 45: one position track of `hips`, 14 rotation tracks). glTF has no loop flag: loops are set per clip
  in `_subresources` (`settings/loop_mode`). An edited `.import` file makes the next `tools/dev/import` re-import
  the asset; the editor then rewrites the file with every default of each animation subresource (KI-053).
- Settings chosen: `meshes/generate_lods=false` (a temporary figure of 704 triangles), loop mode 1 for `idle`,
  `run`, `fall`, `slide`; every other option at its default (`animation/fps=30` equals the generator's rate;
  `materials/extract=0`, the materials stay inside the imported scene).
- Four racers share the imported mesh, skin and animation library; each has its own skeleton node and pose, and
  its colour is a duplicate of the `accent` material set as a surface override (09: reuse rig and animation
  resources for four racers). A clip that does not loop, sought to its end, finishes: the player then reports no
  current animation while the skeleton keeps the end pose.
- Measured counts of this asset, for the budget work of later tasks (not a budget): **704 triangles, 656
  vertices, 4 surfaces, 4 materials, 15 bones, 9 clips** (0.2 s to 2.0 s), 159 480 bytes, no texture.
- Still not checked: LOD generation, shadow meshes, extracted materials, textures inside a `.glb`, shape keys, a
  rig with more bones, and what an exported build shows of an asset.

### 1.3 Production paths

| Kind of asset | Path | What is stored |
|---|---|---|
| Static model | A Blender Python script builds the mesh from numbers (primitives, extrusions, bevels, lofted profiles), assigns materials and UVs and exports `.glb`. Godot imports it | The script (the source of record) and the `.glb` |
| Rigged, animated model | The same, with an armature, skin weights and keyframes written by the script. The exported `.glb` carries skin and animations | The script and the `.glb` |
| Texture | (a) A bake in Blender with Cycles (ambient occlusion is proven); (b) a procedural image computed by script (`numpy` in Blender's Python, or `Image` with `FastNoiseLite` in a Godot tool script); (c) engine resources that need no file: `GradientTexture1D`, `GradientTexture2D`, `NoiseTexture2D` | The script and the PNG, or the text resource |
| Illustration (portraits, card art, impostor cards, skyline panels) | A render of an original 3D scene with the game's own models and shading: in the engine through a `SubViewport` (`render_target_update_mode`), `Viewport.get_texture` and `Image.save_png`, started with `tools/dev/capture`; or a Blender still render | The scene or script and the PNG |
| Vector shape (panels, icons, marks) | `StyleBoxFlat` (its `skew` gives slanted panels), custom `Control` drawing (`draw_colored_polygon`, `draw_polygon`, `draw_polyline`), or an SVG file written as text and imported with `svg/scale` | Text files only |
| Shader and material | `.gdshader` and `ShaderMaterial` or `StandardMaterial3D` resources written as text | Text files only |
| Effect | Engine nodes and resources only (section 7) | Text files and small generated textures |
| Sound | Samples computed by script and saved as WAV (`AudioStreamWAV.save_to_wav` in a Godot tool script, or `numpy` with `wave` in Blender's Python), converted to Ogg Vorbis with ffmpeg where a file is long | The script and the audio file |

Generator scripts are deterministic: fixed seeds, no dependence on the clock. A changed script is the only reason to
regenerate a binary file, because every revision of a binary file stays in the history (KI-020).

### 1.4 Points the technical plan must settle before the first asset

These are engineering conventions, not art decisions. Task `00-technical-plan` owns them.

| Point | Why |
|---|---|
| Where generator scripts and source files live | A task scope cannot start with `tools/` (`docs/plans/PHASE_00.md` section 3). The folder needs a `.gdignore` if the engine must not import what is in it |
| Whether `.blend` files are stored at all | The project setting `filesystem/import/blender/enabled` defaults to `true`: the engine would try to import a `.blend` file that lies in the imported tree. Whether that works on this machine is unverified. A scripted model can be rebuilt from its script, so the `.blend` file is not needed as a source |
| How an import is verified | KI-014: the first imported `.glb` proves or disproves the editor import path. `tools/dev/import` must stay free of errors after it |
| File sizes and formats | The supervisor refuses files above 25 MB (KI-020). `.gitattributes` has binary rules for `glb`, `blend`, `png`, `jpg`, `webp`, `exr`, `hdr`, `ktx2`, `wav`, `ogg`, `mp3`, `ttf`, `otf` and seven more types. A binary type outside that list depends on Git's own detection (D-017); workers cannot change the file |

### 1.5 Budget classes

09 defines three tiers for the race environment. The other classes below are this plan's names for the limits that
09 states in words.

| Class | Meaning | Source |
|---|---|---|
| **Tier A**, playable corridor | "All valid branches, roofs, rails, ramps, collision barriers, racers, pickups, hazards and recovery anchors": real 3D meshes, efficient authored collision proxies, authoritative state | 09, tier table |
| **Tier B**, near scenery | "Non-playable building fronts, balconies, rail supports, banners, foliage, spectator stands": shallow facades or shells, baked detail, shared materials, instancing, selected LOD; no per-object scripts, physics, AI or replication unless justified | 09, tier table |
| **Tier C**, distant scenery | "Skyline, inaccessible blocks, distant trains/roads, distant crowds, sky, clouds": layered silhouettes, panoramas, impostors, grouped cards; no gameplay simulation | 09, tier table |
| **Capped effects** | "cap trails, sparks, confetti and lights"; no unbounded spawning; only cosmetic effects are culled or reduced, never competitive information | 09, rendering approach |
| **UI** | Data-bound and readable; "update on relevant events, not by recreating nodes every frame" | 09, rendering approach; 08 section 3 |
| **Audio** | Sound assets are prewarmed with their segment; headroom is reserved "for all four athletes, UI, audio and card effects" | 09, residency and budgets |

The paddock garage, the character-select stage and the podium are seen from fixed presentation cameras, not from
the race corridor. This plan sorts their parts into the same three tiers by distance (hero set, near scenery,
distant scenery), because 09 requires that "a fake backdrop must still match the pitch from all supported cameras,
including elevated branches, flyovers, starts and podium".

**No triangle, draw-call, material, texture-memory, light or particle number is set in this plan.** 09 requires
"measured scene-specific budgets ... from the stress prototype, not arbitrary universal limits". The numbers come
from `docs/PERFORMANCE_BUDGETS.md` (task `00-performance-baseline`) and are refined on the Phase 01 corridor. Every
asset task reads its budget there and measures against it.

### 1.6 The limit of scripted authoring

Hard-surface objects (track parts, trains, facades, gantries, props, boots) suit construction by script. Organic
forms (faces, hair, hands, cloth) and natural motion are much harder to build from numbers, and no worker can see
the result except through a rendered capture. This is the main quality risk of phases 07 and 09. The plan does not
lower any gate because of it:

- The checks of 13 section 3 apply unchanged, and the reviewer judges real captures.
- Each asset is built in small steps with a capture after each step, compared with its reference at the same
  aspect ratio (the map, section 4).
- If a final asset cannot be produced to the standard, 08 section 7 applies: "report that separately, retain
  playable placeholders as necessary and do not label those gates passed."

## 2. The four athletes and their power boots

| Field | Content |
|---|---|
| What it covers | Blaze (red `#EF4444`), Vex (purple `#A855F7`), Bolt (yellow `#FACC15`) and Echo (blue `#38BDF8`), with the attributes of the table in MASTER section 5. Each has an original outfit in style C (oversized jacket or hoodie, technical cargo trousers, gloves), distinct hair and headwear, an emblem, and a pair of power boots. Derived from the models: the portraits of the HUD rows and of the select thumbnails |
| The boots | One technology platform with "athlete-specific colourways and silhouettes" and equal physics: "visible mechanical soles, energy cores, articulated shock absorbers and coloured acceleration trails", "instantly recognisable from behind" (07). The sole core shows the FLOW charge (07, mechanic table) |
| 09 tier or budget class | **Tier A.** 09 lists racers in the playable corridor and asks to "reuse rig/animation resources for four racers". The four athletes share one skeleton, one body base and one set of materials; they differ in the meshes attached to it |
| Production approach | Blender Python scripts: a shared body base; per athlete a head, hair, headwear, jacket, trousers, gloves, accessories and boots as separate meshes on the shared armature; flat colours, vertex colours and small generated textures (emblems and trims drawn by script). Export to `.glb`. In the engine one shared cel-shading `ShaderMaterial` with soft shadows and a controlled rim light (MASTER sections 5 and 13: "smooth materials with subtle cel shading", "restrained cel shading"). Portraits are rendered from the finished models (section 1.3) |
| What the references fix | Colour, personality and listed attributes: MASTER section 5. The look: pages 1 and 4 and the scene files `15`, `16`, `17` (the map, section 2). The pages disagree in details of hair, headwear and emblems; the Phase 07 plan settles them inside the direction (the map, section 7). "Match the youthful athletic silhouettes in pages 1 and 4 without tracing copyrighted characters" (08 section 2) |
| Owning phase | **07.** Phases 01 and 02 use a temporary rig (08 section 7; MASTER 1A: "Temporary rigs are allowed for early gameplay validation only") |
| Captures the phase owes | A01 to A06 (the map, section 3.3), including the turnaround and rear-view comparison that 08 section 2 asks for "before final asset signoff" |
| Provenance and licence | Original. One row per model file, texture and rendered portrait, with the generator script, before first use. No part of a reference image is used on a model |
| Blocked or external | Nothing is blocked. The risk is quality (section 1.6): 13 section 3 demands "distinct hair/outfit/colour/emblem", "skinning and deformation" and "no style drift or identical recoloured clones" |
| Not part of this slice | Boot customisation and module meshes on the boots are parked by 09 ("Foundation-first scope") and MASTER section 17. A selected module shows as an effect cue only (section 7) |

## 3. Rig and animation set

| Field | Content |
|---|---|
| What it covers | One shared humanoid rig for the four athletes, and the animation set |
| Shared clips | MASTER section 5: "idle, run, sprint, lane changes, jump, falling, landing, slide, Powerstep lean/skid, trick, grind, stumble, crash/recover, selection, victory and defeat". 07 adds what the motion must show: "ground contact, anticipation, acceleration, skid, jump, magnetic grind and impact" |
| Clips per athlete | "Unique idles, gestures and victory poses" (MASTER section 5) and the "signature character poses" of the podium (MASTER section 11) |
| Presentation clips | Boot preparation and boot service in the paddock (08 section 4, Paddock; 07, main menu); the crouched start position (08 section 4, Start grid; shown on page 5); the selection gesture (08 section 4, Character select); the short personality animation of the intro (07); the "playful reactions" of the results (MASTER section 11) |
| 09 tier or budget class | **Tier A**, shared resources: one skeleton and one animation library for all four, small per-athlete additions |
| Production approach | The armature, the skin weights and every keyframe are written by a Blender Python script (poses as bone rotations at named frames) and exported inside the `.glb`. The run-time load of such a file is proven (`glb_probe.json`); the editor import into an `AnimationLibrary` is not (KI-014). In the engine: `AnimationTree` for states and blends, `BoneAttachment3D` for attached parts, and small procedural adjustments where they are cheaper than more clips. Gameplay motion never depends on animation timing: the simulation is tick-based and the animation follows it |
| Owning phase | **07.** Phases 01 and 02 use a temporary rig with placeholder run, jump and slide |
| Captures the phase owes | A04 (action poses) and the sampled sequences V01 (13 section 3, Motion: "cadence, blending, launches, landing") |
| Provenance and licence | Original keyframes. One row per exported file with its script |
| Blocked or external | Motion capture, animation libraries and downloaded animation packs cannot be obtained (no downloads). Fallback: every clip is keyed by script. Quality risk as in section 1.6 |

## 4. Environment: tiers A, B and C for each Metro Madness district

Metro Madness is "one coherent map with shared assets" (MASTER section 8), so the environment is **one kit used by
seven districts**, not seven sets.

### 4.1 The shared kit

| Kit | Tier | Content | Technique (09) and engine classes |
|---|---|---|---|
| Track kit | A | Lane surfaces, kerbs and lane lines, rails and sleepers, ramps, train roofs that can be run on, grind rails, route edges (railings, track borders), collision proxies | Real meshes with "efficient authored collision proxies". Repeated sleepers and railside parts in "spatially chunked" `MultiMesh` groups, one group per segment and not one for the city, because "individual instances are not independently culled in a MultiMesh" |
| Facade kit | B | Shallow building fronts and low shells in the pink, purple, peach and cyan palette of 08 section 2, balconies, awnings, rail supports, overhead bridges, stands | "Modular facade kits with texture atlases, trim sheets, baked normal/AO/detail maps, shared materials and few surfaces"; vertex colours and emissive textures for windows and signs "rather than individual dynamic lights"; mesh LOD from the importer and authored visibility ranges (`GeometryInstance3D.visibility_range_begin`, `visibility_range_end`, `visibility_range_fade_mode`) |
| Skyline and sky | C | Tower silhouettes in at least two depth layers, far blocks, distant trains and roads, sky and clouds | "Layered low-poly silhouettes, painted panoramas/skybox, baked impostors or grouped textured cards"; impostor cards are rendered from the facade kit itself. The sky is a `Sky` with a sky `ShaderMaterial` or a `PanoramaSkyMaterial` (`Sky.sky_material`). Haze with `Environment.fog_enabled` gives the "bounded camera far ranges with intentional atmospheric haze" |
| Lighting | – | Warm daylight (08 section 2) | One `DirectionalLight3D` with "a limited directional shadow budget near racers"; ambient occlusion baked into textures; `LightmapGI` only where it is validated for assembled segments ("validate lighting compatibility and seams"); "emissive signage need not illuminate the city"; `OccluderInstance3D` in tunnels and urban blocks only after measurement |

Whether a segment carries its own tier B dressing, and how tier C is attached to the course, is settled in the
Phase 08 plan from measurements on the Phase 01 corridor.

### 4.2 The seven districts

Segments are the templates of 03 (S01 to F02). "A roof or train that is accessible by any legal build belongs to
tier A" (09).

| District (MASTER section 8) | Segments (03) | Tier A: playable corridor | Tier B: near scenery | Tier C: distant scenery | Reference |
|---|---|---|---|---|---|
| **Central Station** (wide warm-up) | S01 to S04 | Wide five-lane platform with the start grid, barricades, low signs, the token lane | The start gantry with its physical red lights (the lamp state follows the authoritative countdown: 07; 08 section 4), spectator terraces behind barriers, floodlight towers, sponsor boards, a decorative train beside the grid | Skyline in two layers, far blossom trees, sky, the distant banner bridge | Page 5, `16_start_grid.png` |
| **Urban Railway** (moving trains, alternating blockers, train ramps) | U01 to U06 | Rails and sleepers, stationary trains and their roofs, oncoming trains, the train ramp, the S-curve, the viaduct split | Building fronts with awnings, overhead bridges with banners, crowd behind barriers, rail supports, flags, trees | Skyline, distant trains on viaducts | Pages 2, 6 and 8, `17_live_race.png`; `01_player_perspective.png` for branching only |
| **Market District** (awnings, low signs, deliveries and rooftops) | M01 to M04 | Awnings and low signs to slide under, the delivery lane with crates and the timed vehicle, the rooftop ramp, the narrow alley | Stalls, shop fronts, signs, hanging banners, street art | Skyline | **No pitch picture shows it.** It is built from MASTER section 8 and 03 in the palette of pages 5 to 8. `03_daylight_railway.png` is limited to lighting by `REFERENCES.md` |
| **Rooftop Express** (optional high route with gaps and rails) | R01 to R04 | Roofs, gaps, grind rails, the rail transfer, the drop and landing zone | Rooftop gardens, rooftop spectators, roof equipment, the upper parts of neighbouring fronts | The skyline as seen from above. This is the hardest view for flat cards, so capture E02 checks it | Page 8 (ROOFTOP EXPRESS, the elevated picture); page 7 (RAIL GRIND) |
| **Industrial Junction** (cargo, cranes, breakables and risk routes) | I01 to I05 | Moving cargo, breakable walls, crane gates, the conveyor, the narrow risk connector, containers that block | Cranes, container stacks, sheds, scaffolds of the construction zones (07) | Skyline, distant crane silhouettes | Page 8 (INDUSTRIAL JUNCTION); `01_player_perspective.png` for the breakable route only |
| **Neon Underground** (tunnel, low ceilings, illuminated warning cues) | N01 to N03 | Tunnel floor and walls as the route boundary, low ceilings, alternating trains, lit warning cues | Wall panels with emissive signs, lamps, pipes | The lit exits ("visible exits", 03). No skyline inside; occlusion culling is measured here (09) | `04_neon_environment_legacy.png` for the tunnel only; capture E03 |
| **Skyline Finale** (panoramic finish and last overtakes) | F01 and F02 | The last fork, the finish straight, the validated finish gate | The finish gantry, grandstands, sponsor flags, banners | The widest skyline view of the course: the "heavy crowd vistas" case of 09 (gate process, step 3) | Pages 8 and 12 |

### 4.3 Presentation sets

| Set | Tier use | Content | Reference | Phase |
|---|---|---|---|---|
| Paddock garage (main menu, lobby ready bay) | Hero set near the camera; the circuit outside is tier B and C fakery | Truss roof, hanging lamps, flight cases, benches, bottles; the open side toward the viaduct, the stands and the skyline; animated trains and crowd (MASTER section 5) | Page 3, `14_paddock.png` | 09, with kit parts from 08 |
| Character-select stage | Hero set | Four colour-lit platforms, slanted colour panels, a dark hall behind | Page 4, `15_athlete_selection.png` | 09 |
| Pit-module installation area (draft backdrop) | Hero set | The pit area of 03 and 07 | Page 9 shows the interface only | 08 (set), 09 (screen) |
| Podium | Hero set; city and crowd behind it are tier B and C | Lit blocks 1, 2 and 3, trophy, spotlights, crowd, "city crowd backdrop" (08 section 4) | Page 12 | 08 (set), 09 (ceremony) |

### 4.4 Summary for the category

| Field | Content |
|---|---|
| 09 tier or budget class | A, B and C as in the tables above |
| Production approach | Blender Python scripts for the kit meshes; textures baked with Cycles or computed by script; impostor cards and skyline panels rendered from the kit; shaders, materials, sky, fog and lighting as engine resources written as text |
| Owning phase | **08** for the production art. Greybox comes first: the corridor and the stress scene "with fake skyline and crowd tiers" in 01, the first 5 to 8 authored segments in 03, the generated circuit in 04 (05). The small practice course of the tutorial (MASTER section 14) reuses the kit in phase 10 |
| Captures the phase owes | E01 to E05, C04 and C08, each paired with a frame-time report of the same scene (08, "Performance-compatible art contract") |
| Provenance and licence | Original. One row per kit file, atlas and rendered card, with its script |
| Blocked or external | Texture libraries, photographs, scanned materials and environment maps cannot be downloaded. Fallback: baked and procedural textures in the stylised look, which is what 09 asks for ("inexpensive stylised shading") |
| Not part of this slice | No open-world systems, building interiors, simulated traffic or crowd agents (09, binding design decision). No second circuit (MASTER section 17) |

## 5. Hazards and trains

| Field | Content |
|---|---|
| What it covers | Static: "low barricades, crates, stationary trains, fences, containers, overhead signs, gaps". Dynamic: "scheduled oncoming/moving trains, gates, rotating bars, cargo, retracting/collapsing platforms". Interactive: "breakables, ramps, jump pads, boost pads, rail entrances, player-deployed hazards" (MASTER section 9). Pickups: tokens |
| Readability rules the art must follow | "Low barricade = jump or lane change; overhead gate = slide or switch; train front = clear lane with visible warning; broken track = jump/alternate path; rail transfer = visible jump cue" (03). "Obstacle silhouettes, signage and animation teach jump/slide/switch; colour is supplemental" (MASTER section 9). "No cosmetic clutter blocking obstacle visibility" (03) |
| What the references show | A red and white striped barrier, a blue ramp with cyan chevrons and yellow railings, a round gold token with a lightning bolt, and a purple train with lit windows (pages 2 and 6); a second train livery in blue and yellow (page 8) |
| 09 tier or budget class | **Tier A** for every hazard, ramp, rail and pickup. "Oncoming trains that can collide remain authoritative hazards." Decorative trains outside the track are **tier B or C** with "cheap local animation or shader movement" (09); 03: "separate cosmetic trains outside track" |
| Production approach | Blender Python scripts; these are hard-surface objects. One train kit (cab and car) serves hazard trains and decorative trains; liveries are material parameters, not new meshes. Collision proxies are simple shapes authored with the object. Gameplay motion is driven by the host race clock (03), not by an animation player; cosmetic motion is local |
| Owning phase | Greybox versions in **01** (basic obstacles), **03** (ramps, rails) and **04** (scheduled hazards). Final art in **08** |
| Captures the phase owes | C05, C08, E01 and E04, with hazards readable at the speed cap and with reduced effects (03, map acceptance) |
| Provenance and licence | Original. One row per model file with its script |
| Blocked or external | None |

## 6. Props, crowd and sponsor assets

| Field | Content |
|---|---|
| Props | Marshal barriers and stations, lamp posts, signals, planters, rooftop gardens, cherry-blossom trees and other foliage, street-art panels, flags, floodlight towers, broadcast drones (03, 07; MASTER section 8). Paddock props: flight cases, benches, bottles (page 3). Ceremony props: the trophy and the lit podium blocks (08 section 4, Podium). Screens in the venue are "pre-rendered or cheap animated graphic panels", not live cameras (09) |
| Crowd | "Grouped illustrated cards, baked animation, or simple instanced low-poly figures with shader-driven variation. A small number of close hero spectators may animate more fully when visible. No crowd physics, navigation, per-spectator AI or network messages" (09). Crowd audio suggests scale (section 10) |
| Sponsor assets | "Fictional sponsor banners" (MASTER section 8), "original league names, event logos, sponsors, graphics" (07), which "must enhance the circuit, not camouflage hazards" (07). The set is the basic league dressing: the league mark, the event mark of the Metro Madness Grand Prix and a small number of invented sponsor marks. The art's repeated F mark and its unreadable lettering are illustrative (the map, section 5, row 18) |
| 09 tier or budget class | **Tier B** near the track (stands, banners, foliage, props) and **tier C** in the distance (far crowds, far banners). Paddock and podium props are hero props of a presentation set (section 4.3) |
| Production approach | Props: Blender Python scripts. Foliage and repeated props: chunked `MultiMesh`. Crowd: a few low-poly figure meshes built by script and instanced per stand with `MultiMesh`; per-instance colour and animation phase through `use_colors` and `use_custom_data`; a vertex shader for the cheer motion; `visible_instance_count` scales the crowd with the quality preset; distant crowds are cards rendered from the same figures. Sponsor and league marks: original vector drawings (SVG text or script), collected into one banner atlas |
| Owning phase | **08**: "racing sponsor assets, crowd stands, signage, marshal barriers, pit/podium" (05). **09** for the paddock props and the ceremony. The Phase 01 stress scene has placeholder crowd tiers |
| Captures the phase owes | E01, E04, C01, C04 and C14 |
| Provenance and licence | Original. One row per model, atlas and mark. No real brand, team, athlete or announcer is reproduced (07) |
| Blocked or external | **Trademark clearance.** Whether an invented league, sponsor or commentator name collides with a real mark cannot be checked without a network. Status: unverified; the owner checks before any public release. Workers keep the names clearly invented |
| Not part of this slice | "Fictional team identities, sponsors and rivalries beyond the existing basic league set dressing" are parked in `10_FUTURE_BACKLOG.md` |

## 7. VFX

| Field | Content |
|---|---|
| What it covers | **Movement:** "shoe sparks and colour-coded trails" (MASTER section 10); "hand-drawn-style speed lines, sparks, impact bursts, dust, character trails and expressive failures" (MASTER section 13). **Powerstep:** sparks in three stages, blue, purple and gold (01), and a distinct mini-turbo on release (08 section 6). **FLOW and Overdrive:** the sole core fills; Overdrive brightens the boot trails in "gold plus athlete-colour" with a subtle FOV change (07; 08 section 6). **Grind:** lock-on, sparks, clean release (07). **Module cues:** short jet bursts (Double Jump, Air Dash), a rear jet streak (Rocket Slide), a brief translucent distortion (Ghost Runner), clear warning and activation effects for shields and attacks (07). **Venue and ceremony:** charged boots and ground glow at the start (08 section 4; page 5), token pickup, hazard warnings, confetti and flags (07; page 12), the card flip and the installation effect of the draft (MASTER section 11; 07) |
| Limits from the specification | "Illustrative speed and glow are not mandatory numerical or lighting specifications" (MASTER section 8). No "full-screen neon bloom" (MASTER 1B), no "motion blur masking hazards, constant bloom" (08 section 2), "no giant glow effects hiding track decisions" (07). An effects-reduction setting, reduced flashes and photosensitivity controls are required (MASTER sections 10 and 14; 08 section 6) |
| 09 tier or budget class | **Capped effects.** Dense particles and expensive transparency are "optional, profile before enabling" (09). Each effect has a fixed maximum and a reduced variant |
| Production approach | Engine only. `GPUParticles3D` with `ParticleProcessMaterial` (`amount_ratio` for the reduced setting, `trail_enabled` for particle trails) or `CPUParticles3D` where a measurement favours it; boot trails as `RibbonTrailMesh` or `TubeTrailMesh` or as a mesh built by script; shaders for speed lines, distortion and the sole core; small textures generated by script or `GradientTexture2D` and `NoiseTexture2D`; pooled instances for effects that repeat (09). Skill confirmations are UI callouts with the real value, not text inside an effect (the map, section 5, row 7) |
| Owning phase | **02** first skill feedback (05: "feedback"); **03** grind; **06** the cue of each implemented card, as a placeholder; **07** boot propulsion on the final athletes; **09** final effects and ceremony; **10** reduced-effects regression |
| Captures the phase owes | V01 and V02, C06, C07 and C14 |
| Provenance and licence | Original. Generated textures get rows; resources written as text are project code |
| Blocked or external | None |
| Not part of this slice | Module meshes that change the boots (section 2). A module is shown by its cue only: 09 parks "visual module meshes", and `10_FUTURE_BACKLOG.md` parks "visually changing equipment modules beyond core readable ability cues" |

## 8. UI theme, fonts and icons

### 8.1 Theme and components

| Field | Content |
|---|---|
| What it covers | One reusable `Theme` and custom `Control` components for every screen of 08 section 4 and the HUD of 08 section 5: angular and slanted dark panels, stripes, thin accents, the segmented FLOW meter, standings rows, cards, buttons and every state ("active selection, hover, focus, ready, locked, loading, error and disabled", 08 section 3) |
| Palette | The starting palette of 08 section 3. The four accent colours measured on the pitch pages are identical to it (the map, section 6.1) |
| 09 tier or budget class | **UI** |
| Production approach | `StyleBoxFlat` with `skew` for slanted panels; custom drawing for shapes a style box cannot make; containers and anchors on the 1920x1080 base of 08 section 3 (the base size is the open item KI-015 of the technical plan). No image of a reference is used as a panel or a background |
| Owning phase | **01 and 02**: HUD anchors and theme skeleton (08 section 7). **06**: a working draft screen with placeholders. **09**: the final interface. **10**: settings, tutorial prompts, regression |
| Captures the phase owes | C01 to C19 with the state variants of the map, section 3.4, at 1920x1080 and 1280x720, plus the ultrawide check |
| Provenance and licence | Original; text resources and scripts |

### 8.2 Fonts

| Point | Fact or plan | Source |
|---|---|---|
| What the specification asks | "Bold italic/condensed sports display type for headings and rank/speed, clean readable sans-serif for descriptions and settings. Choose licensed fonts, bundle attribution, ensure fallback characters." Font choices are "working defaults, not separately approved exact values". Typography "within the established style" is delegated | 08 sections 1 and 3; 13 section 1 |
| What the pitch uses | The page texts are set in Lato (heavy italic, heavy, bold, regular). The lettering inside the scene pictures is painted | The map, section 6.1 |
| What the repository has | **No font file.** A worker cannot download one, and the subset fonts embedded in the pitch PDF are never extracted: the references are not a source of assets | `docs/ASSET_LICENSES.md` section 1; KI-008; section 1.1 |
| What the engine provides | The built-in fallback font is **Open Sans SemiBold**: a static `FontFile`, weight 600, 1,009 characters, no variation axes. The default theme uses the same font. It has every character of the eleven sample strings of the probe (HUD and page texts with `×`, `·`, `•`, `–` and `’`, and a row of accented letters) | `font_probe.json`; `COMMANDS.md` section 5.4 |
| Its licence | The engine's copyright data lists "Open Sans font" under `OFL-1.1`. It is engine-bundled third-party content: it gets its row before the shipped interface relies on it, and its attribution goes into the credits | `docs/ASSET_LICENSES.md` section 3.2 (entry 39) and section 5, rule 6 |
| **Plan for body text** | Open Sans SemiBold is the "clean readable sans-serif" for descriptions, settings and captions | – |
| **Plan for display type** | (a) A `FontVariation` of the engine font with `variation_embolden` and a slant through `variation_transform` gives a heavy italic for all dynamic and translated text, so that fallback characters always exist. The probe shows that both settings are accepted and change the metrics; how the result looks is unverified until a capture shows it. (b) For the closed sets of large display characters (rank, speed and countdown digits, the wordmark) the project may draw its own glyphs as vector shapes and use them through an image font (`ResourceImporterImageFont`: `character_ranges`, `columns`, `rows`) or a `FontFile` filled by script (`set_texture_image`, `set_glyph_uv_rect`, `set_glyph_advance`). The Phase 01 and 09 plans choose between (a) and (b) from captures | 08 section 3; `font_probe.json` |
| **Blocked or external** | Lato, or any other licensed display font, as a file. The owner can supply font files together with their licence at any time; the theme then changes in one place. To this plan's knowledge Lato is published under the SIL Open Font License; that is unverified offline. D-020 allows "Godot-related downloads by interactive sessions only"; whether a font counts is not a worker's decision | KI-008; D-020 |
| What the reviewer judges | The display type on real captures against pages 2 to 6 and 9 to 12 (13 section 3, UI and HUD). This plan does not decide that verdict | 13 section 3 |
| Unverified | That an exported build draws the same built-in font. The first exported capture of interface text checks it | D-022 |

### 8.3 Icons, marks and portraits

| Asset | Production approach | Reference | Phase |
|---|---|---|---|
| League wordmark and F mark; event mark | Original vector drawing that follows the approved design: white heavy italic capitals, a slanted mark, the four-colour accent (08 section 4, Splash). Drawn anew, never cut from a page | Pages 1 and 3 | 09 (a simple version in the HUD shell earlier) |
| Athlete emblems | Vector shapes. The name plates of page 4 show a star, a crown, a lightning bolt and an X; the Phase 07 plan fixes them | Page 4 | 07 |
| Athlete portraits (HUD rows, thumbnails) | Rendered from the athlete models | Pages 4 and 6 | 07 |
| Menu and HUD icons (play, settings, quit, ready tick, stopwatch, module slot) | Vector shapes | Pages 3, 4 and 6 | 01 and 02 (skeleton), 09 |
| Module icons for the active slot | A vector glyph per implemented card, or a reduction of its card picture | Page 6 (08 section 5) | 06, 09 |
| Input prompts | Generic key caps and controller glyphs drawn by the project, generated from the current bindings (the map, section 5, row 20). No platform holder's artwork | Page 6 | 09, 10 |
| Commentator portraits of Jax and Nova | Rendered from original bust models built with the athlete pipeline; used in intro or results, not as large faces during a race (08 section 4, Broadcast) | Page 11 | 09 |
| Application icon | An original Fourward icon as a new file with a recorded decision; `icon.svg` stays byte-identical (KI-018) | – | 09 or 10 |
| Studio splash | **External.** MASTER section 4 starts the journey with a studio splash, but the pack names no studio and shows no studio mark. A worker does not invent the owner's studio identity. The Fourward splash of 08 section 4 is built | MASTER section 4 | Owner |

Budget class for all of these: **UI**. Provenance: original vector work and renders, each with a row; the engine
font as described in section 8.2.

## 9. Module card art

| Field | Content |
|---|---|
| What it covers | The picture of each module card: "original illustrated cards" (MASTER section 7), "premium illustrated module cards" (MASTER 1B), "large original art, rarity label, name, concise benefit" (08 section 4). The card data contract of 02 has an "icon/art" field |
| How many | One picture for each card that is implemented and tested: 12 to 15 in the first pool and at least 25 in the final slice (02; 05, phase 06). The 40 concepts of 02 are "a candidate pool, not a mandate"; no art is made for a card that is not implemented |
| What the reference shows | Page 9: four horizontal cards with an action picture of an athlete using the skill. Its pictures are the skill pictures of page 7, and its rarity labels are illustrative (the map, section 5, row 13). No text is baked into a picture (the map, section 5, row 7) |
| 09 tier or budget class | **UI.** The textures are needed on the draft screen only and are loaded before it opens (09 asks to prewarm textures before they become visible) |
| Production approach | Each picture is a render of an original 3D vignette: an athlete in the pose of the ability, its effect cue and a backdrop from the environment kit, rendered in the engine with the game's own shading (section 1.3) and stored as PNG. Abstract cards use a close view of the boots. The rarity trim, the label, the name and the text are drawn by the UI over the picture |
| Owning phase | **06**: placeholder pictures (a flat panel in the rarity colour with a vector icon) with the first cards. **09**: final pictures, once the athletes of 07 and the kit of 08 exist |
| Captures the phase owes | C09, C10 and C11 with focus, locked and timeout states |
| Provenance and licence | Original renders. One row per picture, naming the scene or script that produced it. Placeholder rows name phase 09 as the replacement |
| Blocked or external | Commissioned illustration and external image-generation services are not available. Fallback: the in-engine renders above. The reviewer judges them against page 9; if they do not reach the standard, 08 section 7 applies (placeholders stay, the gate is not labelled passed) |

## 10. Audio, music and commentary voices

### 10.1 Sound effects

| Field | Content |
|---|---|
| What it covers | "Menu/ready, jump, slide, trick, perfect dodge, skid tier, grind, landing, tokens, boost/Overdrive, train whoosh, collisions, cards and victory" (MASTER section 13); "distinct audio for perfect actions, rising pitch for combo tiers" (MASTER section 10); the countdown and GO; hazard warnings; the rarity sound of the draft (MASTER section 11); crowd audio that suggests scale (09; 08 section 4, Start grid) |
| Budget class | **Audio** |
| Production approach | Synthesis by script: oscillators, noise, envelopes and filters computed sample by sample and saved as WAV (section 1.3). Variation without more files through `AudioStreamRandomizer` (`random_pitch`, `random_volume_offset_db`); voice limits through `AudioStreamPlayer.max_polyphony`. A crowd bed is synthesised from filtered noise with swells |
| Owning phase | **02**: the first cues of skill feedback. Later phases add the cues of their features. **10**: the final audio pass (05) |
| Provenance and licence | Original. One row per file with its script |
| Blocked or external | Recordings of real crowds, trains or foley, and sound libraries. Fallback: synthesis |

### 10.2 Music

| Field | Content |
|---|---|
| What it covers | "Energetic electronic, drum and bass, funky urban rhythms and anime action influences"; cues that "may" be dynamic for countdown, final stretch, boosts, legendary actions, results and victory; lively menu music; podium music (MASTER sections 5, 11 and 13). "Music does not dictate required input timing" |
| Budget class | **Audio** |
| Production approach | Original pieces written as note and pattern data and rendered to audio by a script synthesiser; stored as Ogg Vorbis (ffmpeg, encoder `libvorbis`). Transitions between cues through `AudioStreamInteractive` or layered players |
| Owning phase | **10** (05: "Audio, music") |
| Provenance and licence | "Licensed/original music and sounds only. Maintain attribution" (MASTER section 13). Original; one row per track with its script |
| Blocked or external | **Licensed music** (KI-008). Fallback: the original pieces above |
| Not part of this slice | "More elaborate adaptive sound layers ... beyond existing audio specification" are parked in `10_FUTURE_BACKLOG.md` |

### 10.3 Buses

Separate buses for master, music, SFX, character voice, interface and commentary (MASTER section 14; 07), as an
`AudioBusLayout` or through `AudioServer` (`add_bus`, `set_bus_volume_db`, `set_bus_mute`). Commentary ducks the
music lightly and never the hazard sounds (07); `AudioEffectCompressor` has a `sidechain` member for this.

### 10.4 Commentary voices and character reactions

| Point | Fact or plan | Source |
|---|---|---|
| What the specification asks | Two original commentators, Jax and Nova (working names), with "distinct voices and delivery"; "original/licensed performances"; "No live LLM/TTS dependence"; captions with the exact line and a speaker label; an initial goal of 40 to 60 short clips, "not a hard blocker for core race prototype" | 07, Commentators; MASTER 1A and section 13 |
| **Blocked or external** | **Recorded voices.** A worker can record nothing, may use no paid or external service, and live voice generation is excluded. The final voice library is therefore blocked (KI-008) | KI-008 |
| The fallback the specification allows | "Start with text captions and local placeholder clips if assets unavailable"; "If audio missing, optionally render subtitle without claiming voice playback"; the final checklist requires a "missing audio fallback"; the broadcast acceptance asks to "report audio assets actually available" | 07; 05 |
| **Plan** | The commentary system is built on captions with speaker labels and works with no audio file at all. It is never reported as having recorded voices | – |
| Placeholder clips | The installed ffmpeg build contains the offline speech filter `flite` with five voices (`awb`, `kal`, `kal16`, `rms`, `slt`). It could produce labelled "local placeholder clips" without any network. Two things stand in the way and neither is decided here: the licence of those voices is **unverified** offline and must be recorded before any clip is used; and 07 allows a final library "generated offline using approved licensed tools", so whether this tool is approved for more than placeholders is the owner's decision. Until both are settled the slice ships captions only | `COMMANDS.md` section 5.1; 07 |
| Character reactions | "Distinct short original character reactions where available" (MASTER section 13). Voiced reactions are blocked like the commentary. "Where available" permits their absence; non-verbal synthesised cues may stand in | MASTER section 13 |
| Owning phase | **09**: the event-based announcer with captions and volume. Event hooks are added in the racing and network phases (MASTER section 13) | 05 |
| Provenance and licence | Caption texts are original (07: "All example lines are provisional originals"). Any voice file needs an explicit licence record (07: "Package voice files with attribution and explicit licence records") | 07 |

### 10.5 What nobody in the mission can check

No worker and no reviewer can listen. Automated checks cover what can be measured: that a file exists and plays,
its length, peak level, clipping, loop points, the bus routing and that hazard sounds are not masked. How the audio
sounds to a person is **unverified** until the owner listens (it belongs with the human playtests of KI-007).

## 11. Blocked and external items, with the permitted fallback

Status values: **BLOCKED** cannot be produced or obtained inside the mission's permissions; **EXTERNAL** needs the
owner; **UNVERIFIED** is unproven and nothing is built on it as if it were known.

| # | Item | Status | Why | Fallback the specification allows | What unblocks it |
|---:|---|---|---|---|---|
| 1 | Licensed fonts (Lato as on the pitch pages, or another display font) | BLOCKED | No downloads or purchases (KI-008) | The engine's Open Sans SemiBold with `FontVariation`, and display glyphs drawn by the project (section 8.2). 08 section 1 calls font choices working defaults; 13 section 1 delegates typography within the style | The owner supplies the files and their licence |
| 2 | Licensed music | BLOCKED | KI-008 | Original music synthesised by script (MASTER section 13: "Licensed/original music") | The owner supplies tracks and licence |
| 3 | Recorded commentary voices | BLOCKED | No recording, no paid or external service, no live generation (KI-008; MASTER 1A) | Captions with speaker labels and the missing-audio fallback; optional local placeholder clips (07) | The owner supplies recordings, or approves an offline tool and its licence |
| 4 | Recorded character reactions | BLOCKED | As item 3 | Absence ("where available", MASTER section 13) or non-verbal synthesised cues | As item 3 |
| 5 | Recorded sound effects and sound libraries | BLOCKED | No recording, no downloads | Synthesis by script (section 10.1) | The owner supplies files and licence |
| 6 | Third-party models, texture libraries, environment maps, motion capture, animation packs | BLOCKED | No downloads or purchases. MASTER section 13 also says "avoid generic asset-pack aesthetics" | Everything is authored by script (sections 2 to 6) | The owner supplies assets and licence |
| 7 | External generation services for images, models, voices or music | BLOCKED | No external services; no live external generation (`docs/ASSET_LICENSES.md` section 5) | In-engine renders and scripted authoring | Not planned |
| 8 | Hand work in an interactive editor (sculpting, painting, manual keyframing) | BLOCKED | A worker runs wrapper commands only | Scripted authoring with step-by-step captures (section 1.6). If the standard is not reached: placeholders stay and the gate is not labelled passed (08 section 7) | A person does the work after the mission |
| 9 | Studio identity for the studio splash | EXTERNAL | The pack names no studio (MASTER section 4 only lists the step) | The Fourward splash of 08 section 4 is built; no studio mark is invented | The owner supplies name and mark |
| 10 | Trademark clearance of invented names (league dressing, sponsors, commentators) | UNVERIFIED | No network | Clearly invented names; the final check is the owner's | The owner checks before a public release |
| 11 | Licence of the `flite` voices in the installed ffmpeg build | UNVERIFIED | It cannot be looked up offline | No clip is used until the licence is recorded; captions only (section 10.4) | The owner or a session with network access records it |
| 12 | How audio sounds; how motion feels | UNVERIFIED | No listener and no player (KI-007) | Measurable checks only (section 10.5) | The owner's playtests |
| 13 | Editor import of `.glb` files (settings, LOD, materials, animation libraries) | VERIFIED for a skinned, animated `.glb` (task `01-placeholder-racer-rig`, section 1.2) | The import gives a usable skeleton, skinned mesh, materials and nine clips; LOD generation, shadow meshes and extracted materials are still unexercised | None needed | Closed by `01-placeholder-racer-rig` (KI-014) |
| 14 | Files above 25 MB | BLOCKED by the supervisor | KI-020 | Smaller atlases, Ogg Vorbis for long audio, short sequences | Owner decisions O-1 to O-3 of the audit |
| 15 | In-engine renders when the desktop is locked | EXTERNAL | A rendered run needs a window (KI-022). Portraits, card pictures and impostor cards are in-engine renders | The task reports a hardware blocker; a headless run renders nothing. Blender renders in background mode do not need the desktop (`blender_probe.json`) | The owner keeps the session unlocked |

## 12. Assets by phase

| Phase | Assets made in the phase | Final or temporary |
|---|---|---|
| 00 | None. The benchmark corridor of task `00-benchmark-harness` is engineering greybox, not production art | – |
| 01 | Greybox corridor; one placeholder racer on a temporary rig; the HUD shell with the theme skeleton; the stress scene with placeholder skyline and crowd tiers | Temporary |
| 02 | First skill feedback: spark stages, boost and Overdrive trails, FLOW panel states; first sound cues | Temporary look, real behaviour |
| 03 | Greybox ramps, rails, branches; the first 5 to 8 segments | Temporary |
| 04 | Greybox hazards with schedules; further segment templates | Temporary |
| 05 | No new art (lobby and network screens use the skeleton) | – |
| 06 | Placeholder card pictures and module icons; the working draft screen; a cue for each implemented card | Temporary |
| 07 | The four athletes, their boots, the rig and the animation set; emblems and portraits | **Final** |
| 08 | The environment kit, the seven districts, hazards and trains, crowd, props, sponsor assets, the pit area and the podium set | **Final** |
| 09 | The final interface; the paddock garage and the select stage; broadcast graphics and commentator portraits; final card pictures; final effects and the ceremony; commentary captions | **Final** |
| 10 | The final audio and music pass; reduced-effects variants; tutorial prompts; the application icon; the credits generated from the licence register | **Final** |

Temporary assets are valid for mechanics gates only and never count as final evidence (08 section 7; 13 section 3).

## 13. Stress-scene composition estimate

**This is an estimate read by eye from concept art. It is not a measurement, not a budget and not a specification.**
It records what the approved pictures show at once, so that task `00-benchmark-harness` can base its density
presets on the approved look. Real budgets are measured (section 1.5).

How to read it:

- Every number was read from the pitch page named in its row. Pages 2 and 6 show the same live-race picture, whose
  extracted scene is `17_live_race.png`; page 6 shows it larger and is cited. Page 5 shows the start-grid picture,
  whose extracted scene is `16_start_grid.png`.
- The pictures are small and painted. Small things are given as ranges, and a different viewer may count
  differently (`images_inspected.md`, section 6).
- The numbers are per view. The pictures give no scale in metres; how a count per view becomes a count along a
  corridor is for the harness task to decide and to record.
- Values that come from the specifications and not from a page (lane count, speeds, view distance) are left out
  here; they are in MASTER section 6, 01, 03 and 09.

### 13.1 Live race from the rear camera (page 6; the same picture is on page 2)

| Element | Visible at once | Read from |
|---|---|---|
| Racers | 4: the local athlete and 3 rivals at different distances | Page 6 |
| Lanes that can be told apart | 4 to 5 | Page 6 |
| Obstacles and pickups on the track | 1 striped barrier, 1 ramp with railings, 1 token | Page 6 |
| Trains | 1 beside the track, with 2 to 3 cars in view | Page 6 |
| Overhead bridges and gantries | 1 bridge across the track with 1 large banner and 1 smaller panel; 1 smaller banner bridge farther on | Page 6 |
| Banner and flag surfaces in all | About 4 to 6, of which 1 is a flag on a pole | Page 6 |
| Building fronts (facade modules) per side | About 6 to 8 before the fronts merge into the skyline; about 3 to 5 of them stand nearer than the first bridge | Page 6 |
| Crowd | 2 groups: behind the barrier at the right, and on the bridge. About 15 to 25 spectators in all | Page 6 |
| Skyline | 2 depth layers with about 10 to 12 towers | Page 6 |
| Tree crowns (blossom and green) | About 8 to 10 | Page 6 |
| Effects | 4 pairs of glowing boots, each with a trail; streaks along the ground in the lower half of the picture; 1 glowing token | Page 6 |
| HUD | 4 panel groups, one in each corner | Page 6 |

### 13.2 Start grid from the low presentation camera (page 5)

| Element | Visible at once | Read from |
|---|---|---|
| Racers | 4, crouched on the line | Page 5 |
| Lanes drawn | 4 | Page 5 |
| Gantries | 2: the start gantry with 1 banner and 5 lit lamps; 1 smaller banner bridge in the distance | Page 5 |
| Floodlight towers | 2 | Page 5 |
| Trains | 1 beside the track, with 2 to 3 cars in view | Page 5 |
| Crowd stands | 3 groups: a terrace at the left, a raised platform at the left, a terrace above the train at the right. About 40 to 70 spectators in all | Page 5 |
| Banners and boards | About 6 to 8: the start banner, boards along the left barrier, 1 large banner at the right edge, 1 flag, the distant banner | Page 5 |
| Building fronts (facade modules) per side | About 3 to 5 behind the stands | Page 5 |
| Skyline | 2 depth layers with about 10 to 14 towers | Page 5 |
| Blossom trees | About 4 to 6 | Page 5 |
| Effects | 4 glow strips on the ground, 4 pairs of glowing boots, 5 lit lamps | Page 5 |

### 13.3 Heavier moments on other pages

| Moment | Visible at once | Read from |
|---|---|---|
| A dodge between trains (PERFECT DODGE panel) | 2 trains at once, 1 at each side of the athlete | Page 7 |
| A Powerstep (POWERSTEP panel) | Sparks and streaks from 1 boot, filling about half of the small picture | Page 7 |
| The elevated view of the routes (not the rear camera) | 3 trains; balconies on about 3 levels with about 80 to 120 spectators; 1 curved bridge; 1 large flag and 1 board; 1 balloon in the sky | Page 8 |

### 13.4 The estimate by harness layer

The layers are those of `docs/plans/PHASE_00.md` section 7.4. The proposed `representative` composition is the
upper end of each range of page 6, because the live race is the view the game shows most.

| Layer | Proposed `representative` composition | Read from | Heavier cases in the art |
|---|---|---|---|
| `track` | 5 lanes; 1 barrier, 1 ramp and 1 token in view | Page 6 | – |
| `facades` | 8 building fronts per side; 2 overhead structures; 6 banner or flag surfaces; 10 tree crowns | Page 6 | 2 gantries, 2 floodlight towers and 8 banners or boards at the start (page 5) |
| `crowd` | 25 spectators in 2 groups | Page 6 | 70 in 3 groups at the start (page 5); 120 on balconies in the elevated view (page 8) |
| `skyline` | 12 towers in 2 depth layers | Page 6 | 14 towers (page 5) |
| `train` | 1 train of 3 cars | Page 6 | 2 trains at once (page 7); 3 trains (page 8) |
| `racers` | 4 | Page 6 | – |
| `fx` | 4 boot trails, ground streaks, 1 token glow | Page 6 | Sparks from a boot (page 7); 4 ground glow strips and 5 lamps (page 5) |

Reading the crowd row as multiples of the representative value: about 3 times it reaches the start grid (25 against
70, pages 6 and 5), and about 5 times it reaches the elevated view (25 against 120, pages 6 and 8). The harness
task chooses its own density steps; these two ratios only show where the art itself is denser than the live race.

Not seen on pages 5 and 6, although the specification asks for them elsewhere: broadcast drones, rooftop
spectators and screens in the venue. The estimate therefore undercounts a finished district, and it stays an
estimate from concept art.
