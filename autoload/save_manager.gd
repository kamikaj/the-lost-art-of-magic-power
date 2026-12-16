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
	Inventory.reset_default()
	data["inventory"] = Inventory.to_array()
	save_current()

func load_slot(slot: int) -> void:
	data = get_slot_info(slot)
	current_slot = slot
	Inventory.from_array(data.get("inventory", []))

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

func store_progress(pos: Vector2, blocks: Array) -> void:
	if current_slot < 1:
		return
	data["player_pos"] = [pos.x, pos.y]
	data["blocks"] = blocks
	data["inventory"] = Inventory.to_array()
	save_current()

func has_progress() -> bool:
	return data.has("player_pos")

func get_player_pos() -> Vector2:
	var p: Array = data.get("player_pos", [0.0, 0.0])
	return Vector2(float(p[0]), float(p[1]))

func get_face() -> StringName:
	return StringName(data.get("face", "sunny"))

func set_face(id: StringName) -> void:
	data["face"] = String(id)

func is_face_unlocked(id: StringName) -> bool:
	var face := FaceDB.get_by_id(id)
	if face == null:
		return false
	var list: Array = data.get("unlocked_faces", [])
	return face.unlocked_by_default or (String(id) in list)

func unlock_face(id: StringName) -> void:
	var list: Array = data.get("unlocked_faces", [])
	if not (String(id) in list):
		list.append(String(id))
	data["unlocked_faces"] = list
