class_name BlockDB
extends RefCounted

static var _list: Array[BlockData] = []

static func all() -> Array[BlockData]:
	if _list.is_empty():
		_list.append(_make({
			"id": &"wall", "display_name": "Mur",
			"color": Color(0.35, 0.35, 0.40),
			"cost": 3.0, "solid": true, "max_hp": 60.0,
		}))
		_list.append(_make({
			"id": &"fire", "display_name": "Ogień",
			"color": Color(0.90, 0.25, 0.10),
			"cost": 2.0, "damage_per_sec": 10.0, "lifetime": 3.0,
		}))
		_list.append(_make({
			"id": &"power", "display_name": "Koło mocy",
			"color": Color(0.95, 0.78, 0.15),
			"cost": 5.0, "enclosure": true,
			"heal_per_sec": 3.0, "speed_bonus": 0.2, "mana_regen_bonus": 2.0,
		}))
	return _list

static func get_by_id(id: StringName) -> BlockData:
	for block in all():
		if block.id == id:
			return block
	return null

static func _make(props: Dictionary) -> BlockData:
	var block := BlockData.new()
	for key in props:
		block.set(key, props[key])
	return block

static func index_of(id: StringName) -> int:
	var list := all()
	for i in list.size():
		if list[i].id == id:
			return i
	return -1
