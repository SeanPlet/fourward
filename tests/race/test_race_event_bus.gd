extends "res://tests/harness/suite.gd"
## `RaceEventBus` (docs/ARCHITECTURE.md sections 2.2 and 4.7; 07 "RaceEvent fields"): each
## confirmed event reaches the subscribers once and in id order; a repeated id is dropped, and
## so are an id below the last delivered one and an event that is only predicted.

const Kit := preload("res://tests/race/race_kit.gd")

## The races of the last tests last this long: a start, three short stages for each of the four
## racers, and the end by the limit.
const SHORT_LIMIT_SECONDS: float = 0.6

var _received: Array[RaceEvent] = []
var _second_received: Array[RaceEvent] = []


func test_a_new_bus_has_delivered_nothing() -> void:
	var bus: RaceEventBus = RaceEventBus.new()
	check_eq(bus.last_event_id(), RaceEventBus.NO_EVENT, "the last id of a new bus")
	check(RaceEventBus.NO_EVENT < 0, "no event id is negative, so the first event of a match"
			+ " with the id 0 is delivered")
	bus.event_confirmed.connect(_on_event)
	bus.publish(event_with_id(0))
	check_eq(received_ids(), PackedInt64Array([0]), "an event with the id 0")
	check_eq(bus.last_event_id(), 0, "the last id after it")


func test_every_event_is_delivered_once_and_in_id_order() -> void:
	var bus: RaceEventBus = RaceEventBus.new()
	bus.event_confirmed.connect(_on_event)
	var first: RaceEvent = event_with_id(1)
	var second: RaceEvent = event_with_id(2)
	var third: RaceEvent = event_with_id(3)
	bus.publish(first)
	check_eq(received_ids(), PackedInt64Array([1]), "delivered at once, not at the end of a tick")
	bus.publish(second)
	bus.publish(third)
	check_eq(received_ids(), PackedInt64Array([1, 2, 3]), "ids in the order of publication")
	check(_received[0] == first and _received[2] == third, "the subscriber gets the events")
	check_eq(bus.last_event_id(), 3, "the last id")
	# Ids rise inside a match, but not every id needs to reach every bus.
	bus.publish(event_with_id(10))
	check_eq(received_ids(), PackedInt64Array([1, 2, 3, 10]), "a gap in the ids")


func test_a_repeated_id_is_dropped() -> void:
	var bus: RaceEventBus = RaceEventBus.new()
	bus.event_confirmed.connect(_on_event)
	var original: RaceEvent = event_with_id(5)
	bus.publish(original)
	bus.publish(original)
	# The same fact sent again arrives as another object with the same id.
	var resent: RaceEvent = event_with_id(5)
	resent.type = RaceEvents.FELL
	bus.publish(resent)
	check_eq(received_ids(), PackedInt64Array([5]), "the id 5 is delivered once")
	check(_received[0] == original, "the first event with the id is the one delivered")
	bus.publish(event_with_id(6))
	bus.publish(event_with_id(5))
	bus.publish(event_with_id(6))
	check_eq(received_ids(), PackedInt64Array([5, 6]), "repeats after a later event")
	check_eq(bus.last_event_id(), 6, "the last id")


func test_an_event_that_arrives_after_a_later_one_is_dropped() -> void:
	var bus: RaceEventBus = RaceEventBus.new()
	bus.event_confirmed.connect(_on_event)
	bus.publish(event_with_id(7))
	bus.publish(event_with_id(9))
	bus.publish(event_with_id(8))
	check_eq(received_ids(), PackedInt64Array([7, 9]), "nothing is delivered out of id order")
	check_eq(bus.last_event_id(), 9, "the last id")


func test_a_predicted_event_and_no_event_are_dropped() -> void:
	var bus: RaceEventBus = RaceEventBus.new()
	bus.event_confirmed.connect(_on_event)
	var predicted: RaceEvent = event_with_id(4)
	predicted.validity = RaceEvent.Validity.PREDICTED
	bus.publish(predicted)
	bus.publish(null)
	check_eq(received_ids(), PackedInt64Array(), "a predicted event does not reach a subscriber")
	check_eq(bus.last_event_id(), RaceEventBus.NO_EVENT, "nor does it take its id")
	# The fact from the host with the same id is delivered.
	bus.publish(event_with_id(4))
	check_eq(received_ids(), PackedInt64Array([4]), "the confirmed event with that id")


