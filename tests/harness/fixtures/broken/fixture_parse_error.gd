extends "res://tests/harness/suite.gd"
## Fixture that does not compile. It is loaded only with `-- --self-test-errors` and proves that a
## suite with a parse error is counted as a failure. The folder holds a `.gdignore` file, so the
## engine's import, suite discovery and the hygiene suite all leave it alone.


func test_is_never_compiled( -> void:
	pass
