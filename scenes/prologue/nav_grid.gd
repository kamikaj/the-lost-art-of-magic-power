class_name NavGrid
extends Node

const REGION := Rect2i(-40, -40, 80, 80)   # obszar nawigacji w kafelkach (±640 px)
const WALL_COST := 12.0
const FIRE_COST := 4.0

var layer: TileMapLayer
var grid := AStarGrid2D.new()
var _walls: Dictionary = {}

func _ready() -> void:
	add_to_group("nav_grid")
	layer = get_parent().get_node_or_null("DrawLayer") as TileMapLayer
	if layer == null:
		push_error("NavGrid: brak DrawLayer w rodzicu.")
		return
	grid.region = REGION
	grid.cell_size = Vector2(16, 16)
	grid.diagonal_mode = AStarGrid2D.DIAGONAL_MODE_NEVER
	grid.update()
	EventBus.block_placed.connect(_on_placed)
	EventBus.block_removed.connect(_on_removed)

func _on_placed(cell: Vector2i, id: StringName) -> void:
	var data := BlockDB.get_by_id(id)
	if data == null or not grid.is_in_boundsv(cell):
		return
	var weight := 1.0
	if data.solid:
		weight = WALL_COST
		_walls[cell] = true
	else:
		_walls.erase(cell)
		if data.damage_per_sec > 0.0:
			weight = FIRE_COST
	grid.set_point_weight_scale(cell, weight)

func _on_removed(cell: Vector2i) -> void:
	_walls.erase(cell)
	if grid.is_in_boundsv(cell):
		grid.set_point_weight_scale(cell, 1.0)

func is_wall(cell: Vector2i) -> bool:
	return _walls.has(cell)

func world_to_cell(pos: Vector2) -> Vector2i:
	return layer.local_to_map(layer.to_local(pos))

func cell_center(cell: Vector2i) -> Vector2:
	return layer.to_global(layer.map_to_local(cell))

func find_path(from: Vector2i, to: Vector2i) -> Array[Vector2i]:
	if not grid.is_in_boundsv(from) or not grid.is_in_boundsv(to):
		return []
	return grid.get_id_path(from, to)
