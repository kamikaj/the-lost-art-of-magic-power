class_name BlockData
extends Resource

@export var id: StringName
@export var display_name: String = ""
@export var color: Color = Color.WHITE
@export var cost: float = 1.0
@export var solid: bool = false
@export var max_hp: float = 0.0            # 0 = niezniszczalny
@export var damage_per_sec: float = 0.0    # obrażenia dla stojących w bloku
@export var speed_bonus: float = 0.0       # +0.3 = +30% prędkości gracza
@export var mana_regen_bonus: float = 0.0  # +2.0 = regeneracja x3

@export var enclosure: bool = false      # działa tylko, gdy gracz jest otoczony tym blokiem
@export var heal_per_sec: float = 0.0    # leczenie gracza w środku

@export var lifetime: float = 0.0   # sekundy do zniknięcia, 0 = trwały
