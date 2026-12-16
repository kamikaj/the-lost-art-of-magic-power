extends Node2D

const TILE_SIZE := 16
const RANGE_PX := 96.0

const MAX_MANA := 100.0
const REGEN_PER_SEC := 12.0
const REGEN_DELAY := 1.0
const REFUND_RATIO := 0.5

var blocks: Array[BlockData] = BlockDB.all()

var layer: TileMapLayer
var player: Player

var selected: int = 0
var mana: float = MAX_MANA
var _regen_mult: float = 1.0
var _regen_timer: float = 0.0
var _label: Label
var _mana_bar: ProgressBar
var _mana_text: Label
var _hp_bar: ProgressBar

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
	_set_mana(MAX_MANA)
	EventBus.buffs_changed.connect(func(_s: float, m: float): _regen_mult = m)

# ---------- wejście ----------

func _unhandled_input(event: InputEvent) -> void:
	if not _has_wand():
		return
	if event is InputEventKey and event.pressed and not event.echo:
		if event.keycode == KEY_Q:
			_cycle(-1)
		elif event.keycode == KEY_R:
			_cycle(1)
	elif event is InputEventMouseButton and event.pressed:
		if event.button_index == MOUSE_BUTTON_WHEEL_UP:
			_cycle(-1)
		elif event.button_index == MOUSE_BUTTON_WHEEL_DOWN:
			_cycle(1)

func _process(delta: float) -> void:
	_regenerate(delta)
	var wand := _has_wand()
	_label.visible = wand
	if wand:
		var cell := _mouse_cell()
		if _in_range(cell):
			if Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT):
				_place(cell)
			elif Input.is_mouse_button_pressed(MOUSE_BUTTON_RIGHT):
				_remove(cell)
	queue_redraw()

# ---------- mana ----------

func _regenerate(delta: float) -> void:
	if _regen_timer > 0.0:
		_regen_timer -= delta
		return
	if mana < MAX_MANA:
		_set_mana(minf(MAX_MANA, mana + REGEN_PER_SEC * _regen_mult * delta))

func _set_mana(value: float) -> void:
	mana = value
	_mana_bar.value = mana
	_mana_text.text = "Mana: %d / %d" % [roundi(mana), int(MAX_MANA)]
	EventBus.mana_changed.emit(mana, MAX_MANA)

func _can_afford(block: BlockData) -> bool:
	return mana >= block.cost

# ---------- budowanie ----------

func _place(cell: Vector2i) -> void:
	var block := blocks[selected]
	if block.solid and _cell_center(cell).distance_to(player.global_position) < TILE_SIZE * 1.2:
		return
	if layer.get_cell_atlas_coords(cell) == Vector2i(selected, 0):
		return
	if not _can_afford(block):
		return
	layer.set_cell(cell, 0, Vector2i(selected, 0))
	_regen_timer = REGEN_DELAY
	_set_mana(mana - block.cost)
	EventBus.block_placed.emit(cell, block.id)

func _remove(cell: Vector2i) -> void:
	if layer.get_cell_source_id(cell) == -1:
		return
	var index := layer.get_cell_atlas_coords(cell).x
	layer.erase_cell(cell)
	if index >= 0 and index < blocks.size():
		_set_mana(minf(MAX_MANA, mana + blocks[index].cost * REFUND_RATIO))
	EventBus.block_removed.emit(cell)

# ---------- pomocnicze ----------

func _mouse_cell() -> Vector2i:
	return layer.local_to_map(layer.to_local(get_global_mouse_position()))

func _cell_center(cell: Vector2i) -> Vector2:
	return layer.to_global(layer.map_to_local(cell))

func _in_range(cell: Vector2i) -> bool:
	return _cell_center(cell).distance_to(player.global_position) <= RANGE_PX

# ---------- podgląd ----------

