class_name BenchMemoryProbe
extends RefCounted
## The memory experiment of KI-027 (docs/KNOWN_ISSUES.md; docs/BENCHMARKING.md section 16.6):
## every memory figure that the engine API of this build offers, read at the end of a run and
## stored in `memory.process_probe` of the result, each with what it measures. No external
## process is started. An exported release build reports 0 for the figures of the engine
## allocator (`OS.get_static_memory_usage`, `Performance.MEMORY_STATIC`); the result says
## whether any figure of the memory of this process was non-zero (`process_memory_source`).

## The figures that measure the memory of this process (the engine allocator), in the order in
## which a source is chosen.
const PROCESS_FIGURES: PackedStringArray = [
	"os_static_memory_usage", "performance_memory_static",
]


static func collect() -> Dictionary:
	var info: Dictionary = OS.get_memory_info()
	var figures: Dictionary = {
		"os_static_memory_usage": OS.get_static_memory_usage(),
		"os_static_memory_peak_usage": OS.get_static_memory_peak_usage(),
		"performance_memory_static": roundi(Performance.get_monitor(Performance.MEMORY_STATIC)),
		"performance_memory_static_max": roundi(
				Performance.get_monitor(Performance.MEMORY_STATIC_MAX)),
		"performance_message_buffer_max": roundi(
				Performance.get_monitor(Performance.MEMORY_MESSAGE_BUFFER_MAX)),
		"os_memory_info": info,
		"rendering_video_mem_used": RenderingServer.get_rendering_info(
				RenderingServer.RENDERING_INFO_VIDEO_MEM_USED),
		"rendering_device_memory_total": null,
	}
	var device: RenderingDevice = RenderingServer.get_rendering_device()
	if device != null:
		figures["rendering_device_memory_total"] = device.get_memory_usage(
				RenderingDevice.MEMORY_TOTAL)
	var source: Variant = null
	for figure: String in PROCESS_FIGURES:
		if int(figures[figure]) > 0:
			source = figure
			break
	return {
		"figures": figures,
		"meaning": {
			"os_static_memory_usage": "engine allocator of this process (0 in a release build)",
			"os_static_memory_peak_usage": "peak of the engine allocator (0 in a release build)",
			"performance_memory_static": "monitor of the engine allocator (0 in a release build)",
			"performance_memory_static_max": "peak monitor of the engine allocator",
			"performance_message_buffer_max": "largest message queue buffer, not a total",
			"os_memory_info": "the whole system (physical, free, available) and the stack size"
					+ " of the thread; not the memory of this process",
			"rendering_video_mem_used": "video memory that the renderer counts; not RAM",
			"rendering_device_memory_total": "memory that the rendering device allocated (GPU"
					+ " memory on this driver); not RAM",
		},
		"process_memory_source": source,
		"is_debug_build": OS.is_debug_build(),
	}
