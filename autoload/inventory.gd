extends Node

const HOTBAR_SIZE := 3
const INV_SIZE := 32
const HEAD_SLOT := HOTBAR_SIZE + INV_SIZE   # 35
const TOTAL := HEAD_SLOT + 1

var slots: Array = []        # null albo {"id": StringName, "count": int}
var selected: int = 0

func _ready() -> void:
	_init_slots()

func _init_slots() -> void:
	slots.clear()
	slots.resize(TOTAL)
	slots[0] = {"id": &"wand", "count": 1}
	selected = 0

func reset_default() -> void:
	_init_slots()
	EventBus.inventory_changed.emit()

# ---------- pasek ----------

func select(index: int) -> void:
	selected = clampi(index, 0, HOTBAR_SIZE - 1)
	EventBus.hotbar_selected.emit(selected)

func selected_id() -> StringName:
	var s: Variant = slots[selected]
	return s.id if s != null else &""

func has_item(id: StringName) -> bool:
	for s in slots:
		if s != null and s.id == id:
			return true
	return false

# ---------- dodawanie ----------

# Zwraca resztę, która się nie zmieściła
func add_item(id: StringName, count: int = 1) -> int:
	var item := ItemDB.get_by_id(id)
	if item == null:
		return count
	for i in HEAD_SLOT:
		var s: Variant = slots[i]
		if s != null and s.id == id and s.count < item.max_stack:
			var add := mini(count, item.max_stack - s.count)
			s.count += add
			count -= add
			if count == 0:
				break
	for i in HEAD_SLOT:
		if count == 0:
			break
		if slots[i] == null:
			var add := mini(count, item.max_stack)
			slots[i] = {"id": id, "count": add}
			count -= add
	EventBus.inventory_changed.emit()
	return count

# ---------- przekładanie myszą ----------

func can_place(index: int, id: StringName) -> bool:
	if index != HEAD_SLOT:
		return true
	var item := ItemDB.get_by_id(id)
	return item != null and item.slot_type == &"head"

# Klik w slot, gdy na kursorze jest "held" (albo null).
# Zwraca nowy przedmiot na kursorze.
func click_slot(index: int, held: Variant) -> Variant:
	var slot: Variant = slots[index]
	if held == null:
		slots[index] = null
		EventBus.inventory_changed.emit()
		return slot
	if not can_place(index, held.id):
		return held
	if slot == null:
		slots[index] = held
		EventBus.inventory_changed.emit()
		return null
	if slot.id == held.id:
		var item := ItemDB.get_by_id(held.id)
		var moved := mini(item.max_stack - slot.count, held.count)
		slot.count += moved
		held.count -= moved
		EventBus.inventory_changed.emit()
		return null if held.count <= 0 else held
	slots[index] = held
	EventBus.inventory_changed.emit()
	return slot

# ---------- zapis ----------

func to_array() -> Array:
	var out: Array = []
	for s in slots:
		out.append(null if s == null else {"id": String(s.id), "count": s.count})
	return out

func from_array(arr: Array) -> void:
	if arr.size() != TOTAL:
		reset_default()
		return
	slots.clear()
	for entry in arr:
		if entry is Dictionary and ItemDB.get_by_id(StringName(entry.get("id", ""))) != null:
			slots.append({"id": StringName(entry["id"]), "count": maxi(1, int(entry.get("count", 1)))})
		else:
			slots.append(null)
	selected = 0
	if not has_item(&"wand"):
		add_item(&"wand", 1)
	EventBus.inventory_changed.emit()
