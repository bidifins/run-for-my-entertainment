extends Panel

@onready var music_slider  = $Music_Slider
@onready var sfx_slider = $SFX_Slider

func _ready() -> void:
	music_slider.value = Settings.music_volume
	sfx_slider.value = Settings.sfx_volume

	music_slider.value_changed.connect(_on_music_changed)
	sfx_slider.value_changed.connect(_on_sfx_changed)

	music_slider.drag_ended.connect(_on_drag_ended)
	sfx_slider.drag_ended.connect(_on_drag_ended)

func _on_music_changed(value: float) -> void:
	Settings.music_volume = value

func _on_sfx_changed(value: float) -> void:
	Settings.sfx_volume = value
	UISound.click_player.play()

func _on_drag_ended(changed: bool) -> void:
	if changed:
		Settings.save_settings()
