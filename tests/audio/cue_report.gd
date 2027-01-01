extends SceneTree
## Evidence tool of task 02-flow-audio-cues (docs/TESTING_GUIDE.md section 16): makes the bank of
## the feedback cues (resources/audio/feedback_cues.tres) twice in this process with
## `AudioCueBank.build` and prints one row per stream, as a Markdown table row:
##   | key | event | priority | seconds | loop | samples | sample rate | peak | peak dBFS |
##   played dBFS | SHA-256 of build 1 | equal to build 2 |
## (`played dBFS` adds the volume of the player, `AudioCue.volume_db`; `loop` is `no`, or the hold
## of a loop cue and its tremolo, since task 03-traversal-audio-cues), then
##   CUE_SET streams=<n> digest=<SHA-256 of every row's hash> build_usec_1=<n> build_usec_2=<n>
##   CUE_SET_FIRST streams=<n> digest=<the same over the first n rows>   (n = 18: the streams of
##                                                                         task 02-flow-audio-cues)
##   CUE_RESULT problems=<n>
## Run it in two processes and compare the digests: two generations, one per process.
##   tools/dev/godot --headless -s res://tests/audio/cue_report.gd
## It writes no file. Exit code 0 only if the data has no problem, both builds give the same bytes
## and every peak lies below full scale.

## The streams of task 02-flow-audio-cues, first in the order of the set.
const PHASE_02_STREAMS: int = 18


func _initialize() -> void:
	var cue_set: AudioCueSet = AudioCueSet.load_default()
	var problems: int = 0
	if cue_set == null:
		print("CUE_PROBLEM cannot load %s" % AudioCueSet.CONFIG_PATH)
		quit(1)
		return
	for problem: String in cue_set.problems():
		problems += 1
		print("CUE_PROBLEM %s" % problem)
	if problems > 0:
		quit(1)
		return
	var first: AudioCueBank = AudioCueBank.build(cue_set)
	var second: AudioCueBank = AudioCueBank.build(cue_set)
	print("| key | event | priority | seconds | loop | samples | sample rate | peak | peak dBFS |"
			+ " played dBFS | SHA-256 of build 1 | equal to build 2 |")
	print("|---|---|---|---|---|---|---|---|---|---|---|---|")
	var digest: HashingContext = HashingContext.new()
	digest.start(HashingContext.HASH_SHA256)
	var first_digest: HashingContext = HashingContext.new()
	first_digest.start(HashingContext.HASH_SHA256)
	if first.keys() != second.keys():
		problems += 1
		print("CUE_PROBLEM the two builds hold different keys")
	var row: int = 0
	for key: String in first.keys():
		var cue: AudioCue = first.cue_of(key)
		var bytes: PackedByteArray = first.stream_of(key).data
		var again: PackedByteArray = (second.stream_of(key).data if second.stream_of(key) != null
				else PackedByteArray())
		var samples: int = AudioCueSynth.sample_count(bytes)
		var rate: int = first.stream_of(key).mix_rate
		var peak: float = AudioCueSynth.peak_of(bytes)
		var dbfs: float = AudioCueSynth.dbfs_of(peak)
		var hash_text: String = AudioCueSynth.sha256_of(bytes)
		var equal: bool = hash_text == AudioCueSynth.sha256_of(again)
		digest.update(hash_text.to_utf8_buffer())
		if row < PHASE_02_STREAMS:
			first_digest.update(hash_text.to_utf8_buffer())
		row += 1
		if not equal:
			problems += 1
		if peak >= 1.0 or peak <= 0.0:
			problems += 1
			print("CUE_PROBLEM %s: peak %s" % [key, peak])
		var loop_text: String = "no"
		if cue.loop:
			loop_text = "hold %.2f s, tremolo %.1f Hz x %.2f" % [cue.hold_seconds, cue.tremolo_hz,
					cue.tremolo_depth]
		print("| %s | %s | %s | %.3f | %s | %d | %d | %.4f | %.2f | %.2f | `%s` | %s |" % [key,
				cue.event_note, AudioCue.Priority.keys()[cue.priority],
				float(samples) / float(rate), loop_text, samples, rate, peak, dbfs,
				dbfs + cue.volume_db, hash_text, "yes" if equal else "NO"])
	print("CUE_SET streams=%d digest=%s build_usec_1=%d build_usec_2=%d" % [first.keys().size(),
			digest.finish().hex_encode(), first.get_build_usec(), second.get_build_usec()])
	print("CUE_SET_FIRST streams=%d digest=%s" % [mini(PHASE_02_STREAMS, first.keys().size()),
			first_digest.finish().hex_encode()])
	print("CUE_RESULT problems=%d" % problems)
	quit(0 if problems == 0 else 1)
