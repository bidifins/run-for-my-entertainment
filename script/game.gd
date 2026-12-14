extends Node2D

@export var layouts : Array[PackedScene]
@export var start_chunk : PackedScene

@onready var background = $Parallax2D
@onready var chunk_holder = $Chunks # layout container

@onready var life_ui = $UI/Healthbar
@onready var dash_ui = $UI/Dashbar
@onready var jump_ui = $UI/Hoverbar

@onready var player = $Player
@onready var explosion = $Explosion

const EXPLOSION_HOLD = 0.4
const EXPLOSION_FADE = 0.8

const SPAWN_AHEAD_X = 2000.0 # layout spawner position
const DESPAWN_X = -300.0 # layout delete distance

const BASE_SPEED = 600
const MAX_SPEED = 3000
const SPEED_INCREASE = 2.5
const DASH_BONUS_SPEED = 1000.0
const MAX_DASH_COUNT = 3
const MAX_DOUBLE_JUMP_COUNT = 3

const REST_MIN = 3
const REST_MAX = 5

var chunks_until_rest = randi_range(REST_MIN, REST_MAX)

var current_speed = BASE_SPEED
var dash_bonus_active = false
var dash_count = MAX_DASH_COUNT:
	set(value):
		dash_count = clampi(value, 0, MAX_DASH_COUNT)
		if is_node_ready():
			_on_dash_count_changed()

var doublejump_count = MAX_DOUBLE_JUMP_COUNT:
	set(value):
		doublejump_count = clampi(value, 0, MAX_DOUBLE_JUMP_COUNT)
		if is_node_ready():
			_on_doublejump_count_changed()

var score = 0

const MONEY_PER_SCORE = 0.25

const max_lives = 3
var live_count = max_lives
signal lives_changed(new_lives: int)

signal game_over(final_score: int, earned: int, is_record: bool)
var is_over = false

var chunks : Array[Chunk] = []
var next_spawn_x = -200.0 #layout edge shit like that
var spawned_start = false
var last_scene = PackedScene

func _ready() -> void:
	_fill_chunks()
	_update_life_ui()
	_on_dash_count_changed()
	UISound.hook_buttons(self)

func _physics_process(delta: float) -> void:
	current_speed = minf(current_speed + SPEED_INCREASE * delta, MAX_SPEED)
	background.autoscroll.x = current_speed * -0.5

	var speed = current_speed + (DASH_BONUS_SPEED if dash_bonus_active else 0.0)
	var dx = speed * delta

	next_spawn_x -= dx
	for chunk in chunks:
		chunk.position.x -= dx

	#remove chunks JUST IN CASE I FORGOT
	while not chunks.is_empty() and chunks[0].position.x + chunks[0].width < DESPAWN_X:
		chunks.pop_front().queue_free()

	_fill_chunks()

func _fill_chunks() -> void:
	while next_spawn_x < SPAWN_AHEAD_X:
		_spawn_chunk()

func _spawn_chunk() -> void:
	var scene: PackedScene
	if not spawned_start and start_chunk:
		scene = start_chunk
		spawned_start = true
	elif start_chunk and chunks_until_rest <= 0:
		scene = start_chunk
		chunks_until_rest = randi_range(REST_MIN, REST_MAX)
	else:
		scene = _pick_chunk()
		chunks_until_rest -= 1
	last_scene = scene

	var chunk: Chunk = scene.instantiate()
	chunk.position = Vector2(next_spawn_x, 0)
	chunk_holder.add_child(chunk)
	chunks.append(chunk)
	next_spawn_x += chunk.width
	
func _pick_chunk() -> PackedScene:
	if layouts.size() == 1:
		return layouts[0]

	var scene: PackedScene = layouts.pick_random()
	while scene == last_scene:
		scene = layouts.pick_random()
	return scene

func _on_score_timer_timeout() -> void:
	if is_over:
		return
	score += 150 if dash_bonus_active else 1
	$UI/ScoreLabel.text = "Score : " + _fmt(score)

func _update_life_ui() -> void:
	var anim = str(maxi(live_count, 0))
	if life_ui.sprite_frames.has_animation(anim):
		life_ui.play(anim)

func lose_life() -> void:
	live_count -= 1
	lives_changed.emit(live_count)
	_update_life_ui()
	$Sound/PlayerHurt.play()
	if live_count <= 0:
		_game_over()

func _on_dash_timer_timeout() -> void:
	dash_count += 1

func _on_dash_count_changed() -> void:
	var anim = str(dash_count)
	if dash_ui.sprite_frames.has_animation(anim):
		dash_ui.play(anim)

	if dash_count < MAX_DASH_COUNT and $DashTimer.is_stopped():
		$DashTimer.start()

func _on_double_jump_timer_timeout() -> void:
	doublejump_count += 1

func _on_doublejump_count_changed() -> void:
	var anim = str(doublejump_count)
	if jump_ui.sprite_frames.has_animation(anim):
		jump_ui.play(anim)

	if doublejump_count < MAX_DOUBLE_JUMP_COUNT and $DoubleJumpTimer.is_stopped():
		$DoubleJumpTimer.start()

func _game_over() -> void:
	if is_over:
		return
	is_over = true
	dash_bonus_active = false

	_play_explosion()
	
	var earned = int(score * MONEY_PER_SCORE)
	PlayerData.add_money(earned)
	var is_record = PlayerData.submit_score(score)
	
	game_over.emit(score, earned, is_record)

func _play_explosion() -> void:
	explosion.global_position = player.global_position
	player.queue_free()

	explosion.modulate.a = 1.0
	explosion.visible = true
	if explosion.has_method("play"):
		explosion.play()
	$Sound/PlayerDeath.play()

	var tw = create_tween()
	tw.tween_interval(EXPLOSION_HOLD)
	tw.tween_property(explosion, "modulate:a", 0.0, EXPLOSION_FADE)
	tw.tween_callback(explosion.hide)

#formatting
func _fmt(n: int) -> String:
	var s = str(absi(n))
	var out = ""
	for i in s.length():
		if i > 0 and (s.length() - i) % 3 == 0:
			out += "."
		out += s[i]
	return ("-" if n < 0 else "") + out
