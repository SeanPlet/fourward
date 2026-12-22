extends "res://tests/harness/suite.gd"
## Preservation tests of the original project files (docs/plans/PHASE_00.md section 7.2): the five
## files of commit `d8ccdcf` beside `project.godot` stay byte-identical.
## The expected values were taken with `FileAccess.get_sha256` from the working tree after
## `git diff d8ccdcf -- <the five files>` had printed nothing and the sizes had been compared with
## `git ls-tree -l d8ccdcf` (development/autonomy/evidence/00-executable-baseline/COMMANDS.md).
## `.gitattributes` checks text files out with LF line ends, so the values hold on every checkout.

const ICON: String = "res://icon.svg"
const NEW_SCRIPT: String = "res://new_script.gd"
const EXPECTED_SHA256: Dictionary[String, String] = {
	"res://icon.svg": "6c80384360a5b269d1054bfb27241258154e2cc8167c522016fdc1820e84e0f8",
	"res://new_script.gd": "63cbf485c8ff1d37fe1b2437b6de65b418314a6b7254c8145bfe34dd7b0c7359",
	"res://icon.svg.import": "1e3a0fe17aca4674a45b853cca30ce3afc527846a60593a990984ea42c1754da",
	"res://new_script.gd.uid": "3eeeec56293f892f1f27c18618dde15de11d2bb48a46b378afa3315a4cd7d150",
	"res://.editorconfig": "3b2c749c8a940905a08f727d8be9017c9568a12421c0aee7e37e9543b3751b1b",
}


func test_icon_svg_is_byte_identical_to_the_original() -> void:
	_check_unchanged(ICON)


func test_new_script_gd_is_byte_identical_to_the_original() -> void:
	_check_unchanged(NEW_SCRIPT)


func test_the_other_original_files_are_byte_identical_to_the_originals() -> void:
	check_eq(EXPECTED_SHA256.size(), 5, "original files beside project.godot")
	for path: String in EXPECTED_SHA256:
		if path != ICON and path != NEW_SCRIPT:
			_check_unchanged(path)


func _check_unchanged(path: String) -> void:
	if check(FileAccess.file_exists(path), "the file %s exists" % path):
		check_eq(FileAccess.get_sha256(path), EXPECTED_SHA256[path], "SHA-256 of %s" % path)
