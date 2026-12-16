#class_name Player
extends CharacterBody2D

@export var speed: float = 300.0
@export var bob_height: float = 3.0
@export var bob_speed: float = 4.0

@onready var visual: Node2D = $Visual

var facing: Vector2 = Vector2.DOWN
var _time: float = 0.0
var _last_position: Vector2

func _ready() -> void:
	add_to_group("player")
	_last_position = global_position

func _physics_process(delta: float) -> void:
	var direction := Input.get_vector("move_left", "move_right", "move_up", "move_down")
	velocity = direction * speed
	if direction != Vector2.ZERO:
		facing = direction
	if direction.x != 0.0:
		visual.scale.x = signf(direction.x)
	move_and_slide()

	_time += delta
	visual.position.y = sin(_time * bob_speed) * bob_height

	if global_position != _last_position:
		_last_position = global_position
		EventBus.player_moved.emit(global_position)
