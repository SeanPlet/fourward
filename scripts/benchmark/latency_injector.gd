class_name LatencyInjector
extends RefCounted
## Injects input events of the latency instrument with `Input.parse_input_event`
## (docs/BENCHMARKING.md section 15; docs/plans/PHASE_01.md section 4.2 item L3).
##
## `schedule` hands an event to a second thread, which injects it at the given time. The
## logged experiment of task `01-input-latency-tick-rate` (its evidence COMMANDS.md section 2)
## shows what the pinned engine does with such an event: it is buffered and reaches `_input` on
## the main thread at the start of the next frame, and injections at seeded times fall over the
## whole frame interval. `inject_now` injects from the calling thread at once.
##
## The time of each injection, `Time.get_ticks_usec()` just before the call, travels on the
## event as the meta `INJECT_META`, so that the receiver needs no state shared with the thread.

const INJECT_META: StringName = &"latency_inject_usec"
## The number of the press that an event belongs to.
const SAMPLE_META: StringName = &"latency_sample"

var _thread: Thread = null
var _semaphore: Semaphore = Semaphore.new()
var _mutex: Mutex = Mutex.new()
## Jobs of the thread: [event, time of injection in microseconds].
var _jobs: Array[Array] = []
var _stopping: bool = false


## Starts the thread. Returns the error of `Thread.start`.
func start() -> Error:
	if _thread != null:
		return ERR_ALREADY_IN_USE
	_stopping = false
	_thread = Thread.new()
	return _thread.start(_run)


func is_running() -> bool:
	return _thread != null


## The thread injects `event` once `Time.get_ticks_usec()` has reached `at_usec`, at once if
## that time has passed. The caller does not touch the event afterwards.
func schedule(event: InputEvent, at_usec: int) -> void:
	_mutex.lock()
	_jobs.append([event, at_usec])
	_mutex.unlock()
	_semaphore.post()


## Ends the thread after the job that it runs; jobs that wait are dropped.
func stop() -> void:
	if _thread == null:
		return
	_mutex.lock()
	_stopping = true
	_jobs.clear()
	_mutex.unlock()
	_semaphore.post()
	_thread.wait_to_finish()
	_thread = null


## Injects `event` from the calling thread now. Returns the time of the injection.
static func inject_now(event: InputEvent) -> int:
	var at_usec: int = Time.get_ticks_usec()
	event.set_meta(INJECT_META, at_usec)
	Input.parse_input_event(event)
	return at_usec


func _run() -> void:
	while true:
		_semaphore.wait()
		_mutex.lock()
		var stopping: bool = _stopping
		var job: Array = [] if _jobs.is_empty() else _jobs.pop_front()
		_mutex.unlock()
		if stopping:
			return
		if job.is_empty():
			continue
		var wait_usec: int = int(job[1]) - Time.get_ticks_usec()
		if wait_usec > 0:
			OS.delay_usec(wait_usec)
		inject_now(job[0] as InputEvent)
