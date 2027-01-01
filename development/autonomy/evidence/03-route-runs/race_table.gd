extends SceneTree
## Evidence reader of task 03-route-runs (not a test): prints the four-racer race of
## route_comparison.jsonl (the two `race` lines that tests/track_generation/route_comparison.gd
## wrote) as Markdown tables: the racers, every stretch of draft, and every route change with the
## rankings before and after it.
##   tools/dev/godot --headless -s res://development/autonomy/evidence/03-route-runs/race_table.gd

const SOURCE: String = "res://development/autonomy/evidence/03-route-runs/route_comparison.jsonl"


func _initialize() -> void:
	var text: String = FileAccess.get_file_as_string(SOURCE)
	if text.is_empty():
		print("RACE_TABLE_ERROR cannot read %s" % SOURCE)
		quit(1)
		return
	var found: int = 0
	for raw: String in text.split("\n", false):
		var parsed: Variant = JSON.parse_string(raw)
		if typeof(parsed) != TYPE_DICTIONARY or str((parsed as Dictionary).get("line", "")) != "race":
			continue
		found += 1
		_print_race(parsed as Dictionary)
	print("RACE_TABLE_SUMMARY races=%d" % found)
	quit(0 if found == 2 else 1)


func _print_race(race: Dictionary) -> void:
	var rate: int = int(race["rate"])
	print("")
	print("### %d ticks per second" % rate)
	print("")
	print("pass %s, repeat_equal %s, race_problems %s, problems %s, rank_ticks %d, rank_changes %d,"
			% [race["pass"], race["repeat_equal"], race["race_problems"], race["problems"],
			int(race["rank_ticks"]), int(race["rank_changes"])]
			+ " final_ranking %s, skill_log_dropped %d, hash_digest %s" % [race["final_ranking"],
			int(race["skill_log_dropped"]), race["hash_digest"]])
	print("")
	print("| Slot | Script | Routes | Finish tick + fraction | Seconds | Clean | Draft points"
			+ " | Ticks behind a rival of its route in range | Ticks with a rival of another route"
			+ " 2-8 m ahead by mapped progress | FLOW by source |")
	print("|---:|---|---|---|---:|---|---:|---:|---:|---|")
	for racer: Dictionary in race["racers"]:
		print("| %d | %s | %s | %d + %s | %.3f | %s | %d | %d | %d | %s |" % [int(racer["slot"]),
				racer["script"], _ints(racer["routes"]), int(racer["finish_tick"]),
				racer["finish_fraction"], float(racer["race_seconds"]), racer["clean"],
				int(racer["draft_points"]), int(racer["same_route_leader_ticks"]),
				int(racer["cross_route_ticks"]), JSON.stringify(racer["flow_by_source"], "", true)])
	print("")
	print("| Drafting slot | Route | Ticks | s from - to (m) | Leaders (slots) | Points |")
	print("|---:|---:|---|---|---|---:|")
	for stretch: Dictionary in race["draft_stretches"]:
		print("| %d | %d | %d-%d | %.2f - %.2f | %s | %d |" % [int(stretch["slot"]),
				int(stretch["route"]), int(stretch["from_tick"]), int(stretch["to_tick"]),
				float(stretch["from_s"]), float(stretch["to_s"]), _ints(stretch["leaders"]),
				int(stretch["points"])])
	print("")
	print("| Tick | Slot | Connector | Route (s m) before -> after | Progress gained | Of its"
			+ " movement | Stage | Ranking before | Ranking after | Pairs swapped |")
	print("|---:|---:|---|---|---:|---:|---:|---|---|---|")
	for change: Dictionary in race["route_changes"]:
		var swapped: PackedStringArray = PackedStringArray()
		for pair: Dictionary in change["swapped"]:
			swapped.append("%d passes %d (progress %.3f vs %.3f, stages %d/%d)" % [
					int(pair["now_ahead"]), int(pair["was_ahead"]),
					float(pair["progress_now_ahead"]), float(pair["progress_was_ahead"]),
					int(pair["stage_now_ahead"]), int(pair["stage_was_ahead"])])
		print("| %d | %d | %s | %d (%.2f) -> %d (%.2f) | %.6f | %.6f | %d | %s | %s | %s |" % [
				int(change["tick"]), int(change["slot"]), change["kind"],
				int(change["from_route"]), float(change["from_s"]), int(change["to_route"]),
				float(change["to_s"]), float(change["gained"]), float(change["of_movement"]),
				int(change["stage"]), _ints(change["ranking_before"]),
				_ints(change["ranking_after"]),
				"; ".join(swapped) if not swapped.is_empty() else "none"])


static func _ints(values: Variant) -> String:
	var parts: PackedStringArray = PackedStringArray()
	for value: Variant in values:
		parts.append(str(int(value)))
	return "[%s]" % ", ".join(parts)
