extends Node

@onready var hover_player: AudioStreamPlayer = $HoverButton
@onready var click_player: AudioStreamPlayer = $ClickButton

func hook_buttons(root: Node) -> void:
	for b in root.find_children("*", "BaseButton", true, false):
		if b.has_meta("ui_sound_hooked"):
			continue   # already connected, skip it
		b.set_meta("ui_sound_hooked", true)
		b.mouse_entered.connect(_on_hover.bind(b))
		b.focus_entered.connect(_on_focus.bind(b))
		b.pressed.connect(click_player.play)

func _on_hover(b: BaseButton) -> void:
	if not b.disabled:
		hover_player.play()

func _on_focus(b: BaseButton) -> void:
	if not b.is_hovered():
		_on_hover(b)
