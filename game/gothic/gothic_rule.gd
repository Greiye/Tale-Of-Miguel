class_name GothicRule
extends Control
## A thin gold rule that fades out. Beside a heading, or across a page.

## 1: the diamond is on the right. -1: on the left. 0: in the middle.
var side : int = 0


static func make(at: int = 0) -> GothicRule:
	var made := GothicRule.new()
	made.side = at
	made.custom_minimum_size = Vector2(36, 14)
	made.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	made.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return made


func _draw() -> void:
	var y := size.y / 2.0
	var on := get_canvas_item()
	var faint := Color(Gothic.GOLD, 0.0)
	var parts := [[0.0, size.x / 2.0], [size.x, size.x / 2.0]] if side == 0 else [[0.0, size.x] if side > 0 else [size.x, 0.0]]
	for part in parts: # from nothing to gold at the diamond
		var from := Vector2(part[0], y)
		var to := Vector2(part[1], y)
		GothicPen.area(on, PackedVector2Array([from + Vector2(0, -0.8), to + Vector2(0, -0.8), to + Vector2(0, 0.8), from + Vector2(0, 0.8)]), PackedColorArray([faint, Gothic.GOLD, Gothic.GOLD, faint]))
