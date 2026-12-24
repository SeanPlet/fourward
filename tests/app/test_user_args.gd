extends "res://tests/harness/suite.gd"
## Tests of `UserArgs` (scripts/app/user_args.gd), the shared parser of the command-line user
## arguments (docs/TECHNICAL_PLAN.md TD-014 item 3). The class moved here from scripts/boot with
## task `01-playable-race-loop` (KI-040), and so did this suite.

const USER_ARGS_PATH: String = "res://scripts/app/user_args.gd"


func test_the_class_is_registered_in_the_app_folder() -> void:
	var registered: String = ""
	for entry: Dictionary in ProjectSettings.get_global_class_list():
		if str(entry["class"]) == "UserArgs":
			registered = str(entry["path"])
	check_eq(registered, USER_ARGS_PATH, "the path of the class UserArgs")


func test_an_option_with_a_value_and_a_flag_are_read() -> void:
	var arguments: UserArgs = UserArgs.new(["--smoke-frames=120", "--verbose"])
	check(arguments.has("smoke-frames"), "the option is present")
	check_eq(arguments.get_text("smoke-frames"), "120")
	check_eq(arguments.get_int("smoke-frames"), 120)
	check(arguments.has("verbose"), "the flag is present")
	check_eq(arguments.get_text("verbose"), "", "a flag has the empty text as its value")
	check(not arguments.has("capture"), "an option that was not given is absent")
	check_eq(arguments.names(), PackedStringArray(["smoke-frames", "verbose"]))
	check_eq(arguments.problems().size(), 0, "problems")


func test_no_argument_gives_an_empty_result() -> void:
	var arguments: UserArgs = UserArgs.new()
	check_eq(arguments.names().size(), 0, "names")
	check_eq(arguments.positional().size(), 0, "positional arguments")
	check_eq(arguments.problems().size(), 0, "problems")
	check_eq(arguments.without("run").size(), 0, "tokens")


func test_a_missing_option_gives_the_fallback() -> void:
	var arguments: UserArgs = UserArgs.new(["--seed=7"])
	check_eq(arguments.get_text("label", "none"), "none")
	check_eq(arguments.get_int("frames", 30), 30)
	check_near(arguments.get_float("density", 1.5), 1.5, 0.0)
	check_eq(arguments.problems().size(), 0, "a missing option is no problem")


func test_only_the_first_equals_sign_separates_name_and_value() -> void:
	var arguments: UserArgs = UserArgs.new(["--filter=a=b", "--capture=res://folder/shot.png"])
	check_eq(arguments.get_text("filter"), "a=b")
	check_eq(arguments.get_text("capture"), "res://folder/shot.png")


func test_numbers_are_read_and_wrong_numbers_are_problems() -> void:
	var arguments: UserArgs = UserArgs.new(
			["--frames=-3", "--scale=2.5", "--count=abc", "--ratio=x1"])
	check_eq(arguments.get_int("frames"), -3)
	check_near(arguments.get_float("scale"), 2.5, 0.0)
	check_eq(arguments.problems().size(), 0, "no problem before a wrong number is read")
	check_eq(arguments.get_int("count", 9), 9, "a wrong whole number gives the fallback")
	check_near(arguments.get_float("ratio", 0.5), 0.5, 0.0, "a wrong number gives the fallback")
	var problems: PackedStringArray = arguments.problems()
	if check_eq(problems.size(), 2, "problems"):
		check_eq(problems[0], "--count needs a whole number, got \"abc\"")
		check_eq(problems[1], "--ratio needs a number, got \"x1\"")


func test_a_flag_that_is_read_as_a_number_is_a_problem() -> void:
	var arguments: UserArgs = UserArgs.new(["--smoke-frames"])
	check_eq(arguments.get_int("smoke-frames", 0), 0)
	check_eq(arguments.problems(),
			PackedStringArray(["--smoke-frames needs a whole number, got \"\""]))


func test_other_tokens_are_positional() -> void:
	var arguments: UserArgs = UserArgs.new(["report.json", "-x", "--", "--seed=1"])
	check_eq(arguments.positional(), PackedStringArray(["report.json", "-x", "--"]))
	check_eq(arguments.names(), PackedStringArray(["seed"]))


func test_an_argument_without_a_name_is_a_problem() -> void:
	var arguments: UserArgs = UserArgs.new(["--=5"])
	check_eq(arguments.names().size(), 0, "names")
	check_eq(arguments.positional().size(), 0, "positional arguments")
	check_eq(arguments.problems(), PackedStringArray(["argument without a name: --=5"]))


func test_a_repeated_option_is_a_problem_and_the_last_value_wins() -> void:
	var arguments: UserArgs = UserArgs.new(["--seed=1", "--seed=2"])
	check_eq(arguments.get_int("seed"), 2)
	check_eq(arguments.problems(), PackedStringArray(["argument given twice: --seed"]))


func test_unknown_names_lists_what_the_caller_does_not_know() -> void:
	var arguments: UserArgs = UserArgs.new(["--seed=1", "--sede=2", "--label=x"])
	check_eq(arguments.unknown_names(["seed", "label"]), PackedStringArray(["sede"]))
	check_eq(arguments.unknown_names(["seed", "sede", "label"]).size(), 0, "all names known")


func test_the_returned_lists_are_copies() -> void:
	var arguments: UserArgs = UserArgs.new(["stray", "--count=abc"])
	arguments.get_int("count")
	arguments.positional().append("changed")
	arguments.problems().append("changed")
	arguments.without("count").append("changed")
	check_eq(arguments.positional(), PackedStringArray(["stray"]))
	check_eq(arguments.problems().size(), 1, "problems")
	check_eq(arguments.without("none"), PackedStringArray(["stray", "--count=abc"]))


func test_the_tokens_without_one_option_keep_their_order_and_their_text() -> void:
	var given: PackedStringArray = [
		"--run=benchmark", "--duration=2", "stray", "--raw-samples", "--out=a=b.json", "--run",
	]
	var arguments: UserArgs = UserArgs.new(given)
	check_eq(arguments.without("run"), PackedStringArray(
			["--duration=2", "stray", "--raw-samples", "--out=a=b.json"]),
			"every token of --run is left out, the rest is untouched")
	check_eq(arguments.without("runner"), given, "a name that is only similar removes nothing")
	check_eq(arguments.without("raw-samples").size(), given.size() - 1, "a flag is left out")


func test_the_tokens_are_the_arguments_as_they_were_given() -> void:
	var given: PackedStringArray = ["--run=race", "stray", "--=5", "--run", "--out=a=b.jsonl"]
	var arguments: UserArgs = UserArgs.new(given)
	check_eq(arguments.tokens(), given, "every token, also a repeated and a malformed one")
	arguments.tokens().append("changed")
	check_eq(arguments.tokens().size(), given.size(), "the caller gets a copy")
	given.append("later")
	check_eq(arguments.tokens().size(), given.size() - 1, "the parser keeps a copy")
	check_eq(UserArgs.new().tokens(), PackedStringArray(), "no arguments")
	# The boot scene counts the tokens of --run with the two lists (TD-036).
	check_eq(arguments.tokens().size() - arguments.without("run").size(), 2, "tokens of --run")
