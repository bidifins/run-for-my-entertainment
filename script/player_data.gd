extends Node

signal money_changed(new_money: int)
signal high_score_changed(new_high_score: int)
signal data_loaded
signal colors_changed

const SAVE_PATH = "user://player_data.json"
const SAVE_VERSION = 1

var money = 1000000:
	set(value):
		money = maxi(value, 0)
		money_changed.emit(money)

var high_score := 0
var last_score = 0

var customisation := _default_customisation()

func _ready() -> void:
	load_data()

func _default_customisation() -> Dictionary:
	return {
		"unlocked": [],   # bought colors, like "body_red"
		"colors": {"back": "white", "visor": "white", "head": "white", "body": "white", "legs": "white"},
	}

# score
func submit_score(score: int) -> bool:
	last_score = score
	var is_record = score > high_score
	if is_record:
		high_score = score
		high_score_changed.emit(high_score)
	save_data()
	return is_record

# money
func add_money(amount: int) -> void:
	money += amount
	save_data()

func spend_money(amount: int) -> bool:
	if money < amount:
		return false
	money -= amount
	save_data()
	return true

# customisation
func _color_key(part: String, id: String) -> String:
	return part + "_" + id

func owns_color(part: String, id: String) -> bool:
	return id == "white" or is_unlocked(_color_key(part, id))

func buy_color(part: String, id: String) -> bool:
	if owns_color(part, id) or not ShopCatalog.COLORS.has(id):
		return false
	if not spend_money(ShopCatalog.COLORS[id]["price"]):
		return false
	unlock(_color_key(part, id))
	return true

func set_part_color(part: String, id: String) -> void:
	if not owns_color(part, id):
		return
	customisation["colors"][part] = id
	colors_changed.emit()
	save_data()

func get_part_color_id(part: String) -> String:
	return customisation["colors"].get(part, "white")

func get_part_color(part: String) -> Color:
	var item: Dictionary = ShopCatalog.COLORS.get(get_part_color_id(part), ShopCatalog.COLORS["white"])
	return Color(item["color"])

func is_unlocked(item_id: String) -> bool:
	return item_id in customisation["unlocked"]

func unlock(item_id: String) -> void:
	if not is_unlocked(item_id):
		customisation["unlocked"].append(item_id)
		save_data()

# saving
func to_dict() -> Dictionary:
	return {
		"version": SAVE_VERSION,
		"money": money,
		"high_score": high_score,
		"customisation": customisation,
	}

func from_dict(data: Dictionary) -> void:
	money = int(data.get("money", 0))
	high_score = int(data.get("high_score", 0))

	customisation = _default_customisation()
	var saved: Dictionary = data.get("customisation", {})
	customisation["colors"].merge(saved.get("colors", {}), true)
	for id in saved.get("unlocked", []):
		if not is_unlocked(id):
			customisation["unlocked"].append(id)

	data_loaded.emit()

func save_data() -> void:
	var file = FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if file:
		file.store_string(JSON.stringify(to_dict()))

func load_data() -> void:
	if not FileAccess.file_exists(SAVE_PATH):
		return
	var file := FileAccess.open(SAVE_PATH, FileAccess.READ)
	var parsed = JSON.parse_string(file.get_as_text())
	if parsed is Dictionary:
		from_dict(parsed)

func reset_data() -> void:
	from_dict({})
	save_data()
