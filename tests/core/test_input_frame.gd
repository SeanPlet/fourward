extends "res://tests/harness/suite.gd"
## `InputFrame` (docs/ARCHITECTURE.md section 4.3): the action bits and the two questions that
## the simulation asks of one frame.

## The bit of each action. Recorded input scripts and network messages will hold these values,
## so a changed value must fail here.
const BITS: Dictionary[String, int] = {
	"LANE_LEFT": 1,
	"LANE_RIGHT": 2,
	"JUMP": 4,
	"JUMP_CONTEXT": 8,
	"SLIDE": 16,
	"POWERSTEP": 32,
	"BOOST": 64,
	"ACTIVE_CARD": 128,
}


func test_each_action_has_its_pinned_bit() -> void:
	var script: GDScript = load("res://scripts/core/input_frame.gd") as GDScript
	var constants: Dictionary = script.get_script_constant_map()
	var union: int = 0
	for action: String in BITS:
		check_eq(constants.get(action), BITS[action], "bit of %s" % action)
		union |= BITS[action]
	check_eq(InputFrame.ALL_ACTIONS, union, "ALL_ACTIONS holds exactly the eight actions")
	check_eq(InputFrame.ALL_ACTIONS, 255, "ALL_ACTIONS")
	for constant_name: String in constants:
		check(BITS.has(constant_name) or constant_name == "ALL_ACTIONS",
				"constant %s has a pinned value in this suite" % constant_name)


func test_a_new_frame_is_empty() -> void:
	var frame: InputFrame = InputFrame.new()
	check_eq(frame.tick, 0, "tick")
	check_eq(frame.pressed, 0, "pressed")
	check_eq(frame.held, 0, "held")
	check(not frame.has_pressed(InputFrame.ALL_ACTIONS), "nothing is pressed")
	check(not frame.is_held(InputFrame.ALL_ACTIONS), "nothing is held")


func test_create_sets_the_three_fields() -> void:
	var frame: InputFrame = InputFrame.create(417, InputFrame.JUMP, InputFrame.POWERSTEP)
	check_eq(frame.tick, 417, "tick")
	check_eq(frame.pressed, InputFrame.JUMP, "pressed")
	check_eq(frame.held, InputFrame.POWERSTEP, "held")
	var idle: InputFrame = InputFrame.create(5)
	check_eq(idle.tick, 5, "tick of a frame without actions")
	check_eq(idle.pressed, 0, "pressed of a frame without actions")
	check_eq(idle.held, 0, "held of a frame without actions")


func test_pressed_and_held_are_asked_separately() -> void:
	# A press shorter than one tick: the edge is there, the key is up again when the tick is
	# sampled. The press must still be seen.
	var tap: InputFrame = InputFrame.create(1, InputFrame.SLIDE, 0)
	check(tap.has_pressed(InputFrame.SLIDE), "a tap is pressed")
	check(not tap.is_held(InputFrame.SLIDE), "a tap is not held")
	var hold: InputFrame = InputFrame.create(2, 0, InputFrame.SLIDE)
	check(not hold.has_pressed(InputFrame.SLIDE), "a key that stays down is not pressed again")
	check(hold.is_held(InputFrame.SLIDE), "a key that stays down is held")


func test_a_question_with_several_bits_is_true_if_one_of_them_is_set() -> void:
	var frame: InputFrame = InputFrame.create(3, InputFrame.JUMP_CONTEXT, InputFrame.BOOST)
	check(frame.has_pressed(InputFrame.JUMP | InputFrame.JUMP_CONTEXT), "one of two jump bits")
	check(not frame.has_pressed(InputFrame.JUMP), "the other jump bit alone")
	check(not frame.has_pressed(InputFrame.LANE_LEFT | InputFrame.LANE_RIGHT), "two unset bits")
	check(frame.is_held(InputFrame.BOOST | InputFrame.POWERSTEP), "one of two held bits")
	check(not frame.is_held(InputFrame.POWERSTEP), "the other held bit alone")
	check(not frame.has_pressed(0), "no bit asked")
