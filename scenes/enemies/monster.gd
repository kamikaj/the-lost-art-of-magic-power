extends CharacterBody2D

@export var max_hp: float = 30.0
@export var speed: float = 70.0
@export var bite_damage: float = 10.0       # obrażenia dla muru na gryz
@export var bite_interval: float = 0.8
@export var contact_damage: float = 8.0     # obrażenia dla gracza
@export var contact_interval: float = 1.0

const REPATH_TIME := 0.4

var hp: float

var _player: Player
var _nav: NavGrid
var _effects: BlockEffects
var _path: Array[Vector2i] = []
var _repath: float = 0.0
var _bite_cd: float = 0.0
var _contact_cd: float = 0.0
var _hurt: float = 0.0
var _time: float = 0.0

func _ready() -> void:
	hp = max_hp
	add_to_group("damageable")
	add_to_group("enemy")
	collision_layer = 2    # nie blokuje gracza
	collision_mask = 1     # zderza się z murami
	motion_mode = MOTION_MODE_FLOATING

	var shape := CollisionShape2D.new()
	var circle := CircleShape2D.new()
	circle.radius = 6.0
	shape.shape = circle
	add_child(shape)

	_player = get_tree().get_first_node_in_group("player") as Player
	_nav = get_tree().get_first_node_in_group("nav_grid") as NavGrid
	_effects = get_tree().get_first_node_in_group("block_effects") as BlockEffects

func _physics_process(delta: float) -> void:
	if _player == null or _nav == null:
		return
	_time += delta
	_hurt = maxf(0.0, _hurt - delta)
	_bite_cd -= delta
	_contact_cd -= delta
	_repath -= delta
	queue_redraw()

	var to_player := _player.global_position - global_position

	# Dotarł do gracza: atakuje
	if to_player.length() < 14.0:
		velocity = Vector2.ZERO
		if _contact_cd <= 0.0:
			_player.take_damage(contact_damage)
			_contact_cd = contact_interval
		return

	# Wyznacz trasę
	var cell := _nav.world_to_cell(global_position)
	var idx := _path.find(cell)
	if _repath <= 0.0 or idx == -1:
		_repath = REPATH_TIME
		_path = _nav.find_path(cell, _nav.world_to_cell(_player.global_position))
		idx = _path.find(cell)

	var dir := to_player.normalized()   # awaryjnie: prosto na gracza
	if idx != -1 and idx + 1 < _path.size():
		var next := _path[idx + 1]
		if _nav.is_wall(next):
			# Mur na drodze: gryź
			velocity = Vector2.ZERO
			if _bite_cd <= 0.0 and _effects != null:
				_effects.damage_cell(next, bite_damage)
				_bite_cd = bite_interval
				_repath = 0.0
			return
		dir = (_nav.cell_center(next) - global_position).normalized()

	velocity = dir * speed
	move_and_slide()

func take_damage(amount: float) -> void:
	hp -= amount
	_hurt = 0.15
	if hp <= 0.0:
		EventBus.enemy_died.emit(self)
		queue_free()

func _draw() -> void:
	var body := Color.WHITE if _hurt > 0.0 else Color(0.45, 0.15, 0.55)
	draw_circle(Vector2.ZERO, 7.0, body)
	draw_circle(Vector2(-2.5, -1.5), 1.5, Color.YELLOW)
	draw_circle(Vector2(2.5, -1.5), 1.5, Color.YELLOW)
	draw_rect(Rect2(-8, -14, 16, 2), Color(0, 0, 0, 0.4))
	draw_rect(Rect2(-8, -14, 16.0 * hp / max_hp, 2), Color.RED)
