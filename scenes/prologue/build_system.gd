extends Node2D

const TILE_SIZE := 16
const RANGE_PX := 96.0   # zasięg rysowania = 6 kafelków

# Dane bloków. Później przeniesiemy je do zasobów .tres w data/
const BLOCKS := [
	{"id": &"wall",  "name": "Mur",          "color": Color(0.35, 0.35, 0.40), "solid": true},
	{"id": &"fire",  "name": "Ogień",        "color": Color(0.90, 0.25, 0.10), "solid": false},
	{"id": &"power", "name": "Koło mocy",    "color": Color(0.95, 0.78, 0.15), "solid": false},
]

var layer: TileMapLayer
var player: Player


var selected: int = 0
var _label: Label

func _ready() -> void:
	player = get_tree().get_first_node_in_group("player") as Player
	layer = get_parent().get_node_or_null("DrawLayer") as TileMapLayer
	if player == null or layer == null:
		push_error("BuildSystem: brak gracza (grupa 'player') albo węzła DrawLayer w rodzicu.")
		set_process(false)
		set_process_unhandled_input(false)
		return
	layer.tile_set = _build_tileset()
	_build_hud()
	_update_label()

# ---------- wejście ----------

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo:
		var index: int = event.keycode - KEY_1
		if index >= 0 and index < BLOCKS.size():
			selected = index
			_update_label()

func _process(_delta: float) -> void:
	var cell := _mouse_cell()
	if _in_range(cell):
		if Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT):
			_place(cell)
		elif Input.is_mouse_button_pressed(MOUSE_BUTTON_RIGHT):
			_remove(cell)
	queue_redraw()

# ---------- budowanie ----------

func _place(cell: Vector2i) -> void:
	var block: Dictionary = BLOCKS[selected]
	# Nie stawiaj muru pod graczem, żeby się nie zablokował
	if block.solid and _cell_center(cell).distance_to(player.global_position) < TILE_SIZE * 1.2:
		return
	if layer.get_cell_atlas_coords(cell) == Vector2i(selected, 0):
		return
	layer.set_cell(cell, 0, Vector2i(selected, 0))
	EventBus.block_placed.emit(cell, block.id)

func _remove(cell: Vector2i) -> void:
	if layer.get_cell_source_id(cell) == -1:
		return
	layer.erase_cell(cell)
	EventBus.block_removed.emit(cell)

# ---------- pomocnicze ----------

func _mouse_cell() -> Vector2i:
	return layer.local_to_map(layer.to_local(get_global_mouse_position()))

func _cell_center(cell: Vector2i) -> Vector2:
	return layer.to_global(layer.map_to_local(cell))

func _in_range(cell: Vector2i) -> bool:
	return _cell_center(cell).distance_to(player.global_position) <= RANGE_PX

# ---------- rysowanie podglądu ----------

func _draw() -> void:
	if player == null or layer == null:
		return
	var center := to_local(player.global_position)
	draw_arc(center, RANGE_PX, 0.0, TAU, 64, Color(0, 0, 0, 0.35), 1.5)

	var cell := _mouse_cell()
	var pos := to_local(_cell_center(cell)) - Vector2(TILE_SIZE, TILE_SIZE) / 2.0
	var rect := Rect2(pos, Vector2(TILE_SIZE, TILE_SIZE))
	var ok := _in_range(cell)
	var color: Color = BLOCKS[selected].color if ok else Color(0, 0, 0, 0.2)
	color.a = 0.5
	draw_rect(rect, color)
	draw_rect(rect, Color(0, 0, 0, 0.6) if ok else Color(0, 0, 0, 0.2), false, 1.0)

# ---------- TileSet w kodzie ----------

func _build_tileset() -> TileSet:
	var tile_set := TileSet.new()
	tile_set.tile_size = Vector2i(TILE_SIZE, TILE_SIZE)
	tile_set.add_physics_layer()

	var image := Image.create(TILE_SIZE * BLOCKS.size(), TILE_SIZE, false, Image.FORMAT_RGBA8)
	for i in BLOCKS.size():
		var c: Color = BLOCKS[i].color
		image.fill_rect(Rect2i(i * TILE_SIZE, 0, TILE_SIZE, TILE_SIZE), c.darkened(0.35))
		image.fill_rect(Rect2i(i * TILE_SIZE + 1, 1, TILE_SIZE - 2, TILE_SIZE - 2), c)

	var source := TileSetAtlasSource.new()
	source.texture = ImageTexture.create_from_image(image)
	source.texture_region_size = Vector2i(TILE_SIZE, TILE_SIZE)
	for i in BLOCKS.size():
		source.create_tile(Vector2i(i, 0))
	tile_set.add_source(source, 0)

	var half := TILE_SIZE / 2.0
	for i in BLOCKS.size():
		if BLOCKS[i].solid:
			var data := source.get_tile_data(Vector2i(i, 0), 0)
			data.add_collision_polygon(0)
			data.set_collision_polygon_points(0, 0, PackedVector2Array([
				Vector2(-half, -half), Vector2(half, -half),
				Vector2(half, half), Vector2(-half, half)]))
	return tile_set

# ---------- HUD ----------

func _build_hud() -> void:
	var canvas := CanvasLayer.new()
	add_child(canvas)
	_label = Label.new()
	_label.position = Vector2(8, 8)
	_label.add_theme_color_override("font_color", Color.BLACK)
	canvas.add_child(_label)

func _update_label() -> void:
	var parts: PackedStringArray = []
	for i in BLOCKS.size():
		var mark := ">" if i == selected else " "
		parts.append("%s[%d] %s" % [mark, i + 1, BLOCKS[i].name])
	_label.text = "  ".join(parts) + "\nLPM: buduj   PPM: usuń"
