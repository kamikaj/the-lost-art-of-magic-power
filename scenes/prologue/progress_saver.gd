extends Node

var _player: Player
var _effects: BlockEffects
var _dead: bool = false

func _ready() -> void:
	_player = get_tree().get_first_node_in_group("player") as Player
	_effects = get_tree().get_first_node_in_group("block_effects") as BlockEffects
	EventBus.player_died.connect(func(): _dead = true)
	EventBus.save_requested.connect(save)
	await get_tree().process_frame
	_load_progress()

func _load_progress() -> void:
	if _player == null or _effects == null or not SaveManager.has_progress():
		return
	_player.global_position = SaveManager.get_player_pos()
	var cam := _player.get_node_or_null("Camera2D") as Camera2D
	if cam:
		cam.reset_smoothing()
	_effects.import_blocks(SaveManager.data.get("blocks", []))

func _process(delta: float) -> void:
	if _dead or _player == null:
		return
	# czas gry liczy się tylko poza pauzą
	SaveManager.data["play_time"] = float(SaveManager.data.get("play_time", 0.0)) + delta

func save() -> void:
	if _dead or _player == null or _effects == null:
		return
	SaveManager.store_progress(_player.global_position, _effects.export_blocks())

func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_CLOSE_REQUEST:
		save()
