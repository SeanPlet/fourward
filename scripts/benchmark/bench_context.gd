class_name BenchContext
extends RefCounted
## The hardware, engine and display part of the context record of a result
## (docs/BENCHMARKING.md section 4). It holds no personal data: no path, no user or machine
## name, no unique id, no environment variable.

const HEADLESS_DISPLAY: String = "headless"
const VSYNC_NAMES: PackedStringArray = ["disabled", "enabled", "adaptive", "mailbox"]
const WINDOW_MODE_NAMES: PackedStringArray = [
	"windowed", "minimized", "maximized", "fullscreen", "exclusive_fullscreen",
]


## True in a run started with `--headless`: such a run draws nothing. The rendering driver and
## method that the engine reports do not show it (docs/plans/PHASE_00.md section 2.4).
static func is_headless() -> bool:
	return DisplayServer.get_name() == HEADLESS_DISPLAY


static func vsync_name(mode: int) -> String:
	return VSYNC_NAMES[mode] if mode >= 0 and mode < VSYNC_NAMES.size() else str(mode)


## What the engine reports about the machine, itself and the window of `root`.
static func collect(root: Window) -> Dictionary:
	var version: Dictionary = Engine.get_version_info()
	var memory: Dictionary = OS.get_memory_info()
	var driver: PackedStringArray = OS.get_video_adapter_driver_info()
	var screen: int = DisplayServer.window_get_current_screen()
	var window_size: Vector2i = DisplayServer.window_get_size()
	var screen_size: Vector2i = DisplayServer.screen_get_size(screen)
	var window_mode: int = DisplayServer.window_get_mode()
	var mode_known: bool = window_mode >= 0 and window_mode < WINDOW_MODE_NAMES.size()
	return {
		"cpu_name": OS.get_processor_name(),
		"cpu_logical_cores": OS.get_processor_count(),
		"ram_bytes": int(memory.get("physical", -1)),
		"os_name": OS.get_name(),
		"os_version": OS.get_version(),
		"gpu_name": RenderingServer.get_video_adapter_name(),
		"gpu_vendor": RenderingServer.get_video_adapter_vendor(),
		"gpu_api_version": RenderingServer.get_video_adapter_api_version(),
		"gpu_driver_name": driver[0] if driver.size() > 0 else "",
		"gpu_driver_version": driver[1] if driver.size() > 1 else "",
		"engine_version": str(version.get("string", "")),
		"engine_build_type": "debug" if OS.is_debug_build() else "release",
		"is_debug_build": OS.is_debug_build(),
		"is_editor_build": OS.has_feature("editor"),
		"rendering_method": RenderingServer.get_current_rendering_method(),
		"rendering_driver": RenderingServer.get_current_rendering_driver_name(),
		"display_server": DisplayServer.get_name(),
		"window_size": [window_size.x, window_size.y],
		"window_mode": WINDOW_MODE_NAMES[window_mode] if mode_known else str(window_mode),
		"root_viewport_size": [root.size.x, root.size.y],
		"screen_size": [screen_size.x, screen_size.y],
		"screen_refresh_hz": snappedf(DisplayServer.screen_get_refresh_rate(screen), 0.01),
		"vsync_mode": vsync_name(DisplayServer.window_get_vsync_mode()),
		"max_fps": Engine.max_fps,
		"physics_ticks_per_second": Engine.physics_ticks_per_second,
	}
