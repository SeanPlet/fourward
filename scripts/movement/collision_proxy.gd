class_name CollisionProxy
extends Resource
## One authored collision proxy (docs/TECHNICAL_PLAN.md TD-004; docs/ARCHITECTURE.md section
## 4.14): a box in the track-local space of one route, a stable id, tags that say what the box
## is, and for a moving proxy a linear schedule. Collision is decided against these boxes and
## never against what the presentation draws (09 tier A).
##
## A proxy has exactly one of the tags `blocks`, `low`, `overhead` and `gap`. The first three
## are solid boxes; the tag names the action that avoids the box. `gap` is no box: the route has
## no ground inside its range along the route and its lateral range. `major` is added to a
## solid proxy whose hit is a major impact; without it a hit is a minor one.
## Data: resources/obstacles/.

## A full blocker: the racer changes lane.
const TAG_BLOCKS: StringName = &"blocks"
## A low barricade: the racer jumps over it.
const TAG_LOW: StringName = &"low"
## An overhead sign: the racer slides under it.
const TAG_OVERHEAD: StringName = &"overhead"
## Missing ground: the racer jumps across, or falls.
const TAG_GAP: StringName = &"gap"
## The hit of this solid proxy is a major impact.
const TAG_MAJOR: StringName = &"major"
## The tags that say what a proxy is. A proxy has exactly one of them.
const KIND_TAGS: Array[StringName] = [TAG_BLOCKS, TAG_LOW, TAG_OVERHEAD, TAG_GAP]
## Every tag that the collision of Phase 01 knows. A later phase appends its own.
const KNOWN_TAGS: Array[StringName] = [TAG_BLOCKS, TAG_LOW, TAG_OVERHEAD, TAG_GAP, TAG_MAJOR]

## Stable id: it names this proxy in the state of a racer, in reports and in race events, and
## no two proxies of a course share it.
@export var id: int = 0
## The route in whose track-local space the box lies (TD-005).
@export var route_id: int = 0
## Range along the centreline of the route, in metres.
@export var s_min: float = 0.0
@export var s_max: float = 0.0
## Range across the route, in metres from the centreline; positive is to the right.
@export var lateral_min: float = 0.0
@export var lateral_max: float = 0.0
## Range above the surface of the route, in metres. A gap does not use it.
@export var height_min: float = 0.0
@export var height_max: float = 0.0
@export var tags: Array[StringName] = []
## The motion of a moving proxy; null for a proxy that stays where it was authored.
@export var schedule: ProxySchedule = null


func has_tag(tag: StringName) -> bool:
	return tags.has(tag)


## The one tag of `KIND_TAGS` that this proxy has; an empty name if it has none.
func kind_tag() -> StringName:
	for tag: StringName in KIND_TAGS:
		if tags.has(tag):
			return tag
	return &""


## True for missing ground; false for a solid box.
func is_gap() -> bool:
	return tags.has(TAG_GAP)


func is_major() -> bool:
	return tags.has(TAG_MAJOR)


## A copy with another id, moved along the route and across it. A course places the shapes of
## resources/obstacles/ with it. The copy has its own list of tags; the schedule is shared.
func placed(new_id: int, s_offset: float, lateral_offset: float) -> CollisionProxy:
	var copy: CollisionProxy = duplicate() as CollisionProxy
	copy.tags = tags.duplicate()
	copy.id = new_id
	copy.s_min = s_min + s_offset
	copy.s_max = s_max + s_offset
	copy.lateral_min = lateral_min + lateral_offset
	copy.lateral_max = lateral_max + lateral_offset
	return copy


## Reasons why a race cannot use this proxy. Empty when it can. A value that is not a finite
## number is reported alone: no comparison with such a value means anything.
func problems() -> PackedStringArray:
	var found: PackedStringArray = PackedStringArray()
	var numbers: Dictionary[String, float] = {
		"s_min": s_min,
		"s_max": s_max,
		"lateral_min": lateral_min,
		"lateral_max": lateral_max,
		"height_min": height_min,
		"height_max": height_max,
	}
	for value_name: String in numbers:
		if not is_finite(numbers[value_name]):
			found.append("%s must be a finite number" % value_name)
	if not found.is_empty():
		return found
	if id < 0:
		found.append("id must not be negative")
	if s_min >= s_max:
		found.append("s_min must be below s_max")
	if lateral_min >= lateral_max:
		found.append("lateral_min must be below lateral_max")
	var kinds: int = 0
	for index: int in tags.size():
		var tag: StringName = tags[index]
		if not KNOWN_TAGS.has(tag):
			found.append("the tag '%s' is not known" % tag)
		elif tags.find(tag) != index:
			found.append("the tag '%s' stands twice" % tag)
		elif KIND_TAGS.has(tag):
			kinds += 1
	if kinds != 1:
		found.append("a proxy has exactly one of the tags blocks, low, overhead and gap")
	if is_gap():
		if is_major():
			found.append("the tag major belongs to a solid proxy, not to a gap")
	elif height_min >= height_max:
		found.append("height_min must be below height_max")
	if schedule != null:
		for problem: String in schedule.problems():
			found.append("schedule: %s" % problem)
	return found
