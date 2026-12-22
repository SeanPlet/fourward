extends "res://tests/harness/suite.gd"
## Template of a test suite (docs/TESTING_GUIDE.md, "How to add a suite"). It runs with every
## test run, so the example of the guide cannot go stale. To start a suite, copy this file to
## `tests/<area>/test_<name>.gd`, replace the tests and say here what the new suite proves.

## Every random source of a test is seeded (docs/TECHNICAL_PLAN.md TD-003).
const SEED: int = 20261222
const TICKS_PER_SECOND: int = 60

var _generator: RandomNumberGenerator = null
var _steps_taken: int = 0


## Runs before each test. Each test has its own fresh instance of the suite, so the member
## variables above start from their initial values in every test.
func set_up() -> void:
	_generator = RandomNumberGenerator.new()
	_generator.seed = SEED


## Runs after each test, also after a failed one. Free here what the test created.
func tear_down() -> void:
	_generator = null


func test_equal_seeds_give_equal_values() -> void:
	var other: RandomNumberGenerator = RandomNumberGenerator.new()
	other.seed = SEED
	for index: int in 3:
		check_eq(_generator.randi(), other.randi(), "value %d of the two sequences" % index)


func test_logic_is_stepped_directly_not_through_frames() -> void:
	# One second of a movement at 9 metres per second, as 60 direct steps. No frame is awaited:
	# a headless run makes only about 145 frames per second, and a frame is not a tick.
	check_eq(_steps_taken, 0, "steps taken before this test (a fresh instance)")
	var distance: float = 0.0
	for tick: int in TICKS_PER_SECOND:
		distance += 9.0 / float(TICKS_PER_SECOND)
		_steps_taken += 1
	check_eq(_steps_taken, TICKS_PER_SECOND, "steps taken")
	check_near(distance, 9.0, 0.000001, "metres after one second")


func test_a_test_may_await_what_needs_the_scene_tree() -> void:
	# Only what cannot be stepped directly waits on frames: here the engine frees a queued node
	# at the end of the frame.
	var node: Node = Node.new()
	scene_tree().root.add_child(node)
	node.queue_free()
	check(is_instance_valid(node), "a queued node is still there in the same frame")
	await wait_frames(1)
	check(not is_instance_valid(node), "the queued node is gone one frame later")
