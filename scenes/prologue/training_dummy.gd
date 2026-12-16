extends Node2D

@export var max_hp: float = 100.0
var hp: float

func _ready() -> void:
	hp = max_hp
	add_to_group("damageable")

func take_damage(amount: float) -> void:
	hp = maxf(0.0, hp - amount)
	queue_redraw()
	if hp <= 0.0:
		queue_free()

func _draw() -> void:
	draw_circle(Vector2.ZERO, 8.0, Color(0.5, 0.2, 0.6))
	draw_rect(Rect2(-10, -16, 20, 3), Color(0, 0, 0, 0.4))
	draw_rect(Rect2(-10, -16, 20.0 * hp / max_hp, 3), Color.RED)
