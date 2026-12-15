class_name Player
extends CharacterBody2D

@export var speed: float = 250.0

var facing: Vector2 = Vector2.DOWN
var _last_position: Vector2

func _ready() -> void:
	_last_position = global_position

func _physics_process(_delta: float) -> void:
	var direction := Input.get_vector("move_left", "move_right", "move_up", "move_down")
	velocity = direction * speed
	if direction != Vector2.ZERO:
		facing = direction
	move_and_slide()

	if global_position != _last_position:
		_last_position = global_position
		EventBus.player_moved.emit(global_position)
