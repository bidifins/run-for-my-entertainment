extends Area2D

@onready var game = get_node("/root/Game")

func _process(delta):
	var bonus = game.dash_bonus_speed if game.dash_bonus_active else 0.0
	position.x -= (game.current_speed + bonus) * delta
	if position.x < -100:  #kill themself
		queue_free()
