class_name GothicSky
extends Control
## The background of a menu: one plain shade into another. Nothing on it moves.


func _init() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE


func _draw() -> void:
	GothicPen.shaded(get_canvas_item(), Rect2(Vector2.ZERO, size), Gothic.SKY_TOP, Gothic.SKY_LOW)
