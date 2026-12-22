extends SceneTree
## Reviewer probe of REV-00-technical-plan (session 2). Not game code. Read-only: it prints and writes nothing.
## Run: tools/dev/godot --headless -s res://development/autonomy/evidence/REV-00-technical-plan/rev_snapshot_probe.gd
##
## It computes the git blob id (SHA-1 of "blob <size>\0<bytes>") of every file under review in the working tree
## and compares it with the id that `git ls-tree -r -l d72f2bc81cb2ae13f6dfcaa68b9ecc5dd41d4461` printed for the
## same path. Equal ids mean: the working file is byte-identical to the reviewed snapshot.
## It reads nothing outside res://.

const EXPECTED: Dictionary = {
	"docs/TECHNICAL_PLAN.md": "3bf02b71c6c8c1141294774e2adabe2b99abd1d1",
	"docs/ARCHITECTURE.md": "c8969deedb55ae1c0969cfd3b0c32f5d5b04ccdd",
	"docs/DEVELOPMENT_ROADMAP.md": "18752759ebbd8880a54be4f9d9098401b86e4505",
	"docs/DEVELOPMENT_STATUS.md": "1ae7e903e5b75d15b200312c13a829a20c28e5d2",
	"development/autonomy/handovers/00-technical-plan.md": "44bf56b189ba75a86f4b4e49ecd09ba199126ded",
	"development/autonomy/evidence/00-technical-plan/COMMANDS.md": "a3ee4302e1dcf05215aaf42487bab6bdcb0547be",
	"development/autonomy/evidence/00-technical-plan/api_checks.md": "1fc690fb1ced0a1d0c3716c2610eb312d449cc4f",
	"development/autonomy/evidence/00-technical-plan/api_names_probe.gd": "8c22f609ca95d10d899d7484cacc6c9963e4f769",
	"development/autonomy/evidence/00-technical-plan/api_names_probe_output.txt":
			"efef39d7bf7f14c91129c1929677db91e82bb910",
	"development/autonomy/evidence/00-technical-plan/interface_probe.gd": "00431130e640b3e39bd7fcd288747a2cb4c1bf52",
	"development/autonomy/evidence/00-technical-plan/interface_probe_generated.txt":
			"6b0ff696df023b65aafc05d726a67acd890b5bed",
	"development/autonomy/evidence/00-technical-plan/own_scripts_probe.gd": "55e1526afa29d63a4dc6161d8add48447da7a395",
	"development/autonomy/evidence/00-technical-plan/plan_probe.gd": "df60710f7141273770567ac1fd39c808ff4f818a",
	"development/autonomy/evidence/00-technical-plan/settings_order_probe.godot":
			"8118a9aad23fd97aaf596da3451f2aa6b2c47d6b",
	"development/autonomy/evidence/00-technical-plan/untyped_fixture.gd": "45480e995b80721608747c978bbc79b9eb57513e",
}


func _initialize() -> void:
	var mismatches: int = 0
	for path: String in EXPECTED:
		var expected: String = EXPECTED[path]
		var bytes: PackedByteArray = FileAccess.get_file_as_bytes("res://" + path)
		var header: PackedByteArray = ("blob %d" % bytes.size()).to_ascii_buffer()
		header.append(0)
		var context: HashingContext = HashingContext.new()
		context.start(HashingContext.HASH_SHA1)
		context.update(header)
		if bytes.size() > 0:
			context.update(bytes)
		var actual: String = context.finish().hex_encode()
		var same: bool = actual == expected
		if not same:
			mismatches += 1
		print("BLOB ", path, " size=", bytes.size(), " sha1=", actual, " equals_snapshot=", same)
	print("REV_SNAPSHOT_PROBE files=", EXPECTED.size(), " mismatches=", mismatches)
	quit(0 if mismatches == 0 else 1)
