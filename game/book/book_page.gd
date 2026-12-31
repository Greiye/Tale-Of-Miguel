class_name BookPage
extends Control
## One page of an open book: aged paper, a line at the top, what is written on it, and its number.

const SIZE := Vector2(800, 880)
const MARGIN := 62.0
const PAPER := Color("ead9b2")
const EDGE := Color("b99a63")
const RUBRIC := Gothic.PARCHMENT_GOLD
const TEXT := 25

var number : int = 0
var is_left : bool = true
var column : VBoxContainer
## Darkens it while it turns, 0 to 1.
var shade : float = 0.0:
	set(value):
		shade = value
		_shadow.color = Color(0.18, 0.1, 0.04, value)
var _shadow := ColorRect.new()


func _init(page_number: int, head: String) -> void:
	number = page_number
	is_left = number % 2 == 0
	size = SIZE
	custom_minimum_size = SIZE
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	if head:
		var top := Gothic.label(head, 19, Gothic.PARCHMENT_SOFT)
		top.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		top.position = Vector2(MARGIN, 26)
		top.size = Vector2(SIZE.x - MARGIN * 2.0, 26)
		add_child(top)
	column = VBoxContainer.new()
	column.position = Vector2(MARGIN, 66)
	column.size = Vector2(SIZE.x - MARGIN * 2.0, 0)
	column.add_theme_constant_override("separation", 13)
	add_child(column)
	var foot := Gothic.label(str(number + 1), 20, Gothic.PARCHMENT_SOFT)
	foot.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	foot.position = Vector2(0, SIZE.y - 46)
	foot.size = Vector2(SIZE.x, 28)
	add_child(foot)
	_shadow.size = SIZE
	_shadow.color = Color.TRANSPARENT
	_shadow.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_shadow)


static func room() -> float:
	return SIZE.y - 66.0 - 58.0


func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, SIZE), PAPER)
	var rng := RandomNumberGenerator.new()
	rng.seed = number * 31 + 5
	for i in 9: # age spots
		var spot := Vector2(rng.randf() * SIZE.x, rng.randf() * SIZE.y)
		var wide := rng.randf_range(8.0, 60.0)
		for k in 3:
			draw_circle(spot, wide * (1.0 - k * 0.28), Color(0.6, 0.4, 0.16, 0.022))
	for i in 34: # threads in the paper
		var from := Vector2(rng.randf() * SIZE.x, rng.randf() * SIZE.y)
		draw_line(from, from + Vector2(rng.randf_range(-26, 26), rng.randf_range(-7, 7)), Color(0.45, 0.3, 0.12, 0.08), 1.0, true)
	var spine := SIZE.x if is_left else 0.0
	var inward := -1.0 if is_left else 1.0
	_fade(spine, spine + inward * 90.0, 0.34)
	_fade(SIZE.x - spine, SIZE.x - spine - inward * 34.0, 0.12)
	draw_rect(Rect2(Vector2.ZERO, SIZE), EDGE, false, 2.0)


func _fade(from: float, to: float, strength: float) -> void:
	var dark := Color(0.35, 0.2, 0.07, strength)
	draw_polygon(PackedVector2Array([Vector2(from, 0), Vector2(to, 0), Vector2(to, SIZE.y), Vector2(from, SIZE.y)]), PackedColorArray([dark, Color(dark, 0.0), Color(dark, 0.0), dark]))
