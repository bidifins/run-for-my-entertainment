extends Node2D

@export var leaderboard_internal_name: String = "highrunscore"
@export var include_archived: bool
@export var entry_label_settings: LabelSettings

const YOU_COLOR = Color("#ffd60a")   # color of the player's own row
var _you_settings = LabelSettings

@onready var leaderboard_name: Label = %LeaderboardName
@onready var entries_container: VBoxContainer = %Entries
@onready var info_label: Label = %InfoLabel

var _entries_error: bool

func _ready() -> void:
	if entry_label_settings:
		_you_settings = entry_label_settings.duplicate()
		_you_settings.font_color = YOU_COLOR
	await _load_entries()
	_set_entry_count()
	UISound.hook_buttons(self)

func _set_entry_count() -> void:
	if entries_container.get_child_count() == 0:
		info_label.text = (
			"No entries yet!"
			if not _entries_error
			else "Failed loading leaderboard %s. Does it exist?" % leaderboard_internal_name
		)
	else:
		info_label.text = "%s entries" % entries_container.get_child_count()

func _load_entries() -> void:
	var page = 0
	var done = false

	while not done:
		var options := Talo.leaderboards.GetEntriesOptions.new()
		options.page = page
		options.include_archived = include_archived

		var res = await Talo.leaderboards.get_entries(leaderboard_internal_name, options)

		if not is_instance_valid(res):
			_entries_error = true
			return

		if res.is_last_page:
			done = true
		else:
			page += 1

	_build_entries()

func _build_entries() -> void:
	for child in entries_container.get_children():
		entries_container.remove_child(child)
		child.queue_free()

	var entries = Talo.leaderboards.get_cached_entries(leaderboard_internal_name)

	for entry in entries:
		entries_container.add_child(_make_row(entry))

func _make_row(entry: TaloLeaderboardEntry) -> Label:
	var is_me := _is_current_player(entry)

	var label := Label.new()
	label.text = "%d. %s - %d" % [
		entry.position + 1,
		entry.player_alias.identifier,
		int(entry.score),
	]
	if entry_label_settings:
		label.label_settings = _you_settings if is_me else entry_label_settings
	elif is_me:
		label.add_theme_color_override("font_color", YOU_COLOR)   # no settings assigned
	if is_me:
		label.text += " (YOU)"
	return label

func _is_current_player(entry: TaloLeaderboardEntry) -> bool:
	if Talo.current_alias == null:
		return false
	return entry.player_alias.id == Talo.current_alias.id

func _on_back_button_pressed() -> void:
	Transition.change_scene("res://scenes/main_menu.tscn")
	$DeploySound2.play()
	
	var tw = create_tween()
	tw.tween_property($"TheBattleCatsOstMenuTheme(catBase)", "volume_db", -60.0, 2.5)
	tw.tween_callback($"TheBattleCatsOstMenuTheme(catBase)".stop)
