extends Control

@onready var panels := {
	"visor": $Visor_Panel,
	"head": $Head_Panel,
	"body": $Body_Panel,
	"legs": $Legs_Panel,
}
@onready var money_label : Label = $Money_Label

var current_part = ""

func _ready() -> void:
	for part in panels:
		panels[part].visible = false
		panels[part].purchase_failed.connect(_flash_money)

	$Visor_Button.pressed.connect(open_part.bind("visor"))
	$Head_Button.pressed.connect(open_part.bind("head"))
	$Body_Button.pressed.connect(open_part.bind("body"))
	$Legs_Button.pressed.connect(open_part.bind("legs"))

	PlayerData.money_changed.connect(_update_money)
	_update_money(PlayerData.money)
	UISound.hook_buttons(self)

func open_part(part: String) -> void:
	# pressing the same button again closes the panel
	current_part = "" if current_part == part else part
	for p in panels:
		panels[p].visible = (p == current_part)

func _update_money(m: int) -> void:
	money_label.text = "$" + str(m)

func _flash_money() -> void:
	var tw := create_tween()
	tw.tween_property(money_label, "modulate", Color.RED, 0.1)
	tw.tween_property(money_label, "modulate", Color.WHITE, 0.3)
