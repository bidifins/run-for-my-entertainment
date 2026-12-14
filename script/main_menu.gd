extends Node2D

@onready var pic = $MainMenuOper

const BOUNCE_HEIGHT = 50
const BOUNCE_TIME = 0.25
const FLIP_WAIT = 1.5
const FLIP_TIME = 0.25

func _ready() -> void:
	_start_bounce()
	_start_flip()
	$UI/Highscore_Label.text = "Highscore : " + _fmt(PlayerData.high_score)

func _start_bounce() -> void:
	var start_y = pic.position.y
	var tw = create_tween().set_loops()
	tw.tween_property(pic, "position:y", start_y - BOUNCE_HEIGHT, BOUNCE_TIME) \
		.set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	tw.tween_property(pic, "position:y", start_y, BOUNCE_TIME) \
		.set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)

func _start_flip() -> void:
	var x = pic.scale.x
	var tw = create_tween().set_loops()
	tw.tween_interval(FLIP_WAIT)
	tw.tween_property(pic, "scale:x", -x, FLIP_TIME)
	tw.tween_interval(FLIP_WAIT)
	tw.tween_property(pic, "scale:x", x, FLIP_TIME)


func _on_deploy_button_pressed() -> void:
	Transition.change_scene("res://scenes/game.tscn")
	$DeploySound1.play()
	$DeploySound2.play()
	
	var tw = create_tween()
	tw.tween_property($BattleCatsMusicMainTheme, "volume_db", -60.0, 2.5)
	tw.tween_callback($BattleCatsMusicMainTheme.stop)

func _on_customize_button_pressed() -> void:
	Transition.change_scene("res://scenes/customize.tscn")
	$DeploySound2.play()
	
	var tw = create_tween()
	tw.tween_property($BattleCatsMusicMainTheme, "volume_db", -60.0, 2.5)
	tw.tween_callback($BattleCatsMusicMainTheme.stop)

func _on_account_button_pressed() -> void:
	Transition.change_scene("res://addons/talo/samples/authentication/authentication.tscn")
	$DeploySound2.play()
	
	var tw = create_tween()
	tw.tween_property($BattleCatsMusicMainTheme, "volume_db", -60.0, 2.5)
	tw.tween_callback($BattleCatsMusicMainTheme.stop)

func _on_leaderboard_button_pressed() -> void:
	Transition.change_scene("res://addons/talo/samples/leaderboards/leaderboard.tscn")
	$DeploySound2.play()
	
	var tw = create_tween()
	tw.tween_property($BattleCatsMusicMainTheme, "volume_db", -60.0, 2.5)
	tw.tween_callback($BattleCatsMusicMainTheme.stop)

#formatting
func _fmt(n: int) -> String:
	var s = str(absi(n))
	var out = ""
	for i in s.length():
		if i > 0 and (s.length() - i) % 3 == 0:
			out += "."
		out += s[i]
	return ("-" if n < 0 else "") + out
