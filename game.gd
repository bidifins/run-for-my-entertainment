extends Node2D

@export var layout_1 : Array[PackedScene]
@export var layout_2 : Array[PackedScene]
@export var layout_3 : Array[PackedScene]
@export var score_per_layout = 100

@onready var background = $Parallax2D
@onready var chunk_holder = $Chunks # layout container

const SPAWN_AHEAD_X = 2000.0 # layout spawner position
const DESPAWN_X = -300.0 # layout delete distance

const BASE_SPEED = 600.0
const MAX_SPEED = 1800.0
const SPEED_INCREASE = 5.0
const DASH_BONUS_SPEED = 1000.0
const MAX_DASH_COUNT = 3
const MAX_DOUBLE_JUMP_COUNT = 3

var current_speed = BASE_SPEED
var dash_bonus_active = false
var dash_count = 3

var doublejump_count = 3

var score = 0

const max_lives = 3
var live_count = max_lives

signal lives_changed(new_lives: int)
signal game_over

var layouts : Array = []
var chunks : Array[Chunk] = []
var next_spawn_x = -200.0 #layout edge shit like that

func _ready() -> void:
	layouts = [layout_1, layout_2, layout_3]
	_fill_chunks()
	$UI/LivesLabel.text = "Lives : " + str(live_count)
	$UI/DashCountLabel.text = "dashcount : " + str(dash_count)

func _physics_process(delta: float) -> void:
	current_speed = minf(current_speed + SPEED_INCREASE * delta, MAX_SPEED)
	background.autoscroll.x = current_speed * 0.5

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
	var pool : Array
	if score >= score_per_layout * layouts.size():
		pool = []
		for l in layouts:
			pool.append_array(l)
	else:
		pool = layouts[_current_layout()]

	var chunk: Chunk = pool.pick_random().instantiate()
	chunk.position = Vector2(next_spawn_x, 0)
	chunk_holder.add_child(chunk)
	chunks.append(chunk)
	next_spawn_x += chunk.width

func _current_layout() -> int:
	var index := floori(score / float(score_per_layout))
	return mini(index, layouts.size() - 1)

func _on_score_timer_timeout() -> void:
	score += 50 if dash_bonus_active else 1
	$UI/ScoreLabel.text = "Score : " + str(score)

func lose_life() -> void:
	live_count -= 1
	lives_changed.emit(live_count)
	$UI/LivesLabel.text = "Lives : " + str(live_count)
	if live_count <= 0:
		_game_over()

func _game_over() -> void:
	game_over.emit()
	get_tree().paused = true
	# show a Game Over panel here, with a Restart button that calls:
	# get_tree().paused = false
	# get_tree().reload_current_scene()
