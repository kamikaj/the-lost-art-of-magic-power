class_name ItemData
extends Resource

@export var id: StringName
@export var display_name: String = ""
@export var description: String = ""
@export var icon: Texture2D
@export var max_stack: int = 1
@export var slot_type: StringName = &"any"   # &"head" = można założyć na głowę
