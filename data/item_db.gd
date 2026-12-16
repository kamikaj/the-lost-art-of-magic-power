class_name ItemDB
extends RefCounted

static var _list: Array[ItemData] = []

static func all() -> Array[ItemData]:
	if _list.is_empty():
		_add(&"wand", "Różdżka", "Pozwala budować w zasięgu postaci.", _icon_wand(), 1, &"any")
		_add(&"wizard_hat", "Czapka czarodzieja", "Przedmiot testowy na głowę.", _icon_hat(), 1, &"head")
		_add(&"mana_crystal", "Kryształ many", "Przedmiot testowy, który się stakuje.", _icon_crystal(), 16, &"any")
	return _list

static func get_by_id(id: StringName) -> ItemData:
	for item in all():
		if item.id == id:
			return item
	return null

static func _add(id: StringName, display_name: String, description: String, icon: Texture2D, max_stack: int, slot_type: StringName) -> void:
	var item := ItemData.new()
	item.id = id
	item.display_name = display_name
	item.description = description
	item.icon = icon
	item.max_stack = max_stack
	item.slot_type = slot_type
	_list.append(item)

# ---------- ikony rysowane w kodzie ----------

static func _icon_wand() -> Texture2D:
	var img := Image.create(16, 16, false, Image.FORMAT_RGBA8)
	for i in 10:
		img.set_pixel(2 + i, 13 - i, Color(0.55, 0.35, 0.15))
		img.set_pixel(3 + i, 13 - i, Color(0.40, 0.25, 0.10))
	for p in [Vector2i(12, 3), Vector2i(13, 3), Vector2i(12, 4), Vector2i(13, 4)]:
		img.set_pixel(p.x, p.y, Color(1.0, 0.85, 0.2))
	img.set_pixel(12, 1, Color.WHITE)
	img.set_pixel(14, 3, Color.WHITE)
	img.set_pixel(11, 2, Color.WHITE)
	return ImageTexture.create_from_image(img)

static func _icon_hat() -> Texture2D:
	var img := Image.create(16, 16, false, Image.FORMAT_RGBA8)
	for y in range(2, 11):
		var half := int((y - 2) * 0.6)
		for x in range(8 - half - 1, 8 + half + 2):
			img.set_pixel(x, y, Color(0.45, 0.25, 0.7))
	for y in range(11, 13):
		for x in range(2, 14):
			img.set_pixel(x, y, Color(0.3, 0.15, 0.5))
	return ImageTexture.create_from_image(img)

static func _icon_crystal() -> Texture2D:
	var img := Image.create(16, 16, false, Image.FORMAT_RGBA8)
	for y in range(2, 14):
		var w := maxi(0, 5 - absi(y - 8))
		for x in range(8 - w, 8 + w + 1):
			img.set_pixel(x, y, Color(0.35, 0.65, 1.0))
	return ImageTexture.create_from_image(img)
