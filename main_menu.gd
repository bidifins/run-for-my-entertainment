extends Node2D

func _on_deploy_button_pressed() -> void:
	Transition.change_scene("res://game.tscn")
	$DeploySound1.play()
	$DeploySound2.play()
	
	var tw := create_tween()
	tw.tween_property($BattleCatsMusicMainTheme, "volume_db", -60.0, 2.5)
	tw.tween_callback($BattleCatsMusicMainTheme.stop)
