extends Node

const SAVE_PATH := "user://settings.cfg"

var music_volume := 0.8:
	set(value):
		music_volume = clampf(value, 0.0, 1.0)
		_apply_volume("Music", music_volume)

var sfx_volume := 0.8:
	set(value):
		sfx_volume = clampf(value, 0.0, 1.0)
		_apply_volume("SFX", sfx_volume)

func _ready() -> void:
	load_settings()

func _apply_volume(bus_name: String, linear: float) -> void:
	var idx := AudioServer.get_bus_index(bus_name)
	if idx == -1:
		return  
	AudioServer.set_bus_volume_db(idx, linear_to_db(linear))
	AudioServer.set_bus_mute(idx, linear <= 0.001)

func save_settings() -> void:
	var config := ConfigFile.new()
	config.set_value("audio", "music", music_volume)
	config.set_value("audio", "sfx", sfx_volume)
	config.save(SAVE_PATH)

func load_settings() -> void:
	var config := ConfigFile.new()
	config.load(SAVE_PATH)  
	music_volume = config.get_value("audio", "music", 0.8)
	sfx_volume = config.get_value("audio", "sfx", 0.8)
