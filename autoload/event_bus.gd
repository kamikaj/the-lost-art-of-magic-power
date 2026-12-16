extends Node

signal player_moved(position: Vector2)
signal player_health_changed(current: int, maximum: int)
signal mana_changed(current: float, maximum: float)
signal alignment_changed(value: float) # -1 ciemna ... +1 jasna

signal block_placed(cell: Vector2i, block_id: StringName)
signal block_removed(cell: Vector2i)

signal enemy_died(enemy: Node)
signal game_state_changed(new_state: int)

signal buffs_changed(speed_mult: float, mana_regen_mult: float)

signal player_died

signal face_changed(id: StringName)
signal save_requested

signal inventory_changed
signal hotbar_selected(index: int)
