class_name GothicBar
extends ProgressBar
## A bar in a casing with pointed ends, with its number on it and a round emblem before it.

## The emblem: "heart" or "gem".
var emblem : String = "heart"
var colors : Array = Gothic.HEALTH


static func make(sign_name: String, from_to: Array) -> GothicBar:
	var made := GothicBar.new()
	made.emblem = sign_name
	made.colors = from_to
	made.show_percentage = false
	made.custom_minimum_size = Vector2(270, 44)
	for look in ["background", "fill"]:
		made.add_theme_stylebox_override(look, StyleBoxEmpty.new())
	return made


func _draw() -> void:
	var on := get_canvas_item()
	var r := size.y / 2.0
	var casing := Rect2(r, size.y * 0.16, size.x - r, size.y * 0.68)
	var tip := casing.size.y * 0.5
	GothicPen.area(on, GothicPen.pointed(casing, tip), PackedColorArray([Gothic.NIGHT_LOW]))
	var room := casing.grow(-4.0)
	var share := clampf((value - min_value) / maxf(max_value - min_value, 0.001), 0.0, 1.0)
	if share > 0.0:
		var x := room.position.x + r + (room.size.x - r) * share
		var full := GothicPen.pointed(room, tip * 0.8)
		var cut := PackedVector2Array([Vector2(-9, -9), Vector2(x, -9), Vector2(x, size.y + 9), Vector2(-9, size.y + 9)])
		for piece in Geometry2D.intersect_polygons(full, cut):
			var tints := PackedColorArray()
			for point in piece:
				tints.append((colors[0] as Color).lerp(colors[1], clampf((point.x - room.position.x) / room.size.x, 0.0, 1.0)))
			GothicPen.area(on, piece, tints)
	GothicPen.closed(on, GothicPen.pointed(casing, tip), Gothic.BRONZE, 2.4)
	var middle := Vector2(r, r)
	draw_circle(middle, r - 1.0, Gothic.BRONZE_DARK, true, -1.0, true)
	draw_circle(middle, r - 3.5, Gothic.NIGHT_LOW, true, -1.0, true)
	draw_arc(middle, r - 1.5, 0.0, TAU, 40, Gothic.GOLD, 1.6, true)
	_draw_emblem(on, middle, r * 0.5)
	var words := "%d" % ceili(value)
	var font := Gothic.BOLD_FONT
	var font_size := 22
	var wide := font.get_string_size(words, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size).x
	var at := Vector2(casing.get_center().x + r * 0.5 - wide / 2.0, casing.get_center().y + font.get_ascent(font_size) * 0.38)
	draw_string_outline(font, at, words, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size, 6, Color(0.05, 0.05, 0.08, 0.85))
	draw_string(font, at, words, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size, Color.WHITE)


func _draw_emblem(on: RID, at: Vector2, r: float) -> void:
	var tint : Color = colors[1]
	if emblem == "gem":
		var shape := PackedVector2Array([Vector2(0, -1.1), Vector2(0.75, -0.35), Vector2(0, 1.1), Vector2(-0.75, -0.35)])
		GothicPen.area(on, Transform2D(0.0, Vector2.ONE * r, 0.0, at) * shape, PackedColorArray([tint.lightened(0.5), tint, tint.darkened(0.3), tint.lightened(0.2)]))
		return
	var shape := PackedVector2Array()
	for i in 25: # a heart
		var turn := TAU * i / 24.0
		shape.append(at + Vector2(16.0 * pow(sin(turn), 3.0), -(13.0 * cos(turn) - 5.0 * cos(2.0 * turn) - 2.0 * cos(3.0 * turn) - cos(4.0 * turn))) * r / 15.0)
	shape.resize(24)
	GothicPen.area(on, shape, PackedColorArray([tint]))
