class_name BlockEffects
extends Node

const TICK := 0.25
const MAX_RADIUS := 8            # największy możliwy pierścień (w kafelkach)
const DIAGONAL_LEAK := true      # true: pierścień musi być szczelny także po skosie
								 # false: wystarczą 4 kafelki (góra, dół, lewo, prawo)

const DIRS_4: Array[Vector2i] = [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]
const DIRS_8: Array[Vector2i] = [
	Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1),
	Vector2i(1, 1), Vector2i(1, -1), Vector2i(-1, 1), Vector2i(-1, -1)]

var layer: TileMapLayer
var player: Player

var _blocks: Dictionary = {}   # Vector2i -> BlockData
var _hp: Dictionary = {}       # Vector2i -> float
var _life: Dictionary = {}     # Vector2i -> pozostały czas życia
var _acc: float = 0.0
var _speed_mult: float = 1.0
var _regen_mult: float = 1.0

func _ready() -> void:
	add_to_group("block_effects")
	layer = get_parent().get_node_or_null("DrawLayer") as TileMapLayer
	player = get_tree().get_first_node_in_group("player") as Player
	if layer == null or player == null:
		push_error("BlockEffects: brak DrawLayer albo gracza (grupa 'player').")
		set_physics_process(false)
		return
	EventBus.block_placed.connect(_on_placed)
	EventBus.block_removed.connect(_on_removed)

func _on_placed(cell: Vector2i, id: StringName) -> void:
	var data := BlockDB.get_by_id(id)
	if data == null:
		return
	_blocks[cell] = data
	if data.max_hp > 0.0:
		_hp[cell] = data.max_hp
	else:
		_hp.erase(cell)
		
	if data.lifetime > 0.0:
		_life[cell] = data.lifetime
	else:
		_life.erase(cell)

func _on_removed(cell: Vector2i) -> void:
	_blocks.erase(cell)
	_hp.erase(cell)
	_life.erase(cell)

# Wywołuj z potworów, gdy atakują mur
func damage_cell(cell: Vector2i, amount: float) -> void:
	if not _hp.has(cell):
		return
	_hp[cell] -= amount
	if _hp[cell] <= 0.0:
		layer.erase_cell(cell)
		EventBus.block_removed.emit(cell)

func _physics_process(delta: float) -> void:
	_expire_blocks(delta)
	_acc += delta
	if _acc < TICK:
		return
	_acc -= TICK
	_apply_damage()
	_apply_aura()

func _expire_blocks(delta: float) -> void:
	for cell in _life.keys():
		_life[cell] -= delta
		if _life[cell] <= 0.0:
			layer.erase_cell(cell)
			EventBus.block_removed.emit(cell)   # sprząta słowniki, nawigację i resztę

func _cell_of(node: Node2D) -> Vector2i:
	return layer.local_to_map(layer.to_local(node.global_position))

# ---------- ogień ----------

func _apply_damage() -> void:
	for node in get_tree().get_nodes_in_group("damageable"):
		var data: BlockData = _blocks.get(_cell_of(node))
		if data and data.damage_per_sec > 0.0 and node.has_method("take_damage"):
			node.take_damage(data.damage_per_sec * TICK)

# ---------- koło mocy ----------

func _apply_aura() -> void:
	var aura := _find_aura(_cell_of(player))
	player.set_empowered(aura != null)

	var speed := 1.0
	var regen := 1.0
	if aura:
		player.heal(aura.heal_per_sec * TICK)
		speed += aura.speed_bonus
		regen += aura.mana_regen_bonus

	if not is_equal_approx(speed, _speed_mult) or not is_equal_approx(regen, _regen_mult):
		_speed_mult = speed
		_regen_mult = regen
		EventBus.buffs_changed.emit(speed, regen)

# Zwraca blok-aurę, którym gracz jest otoczony (albo null)
func _find_aura(origin: Vector2i) -> BlockData:
	for block in BlockDB.all():
		if block.enclosure and _is_enclosed_by(origin, block.id):
			return block
	return null

func _is_enclosed_by(origin: Vector2i, id: StringName) -> bool:
	if _is_block(origin, id):
		return false   # stoisz na kole mocy, a nie w jego środku
	var dirs := DIRS_8 if DIAGONAL_LEAK else DIRS_4
	var visited := {origin: true}
	var stack: Array[Vector2i] = [origin]
	while not stack.is_empty():
		var current: Vector2i = stack.pop_back()
		for d in dirs:
			var next: Vector2i = current + d
			if visited.has(next) or _is_block(next, id):
				continue
			if absi(next.x - origin.x) > MAX_RADIUS or absi(next.y - origin.y) > MAX_RADIUS:
				return false   # rozlewanie uciekło, więc pierścień ma dziurę
			visited[next] = true
			stack.append(next)
	return true

func _is_block(cell: Vector2i, id: StringName) -> bool:
	var data: BlockData = _blocks.get(cell)
	return data != null and data.id == id
	
# Trwałe bloki do zapisu (ogień pomijamy, bo znika sam)
func export_blocks() -> Array:
	var out: Array = []
	for cell in _blocks:
		var data: BlockData = _blocks[cell]
		if data.lifetime > 0.0:
			continue
		out.append([cell.x, cell.y, String(data.id)])
	return out

func import_blocks(entries: Array) -> void:
	for e in entries:
		var cell := Vector2i(int(e[0]), int(e[1]))
		var id := StringName(e[2])
		var index := BlockDB.index_of(id)
		if index == -1:
			continue
		layer.set_cell(cell, 0, Vector2i(index, 0))
		EventBus.block_placed.emit(cell, id)
