extends Control

@onready var panels := {
	"visor": $Visor_Panel,
	"head": $Head_Panel,
	"body": $Body_Panel,
	"legs": $Legs_Panel,
}
@onready var money_label : Label = $Money_Label

var rest_pos = {} 
var tweens = {}

const SLIDE_IN_TIME = 0.35
const SLIDE_OUT_TIME = 0.25

var current_part = "visor"

func _ready() -> void:
	for part in panels:
		rest_pos[panels[part]] = panels[part].position
		panels[part].visible = (part == current_part)
		panels[part].purchase_failed.connect(_flash_money)

	$Visor_Button.pressed.connect(open_part.bind("visor"))
	$Head_Button.pressed.connect(open_part.bind("head"))
	$Body_Button.pressed.connect(open_part.bind("body"))
	$Legs_Button.pressed.connect(open_part.bind("legs"))

	PlayerData.money_changed.connect(_update_money)
	_update_money(PlayerData.money)
	UISound.hook_buttons(self)

# Vector2.LEFT, RIGHT, UP or DOWN cause i keep forgetting somehow
func slide_in(panel: Control, from: Vector2) -> void:
	_kill_tween(panel)
	var screen := get_viewport_rect().size
	panel.position = rest_pos[panel] + from * screen
	panel.visible = true
	var tw := create_tween()
	tweens[panel] = tw
	tw.tween_property(panel, "position", rest_pos[panel], SLIDE_IN_TIME) \
		.set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)

func slide_out(panel: Control, to: Vector2) -> void:
	_kill_tween(panel)
	var screen := get_viewport_rect().size
	var tw := create_tween()
	tweens[panel] = tw
	tw.tween_property(panel, "position", rest_pos[panel] + to * screen, SLIDE_OUT_TIME) \
		.set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN)
	tw.tween_callback(panel.hide)

func _kill_tween(panel: Control) -> void:
	if tweens.has(panel) and tweens[panel]:
		tweens[panel].kill()

func open_part(part: String) -> void:
	if part == current_part:
		return

	slide_out(panels[current_part], Vector2.DOWN)
	slide_in(panels[part], Vector2.DOWN)
	current_part = part

func _update_money(m: int) -> void:
	money_label.text = "$" + str(m)

func _flash_money() -> void:
	var tw := create_tween()
	tw.tween_property(money_label, "modulate", Color.RED, 0.1)
	tw.tween_property(money_label, "modulate", Color.WHITE, 0.3)
