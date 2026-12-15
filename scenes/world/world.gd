extends Node2D

const TILE_SIZE := 32
const MAP_SIZE := Vector2i(64, 64)
const SOURCE_ID := 0
const GRASS := Vector2i(0, 0)
const WALL := Vector2i(1, 0)

@export var map_seed: int = 12345
@export var wall_chance: float = 0.04

@onready var ground: TileMapLayer = $Ground
@onready var player: Player = $Player

func _ready() -> void:
	ground.tile_set = _build_placeholder_tileset()
	_generate_map()

func _generate_map() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = map_seed
	var center := MAP_SIZE / 2
	for x in MAP_SIZE.x:
		for y in MAP_SIZE.y:
			var cell := Vector2i(x, y)
			var is_border := x == 0 or y == 0 or x == MAP_SIZE.x - 1 or y == MAP_SIZE.y - 1
			var near_spawn := cell.distance_to(center) < 4.0
			var is_wall := is_border or (not near_spawn and rng.randf() < wall_chance)
			ground.set_cell(cell, SOURCE_ID, WALL if is_wall else GRASS)
	player.global_position = ground.map_to_local(center)

func _build_placeholder_tileset() -> TileSet:
	var tile_set := TileSet.new()
	tile_set.tile_size = Vector2i(TILE_SIZE, TILE_SIZE)
	tile_set.add_physics_layer()

	var base_colors := [Color(0.18, 0.45, 0.22), Color(0.35, 0.35, 0.4)]
	var light_colors := [Color(0.25, 0.6, 0.3), Color(0.5, 0.5, 0.55)]
	var image := Image.create(TILE_SIZE * 2, TILE_SIZE, false, Image.FORMAT_RGBA8)
	for i in 2:
		image.fill_rect(Rect2i(i * TILE_SIZE, 0, TILE_SIZE, TILE_SIZE), base_colors[i])
		image.fill_rect(Rect2i(i * TILE_SIZE + 1, 1, TILE_SIZE - 2, TILE_SIZE - 2), light_colors[i])

	var source := TileSetAtlasSource.new()
	source.texture = ImageTexture.create_from_image(image)
	source.texture_region_size = Vector2i(TILE_SIZE, TILE_SIZE)
	source.create_tile(GRASS)
	source.create_tile(WALL)
	tile_set.add_source(source, SOURCE_ID)

	var half := TILE_SIZE / 2.0
	var data := source.get_tile_data(WALL, 0)
	data.add_collision_polygon(0)
	data.set_collision_polygon_points(0, 0, PackedVector2Array([
		Vector2(-half, -half), Vector2(half, -half),
		Vector2(half, half), Vector2(-half, half)
	]))
	return tile_set
