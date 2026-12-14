extends Panel

signal purchase_failed

@export var part := "body"

@onready var grid: GridContainer = $ScrollContainer/GridContainer
@onready var title: Label = $Label

const GAP = 16
const OUTLINE = 3
const EQUIPPED_OUTLINE = 5
const EQUIPPED_COLOR = Color("#ffd60a")
const FONT = preload("res://asset/FingerPaint-Regular.ttf")
const FONT_SIZE = 20

var _dirty = true

func _ready() -> void:
	title.text = part.capitalize()
	grid.add_theme_constant_override("h_separation", GAP)
	grid.add_theme_constant_override("v_separation", GAP)
	PlayerData.money_changed.connect(func(_m): _mark_dirty())
	PlayerData.colors_changed.connect(_mark_dirty)
	visibility_changed.connect(_refresh_if_needed)
	_refresh_if_needed()

func _refresh() -> void:
	for c in grid.get_children():
		grid.remove_child(c)
		c.queue_free()
	for id in ShopCatalog.COLORS:
		grid.add_child(_make_item_button(id))
	UISound.hook_buttons(grid)

func _make_item_button(id: String) -> Button:
	var item: Dictionary = ShopCatalog.COLORS[id]
	var color = Color(item["color"])

	var is_equipped := PlayerData.get_part_color_id(part) == id
	var status: String
	if is_equipped:
		status = "Equipped"
	elif PlayerData.owns_color(part, id):
		status = "Owned"
	else:
		status = "$" + str(item["price"])

	var b = Button.new()
	b.custom_minimum_size = Vector2(210, 120)
	b.text = item["name"] + "\n" + status
	b.pressed.connect(_on_item_pressed.bind(id))

	var border_color := EQUIPPED_COLOR if is_equipped else color.darkened(0.45)
	var border_width := EQUIPPED_OUTLINE if is_equipped else OUTLINE

	var normal = _make_style(color, border_color, border_width)
	var hover = _make_style(color.lightened(0.15), border_color, border_width)
	var pressed = _make_style(color.darkened(0.15), border_color, border_width)

	b.add_theme_stylebox_override("normal", normal)
	b.add_theme_stylebox_override("hover", hover)
	b.add_theme_stylebox_override("pressed", pressed)
	b.add_theme_stylebox_override("focus", normal)
	b.add_theme_font_override("font", FONT)

	var text_color := Color.BLACK if color.get_luminance() > 0.5 else Color.WHITE
	for key in ["font_color", "font_hover_color", "font_pressed_color", "font_focus_color"]:
		b.add_theme_color_override(key, text_color)
	return b

func _make_style(fill: Color, border: Color, width: int) -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	sb.bg_color = fill
	sb.border_color = border
	sb.set_border_width_all(width)
	sb.set_corner_radius_all(10)
	return sb

func _on_item_pressed(id: String) -> void:
	if not PlayerData.owns_color(part, id):
		if not PlayerData.buy_color(part, id):
			purchase_failed.emit()
			return
	PlayerData.set_part_color(part, id)

func _mark_dirty() -> void:
	_dirty = true
	_refresh_if_needed()

func _refresh_if_needed() -> void:
	if _dirty and is_visible_in_tree():
		_dirty = false
		_refresh()
