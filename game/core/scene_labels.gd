class_name SceneLabels
extends Control
## Draws the measured facts over the 3D scene: lines, arrows and short texts at world positions.

const INK := Color("1f2630")
const LINE := Color("ffffff")

## Each mark: { kind: "line" / "arrow" / "ring" / "path" / "text", a, b, text, faint }. "a" and "b" are positions in the stage.
var marks : Array = []
var camera : Camera3D
## The answer panel covers the left of the screen, up to here.
var left_edge : float = 0.0
## What the words stand on, and how they look. A panel with another look changes these.
var tag : StyleBox = Paper.box(Paper.PAGE, Paper.LEATHER, 3, 0, 6)
var tag_ink : Color = Paper.INK
var tag_font : Font = Paper.BOLD
var tag_room : float = 14.0
var tag_size : int = 28


func _ready() -> void:
	mouse_filter = MOUSE_FILTER_IGNORE
	set_anchors_and_offsets_preset(PRESET_FULL_RECT)


func _process(_delta: float) -> void:
	queue_redraw()


func _draw() -> void:
	if camera == null:
		return
	var stage : Node3D = camera.get_parent()
	for mark in marks:
		var a := camera.unproject_position(stage.to_global(mark.a))
		var b := camera.unproject_position(stage.to_global(mark.get("b", mark.a)))
		var strength : float = 0.35 if mark.get("faint", false) else 1.0
		match mark.kind:
			"line", "arrow":
				var dashed : bool = mark.get("faint", false)
				for look in [[INK, 7.0], [LINE, 3.0]]:
					if dashed:
						draw_dashed_line(a, b, Color(look[0], strength), look[1] * 0.7, 14.0)
					else:
						draw_line(a, b, look[0], look[1])
				if mark.kind == "line" and not dashed:
					var across := (b - a).normalized().orthogonal() * 12.0
					for end in [a, b]:
						draw_line(end - across, end + across, INK, 7.0)
						draw_line(end - across, end + across, LINE, 3.0)
				if mark.kind == "arrow":
					var back := (a - b).normalized() * 22.0
					draw_colored_polygon([b, b + back.rotated(0.45), b + back.rotated(-0.45)], LINE)
			"path":
				var way := PackedVector2Array(mark.points.map(func(point): return camera.unproject_position(stage.to_global(point))))
				draw_polyline(way, Color(INK, 0.55), 6.0, true)
				draw_polyline(way, Color(LINE, 0.8), 2.5, true)
			"ring":
				draw_arc(a, mark.size, 0, TAU, 32, INK, 6.0, true)
				draw_arc(a, mark.size, 0, TAU, 32, LINE, 2.5, true)
		if mark.get("text", ""):
			_draw_text(_seen_part(a, b), mark.get("shift", Vector2.ZERO), mark.text)


## The middle of the part of a line that is in view, or INF when none of it is.
func _seen_part(a: Vector2, b: Vector2) -> Vector2:
	var view := Rect2(left_edge, 0, maxf(size.x - left_edge, 0.0), size.y)
	var seen := []
	for i in 41:
		var spot := a.lerp(b, i / 40.0)
		if view.has_point(spot):
			seen.append(spot)
	return Vector2.INF if seen.is_empty() else (seen[0] + seen[-1]) / 2.0


func _draw_text(at: Vector2, shift: Vector2, text: String) -> void:
	if at == Vector2.INF:
		return
	text = tr(CourseWords.say(text))
	var font := tag_font
	var extent := font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, tag_size)
	# Beside the answer panel, under the health bars and inside the window.
	var low := Vector2(left_edge + extent.x / 2.0 + 30.0, 125.0)
	at = (at + shift).clamp(low, low.max(size - extent / 2.0 - Vector2(30, 20)))
	var box := Rect2(at - extent / 2.0, extent).grow_individual(tag_room, 4, tag_room, 4)
	draw_style_box(tag, box)
	draw_string(font, Vector2(at.x - extent.x / 2.0, at.y - extent.y / 2.0 + font.get_ascent(tag_size)), text, HORIZONTAL_ALIGNMENT_LEFT, -1, tag_size, tag_ink)
