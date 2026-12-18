# tools/dev

Approved command wrappers. Autonomous workers may run only these (plus read-only git and a few
file utilities) via Bash; each wrapper `cd`s to the repository root and calls a pinned binary.
They are protected: the supervisor restores any worker edit to this folder, and changing them
after arming requires the owner to re-arm.

| Wrapper | Purpose |
|---|---|
| `tools/dev/godot ...` | Pinned Godot 4.8 editor binary with `--path .`. This is a private copy at `%LOCALAPPDATA%\FourwardAutonomy\engine\` of the owner's Steam build, so Steam updates never change it (D-024) |
| `tools/dev/import` | Headless resource import |
| `tools/dev/run_tests` | Headless `res://tests/run_all.gd` |
| `tools/dev/capture res://...` | Rendered run (D3D12) for screenshots/benchmarks |
| `tools/dev/godot_docs` | Engine API XML for the pinned build into `.godot/engine_docs` |
| `tools/dev/export release "<preset>" <name>` (or `debug`) | Export with the installed official 4.8.stable templates to `builds/<name>/<name>.exe` (git-ignored) |
| `tools/dev/run_build builds/<name>/<name>.exe [args]` | Run an exported build (exported-build benchmarks, 05/09/13); only `builds/*.exe` |
| `tools/dev/blender ...` | Headless Blender 5.3 (`--background --factory-startup`) |
| `tools/dev/ffmpeg ...`, `tools/dev/ffprobe ...` | Evidence video/contact sheets |