func test_the_events_of_a_tick_are_delivered_in_their_order() -> void:
	var bus: RaceEventBus = RaceEventBus.new()
	bus.event_confirmed.connect(_on_event)
	bus.event_confirmed.connect(_on_event_second)
	var of_tick: Array[RaceEvent] = [event_with_id(10), event_with_id(11), event_with_id(12)]
	bus.publish_all(of_tick)
	check_eq(received_ids(), PackedInt64Array([10, 11, 12]), "the events of one tick")
	bus.publish_all(of_tick)
	var none: Array[RaceEvent] = []
	bus.publish_all(none)
	check_eq(received_ids(), PackedInt64Array([10, 11, 12]), "the same tick published again")
	var overlapping: Array[RaceEvent] = [event_with_id(12), event_with_id(13)]
	bus.publish_all(overlapping)
	check_eq(received_ids(), PackedInt64Array([10, 11, 12, 13]), "a list that starts with a repeat")
	check_eq(_second_received.size(), _received.size(), "a second subscriber gets every event too")


func test_the_events_of_a_race_reach_a_subscriber_once_when_every_tick_is_sent_twice() -> void:
	for rate: int in Kit.RATES:
		var note: String = "at %d ticks per second" % rate
		_received.clear()
		var race_setup: RaceSetup = short_setup(rate)
		var simulation: RaceSimulation = Kit.make_race(race_setup)
		if not check_not_null(simulation, "the race is set up, %s" % note):
			continue
		var bus: RaceEventBus = RaceEventBus.new()
		bus.event_confirmed.connect(_on_event)
		var returned: PackedInt64Array = PackedInt64Array()
		var held_back: Array[RaceEvent] = []
		var last_tick: int = simulation.get_start_tick() + simulation.get_limit_ticks()
		while simulation.get_tick() < last_tick:
			var events: Array[RaceEvent] = Kit.step_idle(simulation, 1)
			for event: RaceEvent in events:
				returned.append(event.event_id)
			# The local authority publishes what the step returned; here every tick is
			# published again, and the tick before it once more after that.
			bus.publish_all(events)
			bus.publish_all(events)
			bus.publish_all(held_back)
			held_back = events
		check(returned.size() >= 6, "events of the race: %d, %s" % [returned.size(), note])
		check_eq(received_ids(), returned, "every event once and in id order, %s" % note)
		check_eq(bus.last_event_id(), returned[returned.size() - 1], "the last id, %s" % note)


func test_the_ids_of_the_races_of_a_match_go_on_rising_through_one_bus() -> void:
	var rate: int = Kit.RATES[0]
	var bus: RaceEventBus = RaceEventBus.new()
	bus.event_confirmed.connect(_on_event)
	var first_setup: RaceSetup = short_setup(rate)
	var first_race: RaceSimulation = Kit.make_race(first_setup)
	var limit: int = first_race.get_start_tick() + first_race.get_limit_ticks()
	var first_events: Array[RaceEvent] = Kit.step_idle(first_race, limit)
	bus.publish_all(first_events)
	check_eq(_received.size(), first_events.size(), "events of the first race")
	check_eq(first_events[0].event_id, first_setup.first_event_id, "its first id")
	# The next race of the match starts with the id after the last one of the race before it.
	var second_setup: RaceSetup = short_setup(rate)
	second_setup.race_id = first_setup.race_id + 1
	second_setup.first_event_id = Kit.read_state(first_race).next_event_id
	check_eq(second_setup.first_event_id, bus.last_event_id() + 1, "the id that comes next")
	var second_events: Array[RaceEvent] = Kit.step_idle(Kit.make_race(second_setup), limit)
	bus.publish_all(second_events)
	check_eq(_received.size(), first_events.size() + second_events.size(),
			"events of both races")
	check_eq(_received[_received.size() - 1].race_id, second_setup.race_id,
			"the last event belongs to the second race")
	# A race that started its ids anew would be taken for repeats: ids rise inside a match.
	var restarted: Array[RaceEvent] = Kit.step_idle(Kit.make_race(short_setup(rate)), limit)
	var before: int = _received.size()
	bus.publish_all(restarted)
	check_eq(_received.size(), before, "events of a race whose ids start again at the first id")


func _on_event(event: RaceEvent) -> void:
	_received.append(event)


func _on_event_second(event: RaceEvent) -> void:
	_second_received.append(event)


func received_ids() -> PackedInt64Array:
	var ids: PackedInt64Array = PackedInt64Array()
	for event: RaceEvent in _received:
		ids.append(event.event_id)
	return ids


func event_with_id(event_id: int) -> RaceEvent:
	var event: RaceEvent = RaceEvent.new()
	event.event_id = event_id
	event.type = RaceEvents.HIT
	return event


## A race of four that runs into the first rows of the course and ends by a short limit.
func short_setup(rate: int) -> RaceSetup:
	var race_setup: RaceSetup = Kit.make_setup(rate, PackedInt32Array([0, 1, 2, 3]))
	race_setup.course.time_limit_seconds = SHORT_LIMIT_SECONDS
	# Short stages, so that the few ticks of the race hold more than its start and its end.
	race_setup.course.checkpoints = PackedFloat64Array([1.0, 2.0, 3.0])
	return race_setup
