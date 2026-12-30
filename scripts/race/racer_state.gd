class_name RacerState
extends RefCounted
## Authoritative state of one racer after one tick (docs/ARCHITECTURE.md section 4.4): its
## motion, its progress along the stages of the course (TD-005), its FLOW (TD-047), its skill
## attempts (TD-048), its open launch (TD-050), its grind (TD-058) and its slipstream (TD-059).
## Presentation reads a copy and never writes.
## Every field is part of the canonical bytes: `write_to` writes all of them but `draft`, which
## `RaceState` writes for a race with more than one racer.

## The value of `finish_tick` while the racer has not finished.
const NO_TICK: int = -1

## 0 to 3, stable for the match.
var slot: int = 0
## Track-local position, speed, lane change, jump, slide and recovery (section 4.12).
var motion: MotionState = MotionState.new()
## The stage that the racer is in: the number of checkpoints that it has crossed in order.
var stage_index: int = 0
## Mapped progress inside the stage, 0 to 1.
var stage_progress: float = 0.0
## Mapped progress along the course, in metres of the main route (TD-057, `RouteGraph`): on
## route 0 the position along it, on a branch the progress that its anchors map the position to.
## It is set with `stage_progress` and keeps its value from the finish on.
var mapped_progress: float = 0.0
## The tick in which the racer entered its stage: the first tie-breaker of the ranking.
var stage_entry_tick: int = 0
var checkpoints_passed: int = 0
## True once the racer has crossed the finish gate after every checkpoint.
var finished: bool = false
var finish_tick: int = NO_TICK
## Where inside the finish tick the gate was crossed: above 0, at most 1.
var finish_fraction: float = 0.0
## True if the race ended before the racer finished (the hard limit of 04).
var did_not_finish: bool = false
## Meter, combo, ledger of paid rewards, reward groups and boost (docs/FLOW_SYSTEM.md).
var flow: FlowComponent = FlowComponent.new()
## The perfect dodges and slides that the racer has started, each judged once (docs/FLOW_SYSTEM.md
## section 14).
var skills: SkillState = SkillState.new()
## The marked launch that the racer flies from, with the presses that its windows took
## (docs/FLOW_SYSTEM.md section 16).
var launch: LaunchState = LaunchState.new()
## The rail that the racer grinds on and its open rail rewards (docs/FLOW_SYSTEM.md section 20;
## TD-058).
var grind: GrindState = GrindState.new()
## The draft of the racer behind a rival and its open encounter (docs/FLOW_SYSTEM.md section 21;
## TD-059). Idle in a race of one racer. Not written by `write_to`: `RaceState` writes the
## drafts of a race with more than one racer after its ranking, so the bytes of one racer and of
## a race of one racer are the ones that they were before the slipstream.
var draft: DraftState = DraftState.new()


func copy_from(other: RacerState) -> void:
	copy_progress_from(other)
	flow.copy_from(other.flow)
	skills.copy_from(other.skills)
	launch.copy_from(other.launch)
	grind.copy_from(other.grind)
	draft.copy_from(other.draft)


## Copies the slot, the motion and the progress fields (from `stage_index` to `did_not_finish`,
## `mapped_progress` included) of `other`; `flow`, `skills`, `launch`, `grind` and `draft` keep
## what they hold.
func copy_progress_from(other: RacerState) -> void:
	slot = other.slot
	motion.copy_from(other.motion)
	stage_index = other.stage_index
	stage_progress = other.stage_progress
	mapped_progress = other.mapped_progress
	stage_entry_tick = other.stage_entry_tick
	checkpoints_passed = other.checkpoints_passed
	finished = other.finished
	finish_tick = other.finish_tick
	finish_fraction = other.finish_fraction
	did_not_finish = other.did_not_finish


## Appends the state in the canonical byte layout: the fields in the order above, without
## `draft`.
func write_to(writer: CanonicalWriter) -> void:
	writer.write_s64(slot)
	motion.write_to(writer)
	writer.write_s64(stage_index)
	writer.write_f64(stage_progress)
	writer.write_f64(mapped_progress)
	writer.write_s64(stage_entry_tick)
	writer.write_s64(checkpoints_passed)
	writer.write_bool(finished)
	writer.write_s64(finish_tick)
	writer.write_f64(finish_fraction)
	writer.write_bool(did_not_finish)
	flow.write_to(writer)
	skills.write_to(writer)
	launch.write_to(writer)
	grind.write_to(writer)


## Takes every field but `draft` from the reader. Returns false if the bytes end early or hold a
## value that a field cannot have; the state is then not to be used.
func read_from(reader: CanonicalReader) -> bool:
	slot = reader.read_s64()
	if not motion.read_from(reader):
		return false
	stage_index = reader.read_s64()
	stage_progress = reader.read_f64()
	mapped_progress = reader.read_f64()
	stage_entry_tick = reader.read_s64()
	checkpoints_passed = reader.read_s64()
	finished = reader.read_bool()
	finish_tick = reader.read_s64()
	finish_fraction = reader.read_f64()
	did_not_finish = reader.read_bool()
	if (reader.has_error() or not flow.read_from(reader) or not skills.read_from(reader)
			or not launch.read_from(reader) or not grind.read_from(reader)):
		return false
	return not reader.has_error()
