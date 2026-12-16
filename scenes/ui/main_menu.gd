extends Control

const GAME_SCENE := "res://scenes/main.tscn"

var _main_panel: VBoxContainer
var _saves_panel: VBoxContainer
var _settings_panel: VBoxContainer
var _slots_box: VBoxContainer
var _confirm: ConfirmationDialog
var _slot_to_delete: int = -1

func _ready() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	var bg := ColorRect.new()
	bg.color = Color.WHITE
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(bg)

	_main_panel = _make_panel()
	_add_title(_main_panel, "The Lost Art of Magic Power")
	_add_button(_main_panel, "Graj", _show.bind("saves"))
	_add_button(_main_panel, "Ustawienia", _show.bind("settings"))
	_add_button(_main_panel, "Wyjdź", get_tree().quit)

	_saves_panel = _make_panel()
	_add_title(_saves_panel, "Wybierz zapis")
	_slots_box = VBoxContainer.new()
	_slots_box.add_theme_constant_override("separation", 8)
	_saves_panel.add_child(_slots_box)
	_add_button(_saves_panel, "Wróć", _show.bind("main"))

	_settings_panel = _make_panel()
	_build_settings()

	_confirm = ConfirmationDialog.new()
	_confirm.dialog_text = "Na pewno usunąć ten zapis?"
	_confirm.ok_button_text = "Usuń"
	_confirm.cancel_button_text = "Anuluj"
	_confirm.confirmed.connect(_on_delete_confirmed)
	add_child(_confirm)

	_show("main")

# ---------- budowanie UI ----------

func _make_panel() -> VBoxContainer:
	var center := CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(center)
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 12)
	box.custom_minimum_size = Vector2(260, 0)
	center.add_child(box)
	return box

func _add_title(parent: Node, text: String) -> void:
	var label := Label.new()
	label.text = text
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.add_theme_color_override("font_color", Color.BLACK)
	label.add_theme_font_size_override("font_size", 28)
	parent.add_child(label)

func _add_button(parent: Node, text: String, callback: Callable) -> Button:
	var button := Button.new()
	button.text = text
	button.custom_minimum_size = Vector2(0, 40)
	button.pressed.connect(callback)
	parent.add_child(button)
	return button

func _show(panel: String) -> void:
	_main_panel.get_parent().visible = panel == "main"
	_saves_panel.get_parent().visible = panel == "saves"
	_settings_panel.get_parent().visible = panel == "settings"
	if panel == "saves":
		_refresh_slots()

# ---------- zapisy ----------

func _refresh_slots() -> void:
	for child in _slots_box.get_children():
		child.queue_free()
	for slot in range(1, SaveManager.MAX_SLOTS + 1):
		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 8)
		_slots_box.add_child(row)
		if SaveManager.slot_exists(slot):
			var info := SaveManager.get_slot_info(slot)
			var play := _add_button(row, "Zapis %d  (%s)" % [slot, info.get("created", "?")], _on_load.bind(slot))
			play.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			_add_button(row, "Usuń", _on_delete.bind(slot))
		else:
			var create := _add_button(row, "Slot %d: Nowa gra" % slot, _on_create.bind(slot))
			create.size_flags_horizontal = Control.SIZE_EXPAND_FILL

func _on_create(slot: int) -> void:
	SaveManager.create_slot(slot)
	get_tree().change_scene_to_file(GAME_SCENE)

func _on_load(slot: int) -> void:
	SaveManager.load_slot(slot)
	get_tree().change_scene_to_file(GAME_SCENE)

func _on_delete(slot: int) -> void:
	_slot_to_delete = slot
	_confirm.popup_centered()

func _on_delete_confirmed() -> void:
	SaveManager.delete_slot(_slot_to_delete)
	_refresh_slots()

# ---------- ustawienia ----------

func _build_settings() -> void:
	_add_title(_settings_panel, "Ustawienia")

	var vol_label := Label.new()
	vol_label.text = "Głośność"
	vol_label.add_theme_color_override("font_color", Color.BLACK)
	_settings_panel.add_child(vol_label)

	var slider := HSlider.new()
	slider.min_value = 0.0
	slider.max_value = 1.0
	slider.step = 0.05
	slider.value = db_to_linear(AudioServer.get_bus_volume_db(0))
	slider.value_changed.connect(func(v: float): AudioServer.set_bus_volume_db(0, linear_to_db(v)))
	_settings_panel.add_child(slider)

	var fullscreen := CheckButton.new()
	fullscreen.text = "Pełny ekran"
	fullscreen.add_theme_color_override("font_color", Color.BLACK)
	fullscreen.button_pressed = DisplayServer.window_get_mode() == DisplayServer.WINDOW_MODE_FULLSCREEN
	fullscreen.toggled.connect(func(on: bool):
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN if on else DisplayServer.WINDOW_MODE_WINDOWED))
	_settings_panel.add_child(fullscreen)

	_add_button(_settings_panel, "Wróć", _show.bind("main"))
