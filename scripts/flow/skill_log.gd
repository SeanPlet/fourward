class_name SkillLog
extends RefCounted
## The bounded skill log of one race (docs/plans/PHASE_02.md section 3 item 3): one plain record
## for every grant and every refusal, every BOOST press, every crash deduction, every expiry of
## a combo, every release of E, every expiry of a Powerstep chain and every change of a
## slipstream, each with a reason. Read by tests and by the debug read-out. It is part of no
## state, no snapshot and no hash. When it is full, a new record replaces the oldest one and
## `dropped_count` grows. A restore discards the records of the ticks that it undoes.

## What a record is.
const OUTCOME_GRANTED: StringName = &"granted"
const OUTCOME_REFUSED: StringName = &"refused"
## A BOOST press that started a boost or an Overdrive.
const OUTCOME_ACTIVATED: StringName = &"activated"
const OUTCOME_CRASH: StringName = &"crash"
const OUTCOME_COMBO_EXPIRED: StringName = &"combo_expired"
## A release of E (docs/FLOW_SYSTEM.md section 15): a cashout, or its refusal.
const OUTCOME_CASHOUT: StringName = &"powerstep_cashout"
## A Powerstep chain and its charge were discarded without a cashout.
const OUTCOME_CHAIN_EXPIRED: StringName = &"chain_expired"
## A change of the slipstream of a racer (docs/FLOW_SYSTEM.md section 21; TD-059): its draft
## began to earn, its encounter reached the cap, the draft ended, or a rival inside the gap and
## the lateral tolerance pays nothing. The points themselves are `granted` records.
const OUTCOME_DRAFT: StringName = &"draft"

## Reasons of a grant: paid in full; less because the group had paid part of it already; less
## because of a group cap; less or nothing because the meter was full.
const REASON_PAID: StringName = &"paid"
const REASON_SHARED: StringName = &"shared"
const REASON_CAPPED: StringName = &"capped"
const REASON_METER_FULL: StringName = &"meter_full"
## Reasons of a refused grant.
const REASON_DUPLICATE: StringName = &"duplicate"
const REASON_INVALID: StringName = &"invalid"
const REASON_WRONG_RACER: StringName = &"wrong_racer"
const REASON_LEDGER_FULL: StringName = &"ledger_full"
const REASON_FINISHED: StringName = &"finished"
const REASON_NOT_RACING: StringName = &"not_racing"
const REASON_NO_SUCH_RACER: StringName = &"no_such_racer"
## Reasons of a BOOST press.
const REASON_BOOST: StringName = &"boost"
const REASON_OVERDRIVE: StringName = &"overdrive"
const REASON_NOT_ENOUGH_FLOW: StringName = &"not_enough_flow"
const REASON_BOOST_ACTIVE: StringName = &"boost_active"
const REASON_OVERDRIVE_ACTIVE: StringName = &"overdrive_active"
const REASON_COOLDOWN: StringName = &"cooldown"
const REASON_RECOVERING: StringName = &"recovering"
## Reasons of a crash: the recovery that it starts.
const REASON_MINOR: StringName = &"minor"
const REASON_MAJOR: StringName = &"major"
const REASON_FALL: StringName = &"fall"
## Reason of an expiry.
const REASON_GRACE_ENDED: StringName = &"grace_ended"
## Reasons of a release of E: a cashout that started the mini-turbo of its tier, or that granted
## FLOW instead (`FlowConfig.CashoutVariant`); refused without a chain, while a mini-turbo runs,
## or in a tick that began in the lockout (the last two consume the chain, TD-049).
const REASON_MINI_TURBO: StringName = &"mini_turbo"
const REASON_FLOW_ONLY: StringName = &"flow_only"
const REASON_EMPTY_CHAIN: StringName = &"empty_chain"
const REASON_MINI_TURBO_ACTIVE: StringName = &"mini_turbo_active"
const REASON_LOCKOUT: StringName = &"lockout"
## Reason of the expiry of a chain whose last qualified transition is more than the chain gap
## old (a crash and a finish give their own reasons).
const REASON_GAP: StringName = &"gap"
## Reasons of a `draft` record. `started`: the draft has lasted the delay and earns from the
## next tick on. `capped`: the encounter holds its cap (`REASON_CAPPED`). Why a draft that had
## started ended, and why a rival inside the gap and the lateral tolerance pays nothing: no rival
## is in the eligible range any more (`out_of_range`), the rival is on another route or on
## another level, or a solid proxy stands between the two (`wall`); a draft also ends at the
## finish of its racer (`REASON_FINISHED`).
const REASON_STARTED: StringName = &"started"
const REASON_OUT_OF_RANGE: StringName = &"out_of_range"
const REASON_OTHER_ROUTE: StringName = &"other_route"
const REASON_OTHER_LEVEL: StringName = &"other_level"
const REASON_WALL: StringName = &"wall"

var _capacity: int = 1
## A ring: `_size` records from `_first` on, wrapping at `_capacity`.
var _records: Array[SkillLogEntry] = []
var _first: int = 0
var _size: int = 0
var _dropped: int = 0


func _init(capacity: int) -> void:
	_capacity = maxi(1, capacity)


func capacity() -> int:
	return _capacity


## Records held now.
func size() -> int:
	return _size


## Records that a newer one has replaced since the log was made or cleared.
func dropped_count() -> int:
	return _dropped


## Keeps the record (the log owns it from now on).
func append(entry: SkillLogEntry) -> void:
	if _size < _capacity:
		var at: int = (_first + _size) % _capacity
		if at < _records.size():
			_records[at] = entry
		else:
			_records.append(entry)
		_size += 1
		return
	_records[_first] = entry
	_first = (_first + 1) % _capacity
	_dropped += 1


## Copies of the records held, oldest first.
func entries() -> Array[SkillLogEntry]:
	var found: Array[SkillLogEntry] = []
	for index: int in _size:
		var copy: SkillLogEntry = SkillLogEntry.new()
		copy.copy_from(_records[(_first + index) % _capacity])
		found.append(copy)
	return found


## Removes the records of this tick and of every later tick, newest first.
func discard_from_tick(tick: int) -> void:
	while _size > 0 and _records[(_first + _size - 1) % _capacity].tick >= tick:
		_size -= 1


func clear() -> void:
	_records.clear()
	_first = 0
	_size = 0
	_dropped = 0
