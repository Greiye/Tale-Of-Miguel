class_name RewindFilm
extends CanvasLayer
## Lies over the picture while a scene runs backwards: jumping lines, less colour and a sign in the corner.

const LOOK := preload("res://game/core/rewind.gdshader")

## Draws something of the encounter's own on top, called with the control to draw on and the share.
var also_draw : Callable
## From 0, everything still out, to 1, all back.
var share : float = 0.0
## The dark look instead of the yellow sign.
var gothic : bool = false
var _front : Control


static func start(over: Node) -> RewindFilm:
	var film := RewindFilm.new()
	over.add_child(film)
	return film


func _ready() -> void:
	layer = 60
	var sheet := ColorRect.new()
	sheet.set_anchors_preset(Control.PRESET_FULL_RECT)
	sheet.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var look := ShaderMaterial.new()
	look.shader = LOOK
	sheet.material = look
	add_child(sheet)
	_front = Control.new()
	_front.set_anchors_preset(Control.PRESET_FULL_RECT)
	_front.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_front.draw.connect(_draw_front)
	add_child(_front)


func _process(_delta: float) -> void:
	_front.queue_redraw()


func _draw_front() -> void:
	if also_draw.is_valid():
		also_draw.call(_front, share)
	var dark := SolutionPage.DARK
	var corner := Vector2(56, 48)
	if gothic:
		_draw_gothic_sign(corner)
		return
	_front.draw_rect(Rect2(corner, Vector2(330, 84)), dark)
	_front.draw_rect(Rect2(corner + Vector2(5, 5), Vector2(320, 74)), SolutionPage.CAPTION)
	for i in 2:
		var tip := corner + Vector2(26 + i * 34 - 4.0 * sin(Time.get_ticks_msec() * 0.012), 42)
		_front.draw_colored_polygon(PackedVector2Array([tip, tip + Vector2(32, -22), tip + Vector2(32, 22)]), dark)
	_front.draw_string(Paper.BOLD, corner + Vector2(118, 56), tr("REWIND"), HORIZONTAL_ALIGNMENT_LEFT, -1, 40, dark)


func _draw_gothic_sign(corner: Vector2) -> void:
	_front.draw_style_box(GothicBox.plate(Gothic.FILLS[Gothic.MAIN], "chosen"), Rect2(corner, Vector2(360, 88)))
	for i in 2:
		var tip := corner + Vector2(64 + i * 30 - 4.0 * sin(Time.get_ticks_msec() * 0.012), 44)
		_front.draw_colored_polygon(PackedVector2Array([tip, tip + Vector2(26, -18), tip + Vector2(26, 18)]), Gothic.BRIGHT)
	_front.draw_string(Gothic.heading_font(), corner + Vector2(142, 57), tr("Rewind"), HORIZONTAL_ALIGNMENT_LEFT, -1, 38, Gothic.BRIGHT)


func stop() -> void:
	queue_free()
