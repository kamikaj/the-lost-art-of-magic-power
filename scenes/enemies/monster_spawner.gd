extends Node

const MonsterScript := preload("res://scenes/enemies/monster.gd")

@export var spawn_interval: float = 8.0
@export var max_alive: int = 5
@export var spawn_distance: float = 220.0

var _timer: float = 3.0
var _player: Player
var _nav: NavGrid

func _ready() -> void:
	_player = get_tree().get_first_node_in_group("player") as Player
	_nav = get_tree().get_first_node_in_group("nav_grid") as NavGrid

func _process(delta: float) -> void:
	if _player == null:
		return
	_timer -= delta
	if _timer <= 0.0:
		_timer = spawn_interval
		spawn()

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_M:
		spawn()

func spawn() -> void:
	if _player == null:
		return
	if get_tree().get_nodes_in_group("enemy").size() >= max_alive:
		return
	for i in 10:
		var pos := _player.global_position + Vector2.from_angle(randf() * TAU) * spawn_distance
		if _nav != null and _nav.is_wall(_nav.world_to_cell(pos)):
			continue
		var monster := CharacterBody2D.new()
		monster.set_script(MonsterScript)
		get_parent().add_child(monster)
		monster.global_position = pos
		return
