extends SceneTree
## Evidence tool of task 02-phase02-performance-fix1-1 (session 2). Copies the tools and templates of
## the first campaign (development/autonomy/evidence/02-phase02-performance) byte for byte into this
## folder, where they are adapted to the repair campaign; the originals stay as they are, so that
## the first campaign's `tables.md` can still be regenerated from them. Prints the SHA-256 of each
## source and copy. It reads and writes inside this repository only.
##   tools/dev/godot --headless -s res://development/autonomy/evidence/02-phase02-performance-fix1-1/copy_first_campaign_tools.gd

const SOURCE: String = "res://development/autonomy/evidence/02-phase02-performance"
const TARGET: String = "res://development/autonomy/evidence/02-phase02-performance-fix1-1"
## [file of the first campaign, name of the copy].
const FILES: Array[Array] = [
	["check_runs.gd", "check_runs.gd"],
	["compose_docs.gd", "compose_docs.gd"],
	["entry3_template.md", "entry3_template.md"],
	["budgets9_template.md", "budgets9_template.md"],
]


func _initialize() -> void:
	var failed: int = 0
	for pair: Array in FILES:
		var source: String = SOURCE.path_join(str(pair[0]))
		var target: String = TARGET.path_join(str(pair[1]))
		if FileAccess.file_exists(target):
			print("COPY_SKIPPED %s exists (never overwritten)" % target)
			failed += 1
			continue
		var bytes: PackedByteArray = FileAccess.get_file_as_bytes(source)
		var out: FileAccess = FileAccess.open(target, FileAccess.WRITE)
		if bytes.is_empty() or out == null:
			print("COPY_FAILED %s" % source)
			failed += 1
			continue
		out.store_buffer(bytes)
		out.close()
		var same: bool = FileAccess.get_sha256(source) == FileAccess.get_sha256(target)
		print("COPIED %s -> %s bytes=%d sha256=%s sha256_equal=%s" % [source, target, bytes.size(),
				FileAccess.get_sha256(source).left(16), str(same)])
		failed += 0 if same else 1
	print("COPY_FIRST_CAMPAIGN_TOOLS files=%d failed=%d" % [FILES.size(), failed])
	quit(0 if failed == 0 else 1)
