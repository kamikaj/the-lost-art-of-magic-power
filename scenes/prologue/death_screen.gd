extends CanvasLayer

const MENU_SCENE := "res://scenes/ui/main_menu.tscn"

func _ready() -> void:
	layer = 10
	process_mode = Node.PROCESS_MODE_ALWAYS   # działa mimo pauzy
	visible = false
	EventBus.player_died.connect(_on_player_died)

	var dim := ColorRect.new()
	dim.color = Color(0, 0, 0, 0.65)
	dim.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(dim)

	var center := CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(center)

	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 12)
	box.custom_minimum_size = Vector2(260, 0)
	center.add_child(box)

	var title := Label.new()
	title.text = "Sen się rozpada..."
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 28)
	box.add_child(title)

	var retry := Button.new()
	retry.text = "Wczytaj ostatni zapis"
	retry.custom_minimum_size = Vector2(0, 40)
	retry.pressed.connect(_on_retry)
	box.add_child(retry)

	var menu := Button.new()
	menu.text = "Wyjdź do menu"
	menu.custom_minimum_size = Vector2(0, 40)
	menu.pressed.connect(_on_menu)
	box.add_child(menu)

func _on_player_died() -> void:
	visible = true
	get_tree().paused = true

func _on_retry() -> void:
	get_tree().paused = false
	if SaveManager.current_slot >= 1:
		SaveManager.load_slot(SaveManager.current_slot)   # świeże dane z dysku
	get_tree().reload_current_scene()

func _on_menu() -> void:
	get_tree().paused = false
	get_tree().change_scene_to_file(MENU_SCENE)
