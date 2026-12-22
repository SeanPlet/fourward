extends SceneTree
## Reviewer probe of REV-00-technical-plan (session 2, constants renewed in session 5 for the re-review).
## Not game code. Read-only: it prints and writes nothing.
## Run: tools/dev/godot --headless -s res://development/autonomy/evidence/REV-00-technical-plan/rev_snapshot_probe.gd
##
## It computes the git blob id (SHA-1 of "blob <size>\0<bytes>") of every file under review in the working tree
## and compares it with the id that `git ls-tree -r -l db960dd4c24179f17569d68123016036c45e02cd` printed for the
## same path. Equal ids mean: the working file is byte-identical to the reviewed snapshot.
## UNCHANGED_SINCE_DFE532C lists the paths whose id is the one of the snapshot reviewed in sessions 2 and 3
## (`dfe532c5b060f8a87076c2a1fd2662dc429c42d9`), so the repair did not touch them.
## It reads nothing outside res://.

const EXPECTED: Dictionary = {
	"docs/TECHNICAL_PLAN.md": "12350cce1a97ee176c4baa4d0ed0c48671953683",
	"docs/ARCHITECTURE.md": "47e7029d28a090941494d9fad69217654c9d244b",
	"docs/DEVELOPMENT_ROADMAP.md": "18752759ebbd8880a54be4f9d9098401b86e4505",
	"docs/DEVELOPMENT_STATUS.md": "d9fa4933ff8a1010aff746287bbeed899d7dd916",
	"project.godot": "e0ce20684c8b4aa30f7c1f015b502bf752079396",
	"development/autonomy/handovers/00-technical-plan.md": "44bf56b189ba75a86f4b4e49ecd09ba199126ded",
	"development/autonomy/handovers/00-technical-plan-fix1-1.md": "2ac5a7c4376ab8eeba91cc2bb96e7c3a20aa046d",
	"development/autonomy/evidence/00-technical-plan/COMMANDS.md": "aae348165135ef865111ef5a94156abb2b002726",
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
	"development/autonomy/evidence/00-technical-plan-fix1-1/COMMANDS.md": "f1c2452ad37fc6ac0ddb1bb4b3b6c9e4bfdaf6b3",
	"development/autonomy/evidence/00-technical-plan-fix1-1/phase_tables_probe.gd":
			"7e136667bf2692fbb38babb1f1ecaa8826d4353e",
	"development/autonomy/evidence/00-technical-plan-fix1-1/phase_tables_probe_output.txt":
			"13a6ef43d6434fb1c4f106a4d8c7630c7ffacaa0",
	"development/autonomy/evidence/00-technical-plan-fix1-1/typing_probe.gd": "9d028f3584e171461abc77e112eef9bb31de9d30",
}

## Ids of the snapshot dfe532c (sessions 2 and 3) for the builder files that existed then.
const PREVIOUS: Dictionary = {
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
	var unchanged: PackedStringArray = PackedStringArray()
	var changed: PackedStringArray = PackedStringArray()
	var added: PackedStringArray = PackedStringArray()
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
		if not PREVIOUS.has(path):
			added.append(path)
		elif String(PREVIOUS[path]) == actual:
			unchanged.append(path)
		else:
			changed.append(path)
	print("UNCHANGED_SINCE_DFE532C count=", unchanged.size(), " ", unchanged)
	print("CHANGED_SINCE_DFE532C count=", changed.size(), " ", changed)
	print("NOT_IN_PREVIOUS_LIST count=", added.size(), " ", added)
	print("REV_SNAPSHOT_PROBE files=", EXPECTED.size(), " mismatches=", mismatches)
	quit(0 if mismatches == 0 else 1)
