class_name FaceData
extends Resource

@export var id: StringName
@export var display_name: String = ""
@export var texture: Texture2D
@export var unlocked_by_default: bool = false
@export var unlock_hint: String = ""
@export var boost_text: String = "Brak bonusu"
@export var boosts: Dictionary = {}   # np. {"speed": 0.1}, dodasz później
