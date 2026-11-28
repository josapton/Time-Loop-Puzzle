extends Node

## Global save & progression manager tracking unlocked chambers, par ratings, and best runs.

const SAVE_PATH := "user://save_data.json"

const CHAMBERS: Array[Dictionary] = [
	{
		"id": "chamber_1",
		"number": 1,
		"title": "ECHO DASAR",
		"subtitle": "Sinkronisasi sakelar & pintu pertama",
		"scene": "res://scenes/levels/Chamber1.tscn",
		"par_clones": 1
	},
	{
		"id": "chamber_2",
		"number": 2,
		"title": "ROKET MANUSIA",
		"subtitle": "Lompatan tangga di atas kepala klon",
		"scene": "res://scenes/levels/Chamber2.tscn",
		"par_clones": 1
	},
	{
		"id": "chamber_3",
		"number": 3,
		"title": "MASSA TEMPORAL",
		"subtitle": "Balok terikat waktu menembus laser",
		"scene": "res://scenes/levels/Chamber3.tscn",
		"par_clones": 1
	},
	{
		"id": "chamber_4",
		"number": 4,
		"title": "ANYAMAN WAKTU",
		"subtitle": "Estafet dua klon melewati dua gerbang laser",
		"scene": "res://scenes/levels/Chamber4.tscn",
		"par_clones": 2
	},
	{
		"id": "chamber_5",
		"number": 5,
		"title": "PARADOKS MASTER",
		"subtitle": "Balok, gerbang laser, dan tebing tinggi",
		"scene": "res://scenes/levels/Chamber5.tscn",
		"par_clones": 2
	},
	{
		"id": "chamber_6",
		"number": 6,
		"title": "LIFT & TUAS",
		"subtitle": "Tuas pengunci dan lift pengangkut temporal",
		"scene": "res://scenes/levels/Chamber6.tscn",
		"par_clones": 2
	},
	{
		"id": "chamber_7",
		"number": 7,
		"title": "PERISAI CAHAYA",
		"subtitle": "Pantulkan sinar laser dengan perisai klon [E]",
		"scene": "res://scenes/levels/Chamber7.tscn",
		"par_clones": 2
	}
]

var unlocked_index: int = 0
var chamber_records: Dictionary = {}

func _ready() -> void:
	load_save()

func load_save() -> void:
	if not FileAccess.file_exists(SAVE_PATH):
		unlocked_index = 0
		chamber_records = {}
		return
	var file := FileAccess.open(SAVE_PATH, FileAccess.READ)
	if file == null:
		return
	var text := file.get_as_text()
	file.close()
	var parsed: Variant = JSON.parse_string(text)
	if typeof(parsed) == TYPE_DICTIONARY:
		var data := parsed as Dictionary
		unlocked_index = clampi(int(data.get("unlocked_index", 0)), 0, CHAMBERS.size() - 1)
		var recs: Variant = data.get("records", {})
		if typeof(recs) == TYPE_DICTIONARY:
			chamber_records = recs as Dictionary

func save_to_disk() -> void:
	var file := FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if file == null:
		return
	var payload := {
		"unlocked_index": unlocked_index,
		"records": chamber_records
	}
	file.store_string(JSON.stringify(payload, "\t"))
	file.close()

func reset_save() -> void:
	unlocked_index = 0
	chamber_records.clear()
	save_to_disk()

func is_chamber_unlocked(index: int) -> bool:
	return index <= unlocked_index

func get_chamber_index_by_scene(scene_path: String) -> int:
	for i in range(CHAMBERS.size()):
		if CHAMBERS[i]["scene"] == scene_path:
			return i
	return -1

func get_par_clones_for_scene(scene_path: String) -> int:
	var idx := get_chamber_index_by_scene(scene_path)
	if idx >= 0:
		return int(CHAMBERS[idx]["par_clones"])
	return 2

func get_chamber_stats(chamber_id: String) -> Dictionary:
	if chamber_records.has(chamber_id):
		return chamber_records[chamber_id] as Dictionary
	return {}

func calculate_stars(clones_used: int, par_clones: int) -> int:
	if clones_used <= par_clones:
		return 3
	elif clones_used <= par_clones + 1:
		return 2
	return 1

func record_chamber_clear(scene_path: String, clones_used: int, cycles_count: int, elapsed_time: float) -> Dictionary:
	var idx := get_chamber_index_by_scene(scene_path)
	if idx < 0:
		return {"stars": 3, "par_clones": clones_used, "is_new_best": false}
	var info := CHAMBERS[idx]
	var cid: String = info["id"]
	var par_clones: int = int(info["par_clones"])
	var stars := calculate_stars(clones_used, par_clones)

	if idx + 1 < CHAMBERS.size() and unlocked_index < idx + 1:
		unlocked_index = idx + 1

	var prev := get_chamber_stats(cid)
	var is_new_best := prev.is_empty()
	var best_stars: int = stars
	var best_clones: int = clones_used
	var best_cycles: int = cycles_count
	var best_time: float = elapsed_time

	if not prev.is_empty():
		var prev_stars := int(prev.get("stars", 1))
		var prev_clones := int(prev.get("best_clones", 99))
		var prev_time := float(prev.get("best_time", 9999.0))
		var prev_cycles := int(prev.get("best_cycles", 99))
		best_stars = maxi(prev_stars, stars)
		if clones_used < prev_clones or (clones_used == prev_clones and elapsed_time < prev_time):
			is_new_best = true
		best_clones = mini(prev_clones, clones_used)
		best_cycles = mini(prev_cycles, cycles_count)
		best_time = minf(prev_time, elapsed_time)

	chamber_records[cid] = {
		"completed": true,
		"stars": best_stars,
		"best_clones": best_clones,
		"best_cycles": best_cycles,
		"best_time": snappedf(best_time, 0.01)
	}
	save_to_disk()
	return {
		"stars": stars,
		"par_clones": par_clones,
		"is_new_best": is_new_best
	}
