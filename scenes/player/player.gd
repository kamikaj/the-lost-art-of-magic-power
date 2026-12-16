class_name Player
extends CharacterBody2D

@export var speed: float = 300.0
@export var bob_height: float = 3.0
@export var bob_speed: float = 4.0
@export var max_hp: float = 100.0

@onready var visual: Node2D = $Visual
@onready var sprite: Sprite2D = $Visual/Sprite2D

var hp: float
var speed_multiplier: float = 1.0
var facing: Vector2 = Vector2.DOWN

var _time: float = 0.0
var _last_position: Vector2
var _empowered: bool = false
var _hurt_timer: float = 0.0
var _dead: bool = false

func _ready() -> void:
	add_to_group("player")
	add_to_group("damageable")
	hp = max_hp
	_last_position = global_position
	EventBus.buffs_changed.connect(func(s: float, _m: float): speed_multiplier = s)
	EventBus.player_health_changed.emit(roundi(hp), roundi(max_hp))
	apply_face(SaveManager.get_face())
	EventBus.face_changed.connect(apply_face)
	
func apply_face(id: StringName) -> void:
	var face := FaceDB.get_by_id(id)
	if face != null and face.texture != null:
		sprite.texture = face.texture

func _physics_process(delta: float) -> void:
	if _dead:
		return
	var direction := Input.get_vector("move_left", "move_right", "move_up", "move_down")
	velocity = direction * speed * speed_multiplier
	if direction != Vector2.ZERO:
		facing = direction
	if direction.x != 0.0:
		visual.scale.x = signf(direction.x)
	move_and_slide()

	_time += delta
	visual.position.y = sin(_time * bob_speed) * bob_height
	_update_tint(delta)

	if global_position != _last_position:
		_last_position = global_position
		EventBus.player_moved.emit(global_position)

# ---------- zdrowie ----------

func take_damage(amount: float) -> void:
	if _dead:
		return
	hp = maxf(0.0, hp - amount)
	_hurt_timer = 0.35
	EventBus.player_health_changed.emit(roundi(hp), roundi(max_hp))
	if hp <= 0.0:
		_dead = true
		velocity = Vector2.ZERO
		EventBus.player_died.emit()

func heal(amount: float) -> void:
	if _dead: return
	if hp >= max_hp:
		return
	hp = minf(max_hp, hp + amount)
	EventBus.player_health_changed.emit(roundi(hp), roundi(max_hp))

func set_empowered(value: bool) -> void:
	_empowered = value

# ---------- kolor ----------

func _update_tint(delta: float) -> void:
	_hurt_timer = maxf(0.0, _hurt_timer - delta)
	var blink := 0.5 + 0.5 * sin(_time * 12.0)
	if _hurt_timer > 0.0:
		visual.modulate = Color.WHITE.lerp(Color(1.0, 0.2, 0.2), 0.4 + 0.6 * blink)
	elif _empowered:
		visual.modulate = Color.WHITE.lerp(Color(1.0, 0.9, 0.2), blink)
	else:
		visual.modulate = Color.WHITE
