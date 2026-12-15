extends Node2D

const DEFAULT_CLEAR := Color(0.3, 0.3, 0.3)

func _ready() -> void:
	RenderingServer.set_default_clear_color(Color.WHITE)
	GameState.change_state(GameState.State.DREAM)

func _exit_tree() -> void:
	RenderingServer.set_default_clear_color(DEFAULT_CLEAR)
