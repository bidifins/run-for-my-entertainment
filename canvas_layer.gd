extends CanvasLayer

const BLOCK_COUNT := 8
const BLOCK_COLOR := Color(0.1, 0.1, 0.1)
const BLOCK_TIME := 0.6    # how long each block takes to move
const STAGGER := 0.12      # delay between one block and the next
const HOLD_TIME := 0.3     # how long the screen stays fully covered

var blocks: Array[ColorRect] = []
var blocker: Control
var busy := false

func _ready() -> void:
	# invisible full-screen control, used only to block clicks during a transition
	blocker = Control.new()
	blocker.set_anchors_preset(Control.PRESET_FULL_RECT)
	blocker.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(blocker)

	for i in BLOCK_COUNT:
		var r := ColorRect.new()
		r.color = BLOCK_COLOR
		r.mouse_filter = Control.MOUSE_FILTER_IGNORE
		blocker.add_child(r)
		blocks.append(r)
	_reset_blocks()


func _reset_blocks() -> void:
	var screen := get_viewport().get_visible_rect().size
	var w := screen.x / BLOCK_COUNT
	for i in BLOCK_COUNT:
		blocks[i].size = Vector2(ceilf(w) + 1.0, screen.y)   # +1 avoids thin gaps
		blocks[i].position = Vector2(i * w, screen.y)        # waiting below the screen


func change_scene(path: String) -> void:
	if busy:
		return
	busy = true
	blocker.mouse_filter = Control.MOUSE_FILTER_STOP
	_reset_blocks()
	var screen := get_viewport().get_visible_rect().size

	# 1) blocks rise up and cover the screen
	var tw := create_tween().set_parallel(true)
	for i in BLOCK_COUNT:
		tw.tween_property(blocks[i], "position:y", 0.0, BLOCK_TIME) \
			.set_delay(i * STAGGER).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	await tw.finished

	await get_tree().create_timer(HOLD_TIME).timeout

	# 2) switch scene while everything is covered
	get_tree().change_scene_to_file(path)
	await get_tree().process_frame

	# 3) blocks keep going up and leave through the top
	var tw2 := create_tween().set_parallel(true)
	for i in BLOCK_COUNT:
		tw2.tween_property(blocks[i], "position:y", -screen.y, BLOCK_TIME) \
			.set_delay(i * STAGGER).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN)
	await tw2.finished

	_reset_blocks()
	blocker.mouse_filter = Control.MOUSE_FILTER_IGNORE
	busy = false
	
	# thx you satan (claude) for this
