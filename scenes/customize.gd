extends Node2D

func _ready() -> void:
	apply_colors()
	PlayerData.colors_changed.connect(apply_colors)

func _on_back_button_pressed() -> void:
	Transition.change_scene("res://scenes/main_menu.tscn")
	$DeploySound2.play()
	
	var tw = create_tween()
	tw.tween_property($ThousandCafeZukan, "volume_db", -60.0, 2.5)
	tw.tween_callback($ThousandCafeZukan.stop)

func apply_colors() -> void:
	var mat = $CustomModel.material as ShaderMaterial
	for part in ["body", "legs", "head", "visor"]:
		mat.set_shader_parameter(part + "_color", PlayerData.get_part_color(part))