func _draw() -> void:
	if player == null or layer == null:
		return
	if not _has_wand():
		return
	var center := to_local(player.global_position)
	draw_arc(center, RANGE_PX, 0.0, TAU, 64, Color(0, 0, 0, 0.35), 1.5)

	var cell := _mouse_cell()
	var pos := to_local(_cell_center(cell)) - Vector2(TILE_SIZE, TILE_SIZE) / 2.0
	var rect := Rect2(pos, Vector2(TILE_SIZE, TILE_SIZE))
	var block := blocks[selected]
	var ok := _in_range(cell)
	var color: Color
	if not ok:
		color = Color(0, 0, 0, 0.2)
	elif not _can_afford(block):
		color = Color(1, 0, 0, 0.5)
	else:
		color = block.color
		color.a = 0.5
	draw_rect(rect, color)
	draw_rect(rect, Color(0, 0, 0, 0.6) if ok else Color(0, 0, 0, 0.2), false, 1.0)

# ---------- TileSet w kodzie ----------

func _build_tileset() -> TileSet:
	var tile_set := TileSet.new()
	tile_set.tile_size = Vector2i(TILE_SIZE, TILE_SIZE)
	tile_set.add_physics_layer()

	var image := Image.create(TILE_SIZE * blocks.size(), TILE_SIZE, false, Image.FORMAT_RGBA8)
	for i in blocks.size():
		var c := blocks[i].color
		image.fill_rect(Rect2i(i * TILE_SIZE, 0, TILE_SIZE, TILE_SIZE), c.darkened(0.35))
		image.fill_rect(Rect2i(i * TILE_SIZE + 1, 1, TILE_SIZE - 2, TILE_SIZE - 2), c)

	var source := TileSetAtlasSource.new()
	source.texture = ImageTexture.create_from_image(image)
	source.texture_region_size = Vector2i(TILE_SIZE, TILE_SIZE)
	for i in blocks.size():
		source.create_tile(Vector2i(i, 0))
	tile_set.add_source(source, 0)

	var half := TILE_SIZE / 2.0
	for i in blocks.size():
		if blocks[i].solid:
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

	var box := VBoxContainer.new()
	box.position = Vector2(8, 8)
	canvas.add_child(box)

	_label = Label.new()
	_label.add_theme_color_override("font_color", Color.BLACK)
	box.add_child(_label)

	_mana_bar = ProgressBar.new()
	_mana_bar.min_value = 0.0
	_mana_bar.max_value = MAX_MANA
	_mana_bar.show_percentage = false
	_mana_bar.custom_minimum_size = Vector2(200, 14)
	var fill := StyleBoxFlat.new()
	fill.bg_color = Color(0.25, 0.45, 0.95)
	_mana_bar.add_theme_stylebox_override("fill", fill)
	box.add_child(_mana_bar)

	_mana_text = Label.new()
	_mana_text.add_theme_color_override("font_color", Color.BLACK)
	box.add_child(_mana_text)
	
	_hp_bar = ProgressBar.new()
	_hp_bar.max_value = player.max_hp
	_hp_bar.value = player.hp
	_hp_bar.show_percentage = false
	_hp_bar.custom_minimum_size = Vector2(200, 14)
	var hp_fill := StyleBoxFlat.new()
	hp_fill.bg_color = Color(0.85, 0.2, 0.2)
	_hp_bar.add_theme_stylebox_override("fill", hp_fill)
	box.add_child(_hp_bar)
	EventBus.player_health_changed.connect(func(current: int, maximum: int):
		_hp_bar.max_value = maximum
		_hp_bar.value = current)

func _update_label() -> void:
	var parts: PackedStringArray = []
	for i in blocks.size():
		var mark := ">" if i == selected else " "
		parts.append("%s%s (%d)" % [mark, blocks[i].display_name, int(blocks[i].cost)])
	_label.text = "  ".join(parts) + "\nKółko / Q / R: zmiana bloku   LPM: buduj   PPM: usuń"
	
func _has_wand() -> bool:
	return Inventory.selected_id() == &"wand"

func _cycle(direction: int) -> void:
	selected = wrapi(selected + direction, 0, blocks.size())
	_update_label()
