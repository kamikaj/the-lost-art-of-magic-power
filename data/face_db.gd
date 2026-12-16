class_name FaceDB
extends RefCounted

static var _list: Array[FaceData] = []

static func all() -> Array[FaceData]:
	if _list.is_empty():
		_add(&"sunny", "Sunny", preload("res://assets/sprites/sunny.png"), true, "")
		_add(&"marsy", "Marsy", preload("res://assets/sprites/marsy.png"), true, "")
		_add(&"moon", "Moon", preload("res://assets/sprites/moon.png"), false, "Wkrótce")
		_add(&"pluto", "Pluto", preload("res://assets/sprites/pluto.png"), false, "Wkrótce")
		_add(&"earthy", "Earthy", preload("res://assets/sprites/earthy.png"), false, "Wkrótce")
		_add(&"merkury", "Merkury", preload("res://assets/sprites/merkury.png"), false, "Wkrótce")
	return _list

static func get_by_id(id: StringName) -> FaceData:
	for face in all():
		if face.id == id:
			return face
	return null

static func _add(id: StringName, display_name: String, texture: Texture2D, unlocked: bool, hint: String) -> void:
	var face := FaceData.new()
	face.id = id
	face.display_name = display_name
	face.texture = texture
	face.unlocked_by_default = unlocked
	face.unlock_hint = hint
	_list.append(face)
