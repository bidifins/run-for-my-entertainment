extends Control

@onready var setting_pan = $Setting_panel
@onready var credit_pan = $Credit_panel
@onready var HTP_pan = $HTP_panel
@onready var HTP_pan2 = $HTP_panel2
@onready var HTP_pan3 = $HTP_panel3
@onready var HTP_pan4 = $HTP_panel4

var htp_pages = 0
var ui_overlap = false

var rest_pos := {} 
var tweens := {}  

const SLIDE_IN_TIME := 0.35
const SLIDE_OUT_TIME := 0.25

func _ready() -> void:
	for p in [setting_pan, credit_pan, HTP_pan, HTP_pan2, HTP_pan3, HTP_pan4]:
		rest_pos[p] = p.position 
		p.visible = false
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

func _on_setting_button_pressed() -> void:
	if not ui_overlap:
		slide_in(setting_pan, Vector2.LEFT)
		ui_overlap = true

func _on_setting_button_close_pressed() -> void:
	if ui_overlap:
		slide_out(setting_pan, Vector2.LEFT)
		ui_overlap = false

func _on_credit_button_pressed() -> void:
	if not ui_overlap:
		slide_in(credit_pan, Vector2.RIGHT)
		ui_overlap = true

func _on_credit_button_panel_pressed() -> void:
	if ui_overlap:
		slide_out(credit_pan, Vector2.RIGHT)
		ui_overlap = false

func _on_htp_button_pressed() -> void:
	if not ui_overlap:
		htp_pages = 1
		ui_overlap = true
		slide_in(HTP_pan, Vector2.DOWN)

func _on_htp_close_button_pressed() -> void:
	if ui_overlap:
		if htp_pages == 1:
			slide_out(HTP_pan, Vector2.DOWN)
		elif htp_pages == 2:
			slide_out(HTP_pan2, Vector2.DOWN)
		elif htp_pages == 3:
			slide_out(HTP_pan3, Vector2.DOWN)
		elif htp_pages == 4:
			slide_out(HTP_pan4, Vector2.DOWN)
		htp_pages = 0
		ui_overlap = false

func _on_htp_next_1_pressed() -> void:
	htp_pages = 2
	slide_out(HTP_pan, Vector2.DOWN)
	slide_in(HTP_pan2, Vector2.DOWN)

func _on_htp_previous_1_pressed() -> void:
	htp_pages = 1
	slide_out(HTP_pan2, Vector2.DOWN)
	slide_in(HTP_pan, Vector2.DOWN)

func _on_htp_next_2_pressed() -> void:
	htp_pages = 3
	slide_out(HTP_pan2, Vector2.DOWN)
	slide_in(HTP_pan3, Vector2.DOWN)

func _on_htp_previous_2_pressed() -> void:
	htp_pages = 2
	slide_out(HTP_pan3, Vector2.DOWN)
	slide_in(HTP_pan2, Vector2.DOWN)

func _on_htp_next_3_pressed() -> void:
	htp_pages = 4
	slide_out(HTP_pan3, Vector2.DOWN)
	slide_in(HTP_pan4, Vector2.DOWN)

func _on_htp_previous_4_pressed() -> void:
	htp_pages = 3
	slide_out(HTP_pan4, Vector2.DOWN)
	slide_in(HTP_pan3, Vector2.DOWN)
