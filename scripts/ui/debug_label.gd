extends Label

func _ready() -> void:
	EventBus.player_moved.connect(_on_player_moved)

func _on_player_moved(pos: Vector2) -> void:
	text = "Pozycja: %d, %d" % [pos.x, pos.y]
