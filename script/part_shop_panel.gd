extends Panel

signal purchase_failed

@export var part := "body"

@onready var grid: GridContainer = $ScrollContainer/GridContainer
@onready var title: Label = $Label

func _ready() -> void:
	title.text = part.capitalize()
	PlayerData.money_changed.connect(func(_m): _refresh())
	PlayerData.colors_changed.connect(_refresh)
	_refresh()

func _refresh() -> void:
	for c in grid.get_children():
		grid.remove_child(c)
		c.queue_free()
	for id in ShopCatalog.COLORS:
		grid.add_child(_make_item_button(id))
	UISound.hook_buttons(grid)

func _make_item_button(id: String) -> Button:
	var item: Dictionary = ShopCatalog.COLORS[id]
	var color := Color(item["color"])

	var status: String
	if PlayerData.get_part_color_id(part) == id:
		status = "Equipped"
	elif PlayerData.owns_color(part, id):
		status = "Owned"
	else:
		status = "$" + str(item["price"])

	var b := Button.new()
	b.custom_minimum_size = Vector2(120, 90)
	b.text = item["name"] + "\n" + status
	b.pressed.connect(_on_item_pressed.bind(id))

	var sb := StyleBoxFlat.new()
	sb.bg_color = color
	sb.set_corner_radius_all(8)
	for state in ["normal", "hover", "pressed", "focus"]:
		b.add_theme_stylebox_override(state, sb)
	var text_color := Color.BLACK if color.get_luminance() > 0.5 else Color.WHITE
	for key in ["font_color", "font_hover_color", "font_pressed_color"]:
		b.add_theme_color_override(key, text_color)
	return b

func _on_item_pressed(id: String) -> void:
	if not PlayerData.owns_color(part, id):
		if not PlayerData.buy_color(part, id):
			purchase_failed.emit()
			return
	PlayerData.set_part_color(part, id)
