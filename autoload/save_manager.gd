extends Node

const MAX_SLOTS := 3

var current_slot: int = -1
var data: Dictionary = {}

func _path(slot: int) -> String:
	return "user://save_%d.json" % slot

func slot_exists(slot: int) -> bool:
	return FileAccess.file_exists(_path(slot))

func get_slot_info(slot: int) -> Dictionary:
	if not slot_exists(slot):
		return {}
	var file := FileAccess.open(_path(slot), FileAccess.READ)
	var parsed = JSON.parse_string(file.get_as_text())
	return parsed if parsed is Dictionary else {}

func create_slot(slot: int) -> void:
	data = {
		"created": Time.get_datetime_string_from_system(false, true),
		"stage": "prologue",
		"alignment": 0.0,
		"play_time": 0.0,
	}
	current_slot = slot
	save_current()

func load_slot(slot: int) -> void:
	data = get_slot_info(slot)
	current_slot = slot

func save_current() -> void:
	if current_slot < 1:
		return
	var file := FileAccess.open(_path(current_slot), FileAccess.WRITE)
	file.store_string(JSON.stringify(data, "\t"))

func delete_slot(slot: int) -> void:
	if slot_exists(slot):
		DirAccess.remove_absolute(_path(slot))
	if current_slot == slot:
		current_slot = -1
		data = {}
