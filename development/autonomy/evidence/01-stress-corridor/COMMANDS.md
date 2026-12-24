# 01-stress-corridor: commands and their real output

Every command of the task, in the order it was run, from the repository root. Output is copied from the tool
result; where repetitive lines are left out this is said in the text.

## Session 1 (2026-12-25)

### 1.1 Offline API reference

Command: `tools/dev/godot_docs` — exit status 0.

Output (first lines and last lines; the 30 lines `Loading docs from: .godot/engine_docs/<module>/doc_classes`
and the 31 lines `Erasing old docs at: ...` in between are left out here):

```
Godot Engine v4.8.stable.steam.6b1d9928d - https://godotengine.org

Loading docs...
Loading docs from: .godot/engine_docs/modules/gdscript/doc_classes
...
Loading classes from: .godot/engine_docs/doc/classes
Merging docs...
Erasing old docs at: .godot/engine_docs/modules/gdscript/doc_classes
...
Erasing old docs at: .godot/engine_docs/doc/classes
Generating new docs...
Deleting docs cache...
```

API lookups made in `.godot/engine_docs/doc/classes` for the memory experiment of KI-027 (no experiment run
yet): `OS.get_memory_info`, `OS.get_static_memory_usage`, `OS.get_static_memory_peak_usage`,
`RenderingDevice.get_memory_usage` with `MEMORY_TEXTURES` (0), `MEMORY_BUFFERS` (1), `MEMORY_TOTAL` (2),
`TextureStreaming.get_memory_budget_bytes_used`, and the `Performance.Monitor` list (0 to 59; memory monitors
`MEMORY_STATIC` 4, `MEMORY_STATIC_MAX` 5, `MEMORY_MESSAGE_BUFFER_MAX` 6, `RENDER_VIDEO_MEM_USED` 14,
`RENDER_TEXTURE_MEM_USED` 15, `RENDER_BUFFER_MEM_USED` 16, `RENDER_STREAMING_TEXTURE_MEM_USED` 59). No method
named like a process-memory query exists in the reference.

### 1.2 Baseline import (before any change of this task)

Command: `tools/dev/import` — exit status 0. Output:

```
Godot Engine v4.8.stable.steam.6b1d9928d - https://godotengine.org

[   0% ] first_scan_filesystem | Started Project initialization (5 steps)
[   0% ] first_scan_filesystem | Scanning file structure...
[  16% ] first_scan_filesystem | Loading global class names...
[  33% ] first_scan_filesystem | Verifying GDExtensions...
[  50% ] first_scan_filesystem | Creating autoload scripts...
[  66% ] first_scan_filesystem | Initializing plugins...
[  83% ] first_scan_filesystem | Starting file scan...
[ DONE ] first_scan_filesystem

[   0% ] loading_editor_layout | Started Loading editor (5 steps)
[   0% ] loading_editor_layout | Loading editor layout...
[  16% ] loading_editor_layout | Loading docks...
[  33% ] loading_editor_layout | Reopening scenes...
[  50% ] loading_editor_layout | Loading central editor layout...
[  66% ] loading_editor_layout | Loading plugin window layout...
[  83% ] loading_editor_layout | Editor layout ready.
[ DONE ] loading_editor_layout
```

(The terminal colour codes of the original output are left out.) No `SCRIPT ERROR:` or `Parse Error:` line.

`tools/dev/run_tests` was **not run** in session 1.
