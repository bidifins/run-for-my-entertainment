extends TaloLoadable

signal money_changed(new_money: int)
signal high_score_changed(new_high_score: int)
signal data_loaded
signal colors_changed

const SAVE_PATH = "user://player_data.json"
const SAVE_VERSION = 1

var money = 2000:
	set(value):
		money = maxi(value, 0)
		money_changed.emit(money)

var high_score = 0
var last_score = 0

var customisation = _default_customisation()

var cloud_ready = false
var _syncing = false
var _save_queued = false
var _quitting = false

func _ready() -> void:
	get_tree().auto_accept_quit = false
	id = "player-data"
	super()
	load_data()
	await get_tree().process_frame
	if is_instance_valid(Talo) and Talo.players != null:
		if Talo.current_alias:
			await Talo.player_auth.logout()
			on_logged_out()
		Talo.players.identified.connect(_on_talo_identified)

func _default_customisation() -> Dictionary:
	return {
		"unlocked": [],
		"colors": {"back": "white", "visor": "white", "head": "white", "body": "white", "legs": "white"},
	}

func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_CLOSE_REQUEST:
		_quit_game()
		
func _quit_game() -> void:
	if _quitting:
		return   # a second press of X does nothing
	_quitting = true

	# safety net: the game always closes within 3 seconds, even if a request hangs
	get_tree().create_timer(3.0).timeout.connect(get_tree().quit)

	if cloud_ready:
		await _write_save()                  # last save, flushed to Talo
		await Talo.player_auth.logout()      # log out the account

	get_tree().quit()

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
func _color_key(part: String, color_id: String) -> String:
	return part + "_" + color_id

func owns_color(part: String, color_id: String) -> bool:
	return color_id == "white" or is_unlocked(_color_key(part, color_id))

func buy_color(part: String, color_id: String) -> bool:
	if owns_color(part, color_id) or not ShopCatalog.COLORS.has(color_id):
		return false
	if not spend_money(ShopCatalog.COLORS[color_id]["price"]):
		return false
	unlock(_color_key(part, color_id))
	return true

func set_part_color(part: String, color_id: String) -> void:
	if not owns_color(part, color_id):
		return
	customisation["colors"][part] = color_id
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
	for item_id in saved.get("unlocked", []):
		if not is_unlocked(item_id):
			customisation["unlocked"].append(item_id)
	
	colors_changed.emit()
	data_loaded.emit()
	
func register_fields() -> void:
	register_field("data", JSON.stringify(to_dict()))

func on_loaded(data: Dictionary) -> void:
	print("[Talo] on_loaded called, keys: ", data.keys())
	var parsed = JSON.parse_string(str(data.get("data", "")))
	if parsed is Dictionary:
		from_dict(parsed)
		print("[Talo] loaded money: ", money)

func save_data() -> void:
	if _save_queued:
		return   # a save is already scheduled for this frame
	_save_queued = true
	await get_tree().process_frame   # wait so changes made together go out together
	_save_queued = false
	await _write_save()
	
func _write_save() -> void:
	if cloud_ready:
		var result = await Talo.saves.update_current_save()
		if not result.success:
			push_warning("[Talo] cloud save failed")
		await Talo.saves.flush_updates()
		return

	print("[Local] saving to file")
	var file = FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if file:
		file.store_string(JSON.stringify(to_dict()))

func load_data() -> void:
	if not FileAccess.file_exists(SAVE_PATH):
		from_dict({})   # no guest save, so start from the defaults
		return
	var file := FileAccess.open(SAVE_PATH, FileAccess.READ)
	var parsed = JSON.parse_string(file.get_as_text())
	if parsed is Dictionary:
		from_dict(parsed)
	else:
		from_dict({})

func reset_data() -> void:
	from_dict({})
	save_data()

# Talo
func _on_talo_identified(_player) -> void:
	if _syncing or cloud_ready:
		return
	_syncing = true

	var saves = await Talo.saves.get_saves()
	print("[Talo] saves found: ", saves.size())

	if saves.is_empty():
		await Talo.saves.create_save("main")
		print("[Talo] created a new save")
	else:
		var target = Talo.saves.latest
		if target == null:
			target = Talo.saves.all.front()
		print("[Talo] choosing save: ", target.name)
		await Talo.saves.choose_save(target)

	cloud_ready = true
	_syncing = false

func on_logged_out() -> void:
	_syncing = false
	cloud_ready = false
	load_data()
