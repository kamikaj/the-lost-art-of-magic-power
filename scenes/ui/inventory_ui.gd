extends CanvasLayer

const SLOT_SIZE := 44
const TEXT_COLOR := Color(0.2, 0.2, 0.22)

var _slots: Array[SlotView] = []
var _skin: TextureRect
var _cursor: Control
var _cursor_icon: TextureRect
var _cursor_count: Label
var _held: Variant = null
var _open: bool = false
var _dead: bool = false

func _ready() -> void:
	layer = 15
	process_mode = Node.PROCESS_MODE_ALWAYS
	visible = false
	_slots.resize(Inventory.TOTAL)
	_build()
	EventBus.inventory_changed.connect(_refresh)
	EventBus.hotbar_selected.connect(func(_i: int): _refresh())
	EventBus.face_changed.connect(func(_id: StringName): _refresh_skin())
	EventBus.player_died.connect(_on_player_died)

# ---------- budowa UI ----------

func _build() -> void:
	var dim := ColorRect.new()
	dim.color = Color(0, 0, 0, 0.5)
	dim.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(dim)

	var center := CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(center)

	var panel := PanelContainer.new()
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.78, 0.78, 0.80)
	style.border_color = Color(0.2, 0.2, 0.22)
	style.set_border_width_all(3)
	style.set_content_margin_all(12)
	panel.add_theme_stylebox_override("panel", style)
	center.add_child(panel)

	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 8)
	panel.add_child(box)

	box.add_child(_make_label("Ekwipunek", true))

	# czapka / hełm
	var head_row := CenterContainer.new()
	box.add_child(head_row)
	_make_slot(Inventory.HEAD_SLOT, head_row, "Głowa")

	# skin postaci
	var skin_row := CenterContainer.new()
	box.add_child(skin_row)
	var skin_panel := PanelContainer.new()
	var skin_style := StyleBoxFlat.new()
	skin_style.bg_color = Color(0.25, 0.25, 0.3)
	skin_style.border_color = Color(0.2, 0.2, 0.22)
	skin_style.set_border_width_all(2)
	skin_style.set_content_margin_all(6)
	skin_panel.add_theme_stylebox_override("panel", skin_style)
	skin_row.add_child(skin_panel)
	_skin = TextureRect.new()
	_skin.custom_minimum_size = Vector2(80, 80)
	_skin.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_skin.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_skin.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	skin_panel.add_child(_skin)

	# plecak 8 x 4
	box.add_child(_make_label("Plecak"))
	var grid := GridContainer.new()
	grid.columns = 8
	grid.add_theme_constant_override("h_separation", 4)
	grid.add_theme_constant_override("v_separation", 4)
	box.add_child(grid)
	for i in range(Inventory.HOTBAR_SIZE, Inventory.HEAD_SLOT):
		_make_slot(i, grid)

	# pasek
	box.add_child(_make_label("Pasek (klawisze 1-3)"))
	var bar_row := CenterContainer.new()
	box.add_child(bar_row)
	var bar := HBoxContainer.new()
	bar.add_theme_constant_override("separation", 4)
	bar_row.add_child(bar)
	for i in Inventory.HOTBAR_SIZE:
		_make_slot(i, bar)

	# przedmiot przy kursorze (na wierzchu)
	_cursor = Control.new()
	_cursor.size = Vector2(36, 36)
	_cursor.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_cursor.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_cursor.visible = false
	add_child(_cursor)
	_cursor_icon = TextureRect.new()
	_cursor_icon.set_anchors_preset(Control.PRESET_FULL_RECT)
	_cursor_icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_cursor_icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_cursor_icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_cursor.add_child(_cursor_icon)
	_cursor_count = Label.new()
	_cursor_count.set_anchors_preset(Control.PRESET_FULL_RECT)
	_cursor_count.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_cursor_count.vertical_alignment = VERTICAL_ALIGNMENT_BOTTOM
	_cursor_count.add_theme_font_size_override("font_size", 14)
	_cursor_count.add_theme_color_override("font_outline_color", Color.BLACK)
	_cursor_count.add_theme_constant_override("outline_size", 4)
	_cursor_count.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_cursor.add_child(_cursor_count)

func _make_label(text: String, big: bool = false) -> Label:
	var label := Label.new()
	label.text = text
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER if big else HORIZONTAL_ALIGNMENT_LEFT
	label.add_theme_color_override("font_color", TEXT_COLOR)
	label.add_theme_font_size_override("font_size", 22 if big else 14)
	return label

func _make_slot(index: int, parent: Node, placeholder: String = "") -> void:
	var slot := SlotView.new(SLOT_SIZE)
	slot.placeholder = placeholder
	slot.pressed.connect(_on_slot_pressed.bind(index))
	parent.add_child(slot)
	_slots[index] = slot

# ---------- wejście ----------

func _unhandled_input(event: InputEvent) -> void:
	if _dead or not (event is InputEventKey) or not event.pressed or event.echo:
		return
	if event.keycode == KEY_E:
		get_viewport().set_input_as_handled()
		if _open:
			_close()
		elif not get_tree().paused:
			_open_ui()
	elif event.keycode == KEY_ESCAPE and _open:
		get_viewport().set_input_as_handled()
		_close()
	elif event.keycode == KEY_F9 and _open and OS.is_debug_build():
		# tylko do testów w edytorze
		Inventory.add_item(&"wizard_hat", 1)
		Inventory.add_item(&"mana_crystal", 10)

func _process(_delta: float) -> void:
	if _open:
		_cursor.position = _cursor.get_global_mouse_position() - Vector2(18, 18)

# ---------- otwieranie ----------

func _open_ui() -> void:
	_open = true
	visible = true
	get_tree().paused = true
	_refresh()
	_refresh_skin()

func _close() -> void:
	if _held != null:
		Inventory.add_item(_held.id, _held.count)   # przedmiot z kursora wraca do plecaka
		_held = null
	_open = false
	visible = false
	get_tree().paused = false
	_update_cursor()

func _on_player_died() -> void:
	_dead = true
	_open = false
	visible = false

# ---------- odświeżanie ----------

func _on_slot_pressed(index: int) -> void:
	_held = Inventory.click_slot(index, _held)
	_update_cursor()

func _refresh() -> void:
	for i in Inventory.TOTAL:
		if _slots[i] != null:
			_slots[i].set_stack(Inventory.slots[i])
			if i < Inventory.HOTBAR_SIZE:
				_slots[i].set_selected(i == Inventory.selected)
	_update_cursor()

func _refresh_skin() -> void:
	var face := FaceDB.get_by_id(SaveManager.get_face())
	if face != null:
		_skin.texture = face.texture

func _update_cursor() -> void:
	if _held == null:
		_cursor.visible = false
		return
	var item := ItemDB.get_by_id(_held.id)
	_cursor_icon.texture = item.icon if item != null else null
	_cursor_count.text = str(_held.count) if _held.count > 1 else ""
	_cursor.visible = true
