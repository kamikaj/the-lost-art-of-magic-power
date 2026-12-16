extends CanvasLayer

var _slots: Array[SlotView] = []

func _ready() -> void:
	layer = 5
	var root := VBoxContainer.new()
	root.set_anchors_preset(Control.PRESET_FULL_RECT)
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(root)

	var spacer := Control.new()
	spacer.size_flags_vertical = Control.SIZE_EXPAND_FILL
	spacer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(spacer)

	var center := CenterContainer.new()
	center.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(center)

	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 4)
	row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	center.add_child(row)

	for i in Inventory.HOTBAR_SIZE:
		var slot := SlotView.new(52)
		slot.mouse_filter = Control.MOUSE_FILTER_IGNORE
		row.add_child(slot)
		_slots.append(slot)

	var margin := Control.new()
	margin.custom_minimum_size = Vector2(0, 14)
	margin.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(margin)

	EventBus.inventory_changed.connect(_refresh)
	EventBus.hotbar_selected.connect(func(_i: int): _refresh())
	_refresh()

func _refresh() -> void:
	for i in Inventory.HOTBAR_SIZE:
		_slots[i].set_stack(Inventory.slots[i])
		_slots[i].set_selected(i == Inventory.selected)

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo:
		var index: int = event.keycode - KEY_1
		if index >= 0 and index < Inventory.HOTBAR_SIZE:
			Inventory.select(index)
