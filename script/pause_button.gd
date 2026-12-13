extends Button

@export var pause_panel = Control
@export var paused_label = Label

const COUNTDOWN = 3
var counting = false

@onready var game = get_node("/root/Game")

func _ready() -> void:
	focus_mode = Control.FOCUS_NONE
	pause_panel.visible = false
	pressed.connect(toggle_pause)

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("Pause"):
		toggle_pause()
		get_viewport().set_input_as_handled()

func toggle_pause() -> void:
	if counting or (game and game.is_over):
		return

	if get_tree().paused:
		_resume_with_countdown()
	else:
		get_tree().paused = true
		paused_label.text = "PAUSED"
		pause_panel.visible = true

func _resume_with_countdown() -> void:
	counting = true

	for i in range(COUNTDOWN, 0, -1):
		paused_label.text = str(i)
		await get_tree().create_timer(1.0).timeout   # keeps running while the tree is paused

	pause_panel.visible = false
	get_tree().paused = false
	paused_label.text = "PAUSED"
	counting = false
