class_name SlotView
extends Button

var placeholder: String = ""

var _icon: TextureRect
var _count: Label
var _selected: bool = false

func _init(size_px: int = 48) -> void:
	custom_minimum_size = Vector2(size_px, size_px)
	focus_mode = Control.FOCUS_NONE
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	clip_text = true
	add_theme_font_size_override("font_size", 11)
	add_theme_color_override("font_color", Color(0.25, 0.25, 0.28))

	_icon = TextureRect.new()
	_icon.set_anchors_preset(Control.PRESET_FULL_RECT)
	_icon.offset_left = 6.0
	_icon.offset_top = 6.0
	_icon.offset_right = -6.0
	_icon.offset_bottom = -6.0
	_icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_icon)

	_count = Label.new()
	_count.set_anchors_preset(Control.PRESET_FULL_RECT)
	_count.offset_right = -3.0
	_count.offset_bottom = -1.0
	_count.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_count.vertical_alignment = VERTICAL_ALIGNMENT_BOTTOM
	_count.add_theme_font_size_override("font_size", 14)
	_count.add_theme_color_override("font_outline_color", Color.BLACK)
	_count.add_theme_constant_override("outline_size", 4)
	_count.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_count)

	_apply_styles()

func set_selected(value: bool) -> void:
	_selected = value
	_apply_styles()

func set_stack(stack: Variant) -> void:
	if stack == null:
		_icon.texture = null
		_count.text = ""
		text = placeholder
		tooltip_text = placeholder
		return
	var item := ItemDB.get_by_id(stack.id)
	text = ""
	_icon.texture = item.icon if item != null else null
	_count.text = str(stack.count) if stack.count > 1 else ""
	tooltip_text = (item.display_name + "\n" + item.description) if item != null else ""

func _style(bg: Color, border: Color) -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	sb.bg_color = bg
	sb.border_color = border
	sb.set_border_width_all(2)
	return sb

func _apply_styles() -> void:
	var border := Color(1.0, 0.85, 0.2) if _selected else Color(0.2, 0.2, 0.22)
	add_theme_stylebox_override("normal", _style(Color(0.55, 0.55, 0.58), border))
	add_theme_stylebox_override("hover", _style(Color(0.68, 0.68, 0.72), border))
	add_theme_stylebox_override("pressed", _style(Color(0.50, 0.50, 0.54), border))
	add_theme_stylebox_override("focus", StyleBoxEmpty.new())
