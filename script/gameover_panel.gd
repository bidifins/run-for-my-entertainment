extends Panel

const MENU_SCENE = "res://scenes/main_menu.tscn"
const LEADERBOARD_NAME = "highrunscore"
const SHOW_DELAY = 1

@onready var game = get_node("/root/Game")

@onready var current_label: Label = $Current_score_label
@onready var money_label: Label = $Money_gained_label
@onready var highscore_label: Label = $Highscore_label
@onready var retry_button: Button = $Retry_Button
@onready var menu_button: Button = $MainMenu_Button

@onready var submit_panel: Control = $Score_Submit_Panel
@onready var confirm_label: Label = $Score_Submit_Panel/Leaderboard_confirmation_label
@onready var submit_button: Button = $Score_Submit_Panel/Submit_Button
@onready var submitted_label: Label = $Score_Submit_Panel/Submitted_Label

var run_score = 0

var rest_pos = {} 
var tweens = {}  

const SLIDE_IN_TIME = 0.35
const SLIDE_OUT_TIME = 0.25

func _ready() -> void:
	rest_pos[self] = position
	visible = false
	game.game_over.connect(_on_game_over)
	retry_button.pressed.connect(_on_retry)
	menu_button.pressed.connect(_on_main_menu)
	submit_button.pressed.connect(_on_submit)

func _on_game_over(final_score: int, earned: int, is_record: bool) -> void:
	run_score = final_score

	current_label.text = "Current Run Score : " + _fmt(final_score)
	money_label.text = "Money Gained : $" + _fmt(earned)

	var text = "Your Highscore : " + _fmt(PlayerData.high_score)
	if is_record:
		text += " (BEATEN, NEW HIGHSCORE!)"
	highscore_label.text = text

	var logged_in = is_instance_valid(Talo) and Talo.current_alias != null
	submit_panel.visible = logged_in
	if logged_in:
		confirm_label.text = "Your currently logged in as \"%s\".\nWould you like to submit your current score to the leaderboard?" % Talo.current_alias.identifier
	confirm_label.visible = true
	submit_button.visible = true
	submit_button.disabled = false
	submitted_label.visible = false

	await get_tree().create_timer(SHOW_DELAY).timeout
	slide_in(self, Vector2.DOWN)

func _on_submit() -> void:
	submit_button.disabled = true
	await Talo.leaderboards.add_entry(LEADERBOARD_NAME, run_score)
	submit_button.visible = false
	confirm_label.visible = false
	submitted_label.visible = true

func _on_retry() -> void:
	Transition.change_scene(get_tree().current_scene.scene_file_path)
	$"../../Sound/DeploySound2".play()

func _on_main_menu() -> void:
	Transition.change_scene(MENU_SCENE)
	$"../../Sound/DeploySound2".play()

func slide_in(panel: Control, from: Vector2) -> void:
	_kill_tween(panel)
	var screen = get_viewport_rect().size
	panel.position = rest_pos[panel] + from * screen
	panel.visible = true
	var tw := create_tween()
	tweens[panel] = tw
	tw.tween_property(panel, "position", rest_pos[panel], SLIDE_IN_TIME) \
		.set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)

func _kill_tween(panel: Control) -> void:
	if tweens.has(panel) and tweens[panel]:
		tweens[panel].kill()

#formatting
func _fmt(n: int) -> String:
	var s = str(absi(n))
	var out = ""
	for i in s.length():
		if i > 0 and (s.length() - i) % 3 == 0:
			out += "."
		out += s[i]
	return ("-" if n < 0 else "") + out
