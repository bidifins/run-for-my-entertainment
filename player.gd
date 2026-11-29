extends CharacterBody2D
@onready var game = get_node("/root/Game")

#stats
const JUMP_POWER = -1250.0
const GRAVITY_FALL = 2500.0
const GRAVITY_FASTFALL = 20000.0
const HOP_CUTOFF = 0.6  #reminder, lower = shorter hop when you release jump early
const DASH_COOLDOWN = 2
const DASH_DURATION = 0.25
const GOD_DURATION = 2

#visual stuff here
@onready var sprite = $AnimatedSprite2D
@onready var stand_hitbox = $StandingHitbox
@onready var slide_hitbox = $SlidingHitbox
@onready var slide_particle = $SlidingParticle

#timer
@onready var dash_timer = $DashTimer

#bool ouh pantatku bool
var gravity = GRAVITY_FALL
var is_sliding = false
var can_dash = true
var invincible = false

func _physics_process(delta: float) -> void:
	_apply_gravity(delta)
	_handle_jump()
	_handle_slide()
	_handle_dash()
	_update_animation()
	move_and_slide()

func _apply_gravity(delta: float) -> void:
	if is_on_floor():
		gravity = GRAVITY_FALL
	else:
		velocity.y += gravity * delta

func _handle_jump() -> void:
	if Input.is_action_just_pressed("jump") and is_on_floor():
		velocity.y = JUMP_POWER
	elif Input.is_action_just_released("jump") and velocity.y < 0:
		velocity.y *= HOP_CUTOFF

func _handle_slide() -> void:
	if is_on_floor():
		_set_sliding(Input.is_action_pressed("slide"))
	else:
		_set_sliding(false)
		if Input.is_action_just_pressed("slide"):
			gravity = GRAVITY_FASTFALL

func _handle_dash() -> void:
	if Input.is_action_just_pressed("dash") and can_dash and game.dash_count > 0:
		can_dash = false
		game.dash_count -= 1
		game.dash_bonus_active = true
		dash_timer.start(DASH_DURATION)

func _update_animation() -> void:
	if not is_on_floor():
		sprite.play("jump")
	elif is_sliding:
		sprite.play("slide")
	else:
		sprite.play("default")

func _set_sliding(value: bool) -> void:
	if is_sliding == value:
		return
	is_sliding = value
	stand_hitbox.disabled = value
	slide_hitbox.disabled = not value
	slide_particle.emitting = value

func _on_dash_timer_timeout() -> void:
	game.dash_bonus_active = false

	await get_tree().create_timer(DASH_COOLDOWN).timeout
	can_dash = true

func _on_za_hurty_area_entered(area: Area2D) -> void:
	if invincible:
		return
	if area.is_in_group("hazard"):
		_take_hit()

func _take_hit() -> void:
	invincible = true
	game.lose_life()

	var tween := create_tween().set_loops(6)
	tween.tween_property(sprite, "modulate:a", 0.3, 0.125)
	tween.tween_property(sprite, "modulate:a", 1.0, 0.125)

	await get_tree().create_timer(GOD_DURATION).timeout
	sprite.modulate.a = 1.0
	invincible = false
