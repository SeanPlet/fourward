extends "res://tests/harness/suite.gd"
## Emptied by task `01-playable-race-loop`: the tests of `UserArgs` moved with the parser to
## tests/app/test_user_args.gd (docs/KNOWN_ISSUES.md KI-040; docs/TECHNICAL_PLAN.md TD-036).
## A worker cannot remove a file, so this one is handed to the supervisor for deletion
## (`delete_files` of the task result). Until then it holds the one fact that the move is about.


func test_the_parser_of_the_user_arguments_lives_in_scripts_app() -> void:
	var path: String = ""
	for entry: Dictionary in ProjectSettings.get_global_class_list():
		if str(entry["class"]) == "UserArgs":
			path = str(entry["path"])
	check_eq(path, "res://scripts/app/user_args.gd", "script of the class UserArgs")
