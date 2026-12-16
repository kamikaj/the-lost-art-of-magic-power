extends CanvasLayer

const MENU_SCENE := "res://scenes/ui/main_menu.tscn"
const BUTTON_WIDTH := 280

var _main_box: VBoxContainer
var _options_box: VBoxContainer
var _faces_grid: GridContainer
var _status: Label
var _open: bool = false
var _dead: bool = false

func _ready() -> void:
	layer = 20
	process_mode = Node.PROCESS_MODE_ALWAYS
	visible = false
	EventBus.player_died.connect(_on_player_died)

	var dim := ColorRect.new()
	dim.color = Color(0, 0, 0, 0.55)
	dim.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(dim)

	var center := CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(center)

	# --- główne menu ---
	_main_box = _make_box(center)
	_add_title(_main_box, "Pauza")
	_add_button(_main_box, "Wznów grę", _close)
	_add_button(_main_box, "Opcje", _show.bind("options"))
	_add_button(_main_box, "Zapisz grę", _on_save)
	_add_button(_main_box, "Wyjdź do menu", _on_exit)
	_status = Label.new()
	_status.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_main_box.add_child(_status)

	# --- opcje: wybór postaci ---
	_options_box = _make_box(center)
	_add_title(_options_box, "Wybór postaci")
	_faces_grid = GridContainer.new()
	_faces_grid.columns = 3
	_faces_grid.add_theme_constant_override("h_separation", 8)
	_faces_grid.add_theme_constant_override("v_separation", 8)
	_options_box.add_child(_faces_grid)
	_add_button(_options_box, "Wróć", _show.bind("main"))

# ---------- wejście ----------

func _unhandled_input(event: InputEvent) -> void:
	if not event.is_action_pressed("ui_cancel") or _dead:
		return
	if get_tree().paused and not _open:
		return
	get_viewport().set_input_as_handled()
	if not _open:
		_open_menu()
	elif _options_box.visible:
		_show("main")
	else:
		_close()

# ---------- otwieranie ----------

func _open_menu() -> void:
	_open = true
	visible = true
	get_tree().paused = true
	_show("main")

func _close() -> void:
	_open = false
	visible = false
	get_tree().paused = false

func _show(panel: String) -> void:
	_main_box.visible = panel == "main"
	_options_box.visible = panel == "options"
	if panel == "options":
		_refresh_faces()

func _on_player_died() -> void:
	_dead = true
	if _open:
		_close()

# ---------- akcje ----------

func _on_save() -> void:
	if SaveManager.current_slot < 1:
		_flash("Brak aktywnego zapisu. Uruchom grę z menu głównego.")
		return
	EventBus.save_requested.emit()
	_flash("Gra zapisana")

func _on_exit() -> void:
	if SaveManager.current_slot >= 1:
		EventBus.save_requested.emit()
	get_tree().paused = false
	get_tree().change_scene_to_file(MENU_SCENE)

func _flash(text: String) -> void:
	_status.text = text
	await get_tree().create_timer(2.5).timeout
	_status.text = ""

# ---------- wybór postaci ----------

func _refresh_faces() -> void:
	for child in _faces_grid.get_children():
		child.hide()
		child.queue_free()
	var current := SaveManager.get_face()
	for face in FaceDB.all():
		var unlocked := SaveManager.is_face_unlocked(face.id)
		var button := Button.new()
		button.custom_minimum_size = Vector2(110, 120)
		button.icon = face.texture
		button.expand_icon = true
		button.icon_alignment = HORIZONTAL_ALIGNMENT_CENTER
		button.vertical_icon_alignment = VERTICAL_ALIGNMENT_TOP
		button.add_theme_constant_override("icon_max_width", 48)
		button.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		if not unlocked:
			button.text = "%s\n(zablokowana)" % face.display_name
			button.disabled = true
			button.tooltip_text = face.unlock_hint
		elif face.id == current:
			button.text = "%s\n(wybrana)" % face.display_name
			button.tooltip_text = face.boost_text
		else:
			button.text = face.display_name
			button.tooltip_text = face.boost_text
			button.pressed.connect(_on_pick_face.bind(face.id))
		_faces_grid.add_child(button)

func _on_pick_face(id: StringName) -> void:
	SaveManager.set_face(id)
	EventBus.face_changed.emit(id)
	_refresh_faces()

# ---------- pomocnicze UI ----------

func _make_box(parent: Node) -> VBoxContainer:
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 10)
	box.custom_minimum_size = Vector2(BUTTON_WIDTH, 0)
	parent.add_child(box)
	return box

func _add_title(parent: Node, text: String) -> void:
	var label := Label.new()
	label.text = text
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.add_theme_font_size_override("font_size", 28)
	parent.add_child(label)

func _add_button(parent: Node, text: String, callback: Callable) -> void:
	var button := Button.new()
	button.text = text
	button.custom_minimum_size = Vector2(0, 40)
	button.pressed.connect(callback)
	parent.add_child(button)
