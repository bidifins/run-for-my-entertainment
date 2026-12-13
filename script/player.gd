extends CharacterBody2D
@onready var game = get_node("/root/Game")

#stats
const JUMP_POWER = -1250.0
const GRAVITY_FALL = 2500.0
const GRAVITY_FASTFALL = 20000.0
const HOP_CUTOFF = 0.6 #reminder, lower = shorter hop when you release jump early
const DASH_COOLDOWN = 2
const DASH_DURATION = 0.25
const GOD_DURATION = 2
const DOUBLE_JUMP_POWER = JUMP_POWER * 0.5
const HOVER_MAX_TIME = 0.5
const HOVER_GRAVITY_SCALE = 0.2
var hovering = false:
	set(value):
		if hovering == value:
			return
		hovering = value
		hover_particle.emitting = value
		if value:
			$PlayerHover.play()
		else:
			$PlayerHover.stop()
var hover_left = 0.0
const LAND_MIN_SPEED = 600.0

#visual stuff here
@onready var RunSprite = $RunSprite
@onready var JumpSprite = $JumpSprite
@onready var SlideSprite = $SlideSprite
@onready var stand_hitbox = $StandingHitbox
@onready var slide_hitbox = $SlidingHitbox
@onready var slide_particle = $SlidingParticle
@onready var hover_particle = $HoverParticle
@onready var hurt_stand = $zaHurty/StandHurtShape
@onready var hurt_slide = $zaHurty/SlideHurtShape
const BLINK_TIME = 0.125

#timer
@onready var dash_timer = $DashTimer

#bool ouh pantatku bool
var gravity = GRAVITY_FALL
var is_sliding = false
var can_dash = true
var invincible = false
var lock_x = 0

func _ready() -> void:
	lock_x = position.x
	apply_colors()
	PlayerData.colors_changed.connect(apply_colors)

func _physics_process(delta: float) -> void:
	var was_on_floor = is_on_floor()
	_apply_gravity(delta)
	_handle_jump()
	_handle_slide()
	_handle_dash()
	_update_animation()
	var fall_speed = velocity.y
	move_and_slide()
	position.x = lock_x
	velocity.x = 0
	if is_on_floor() and not was_on_floor and fall_speed > LAND_MIN_SPEED:
		$PlayerLand.play()

func _apply_gravity(delta: float) -> void:
	if is_on_floor():
		gravity = GRAVITY_FALL
		hovering = false
		return

	var g = gravity
	if hovering:
		if Input.is_action_pressed("jump") and hover_left > 0.0:
			hover_left -= delta
			g *= HOVER_GRAVITY_SCALE
		else:
			hovering = false
	velocity.y += g * delta

func _handle_jump() -> void:
	if Input.is_action_just_pressed("jump"):
		if is_on_floor():
			velocity.y = JUMP_POWER
			$PlayerJump.play()
		elif game.doublejump_count > 0:
			game.doublejump_count -= 1
			velocity.y = DOUBLE_JUMP_POWER
			gravity = GRAVITY_FALL
			hovering = true
			hover_left = HOVER_MAX_TIME
			$PlayerJump.play()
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
		$PlayerDash.play()
		dash_timer.start(DASH_DURATION)

func _update_animation() -> void:
	if not is_on_floor():
		RunSprite.visible = false
		JumpSprite.visible = true
		SlideSprite.visible = false
	elif is_sliding:
		RunSprite.visible = false
		JumpSprite.visible = false
		SlideSprite.visible = true
	else:
		RunSprite.visible = true
		JumpSprite.visible = false
		SlideSprite.visible = false
		RunSprite.play("default")

func _set_sliding(value: bool) -> void:
	if is_sliding == value:
		return
	is_sliding = value
	stand_hitbox.disabled = value
	slide_hitbox.disabled = not value
	hurt_stand.disabled = value
	hurt_slide.disabled = not value
	slide_particle.emitting = value
	if value:
		$PlayerSlide.play()
	else:
		$PlayerSlide.stop()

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

	var loops = int(GOD_DURATION / (BLINK_TIME * 2.0))
	var tween = create_tween().set_loops(loops)
	tween.tween_property(self, "modulate:a", 0.3, BLINK_TIME)
	tween.tween_property(self, "modulate:a", 1.0, BLINK_TIME)

	await get_tree().create_timer(GOD_DURATION).timeout
	tween.kill()
	modulate.a = 1.0
	invincible = false

func apply_colors() -> void:
	var mat = RunSprite.material as ShaderMaterial
	for part in ShopCatalog.PARTS:
		mat.set_shader_parameter(part + "_color", PlayerData.get_part_color(part))
