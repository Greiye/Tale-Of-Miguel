class_name GothicBox
extends StyleBox
## A frame that is drawn, not a picture, so it stays sharp at any size: a window, a button or a light sheet.

enum { WINDOW, PLATE, NOTE }

var kind : int = WINDOW
var fill : Color = Gothic.NIGHT
## For a button: normal, hover, pressed, hover_pressed, disabled, focus or chosen.
var state : String = "normal"
## How far the thin line bends in at the corners of a window.
var bend : float = 20.0
## Pointed arches along the top of a window.
var arches : bool = false

const ARCHES := 0.0


## "big": with arches along the top, for a page of its own.
static func window(margin: float = 34.0, corner: float = 20.0, big: bool = false) -> GothicBox:
	var made := GothicBox.new()
	made.bend = corner
	made.arches = big
	made.set_content_margin_all(margin)
	if big:
		made.content_margin_top = 16.0 + ARCHES + 14.0
	return made


static func plate(color: Color, what: String) -> GothicBox:
	var made := GothicBox.new()
	made.kind = PLATE
	made.fill = color
	made.state = what
	made.content_margin_left = 26.0
	made.content_margin_right = 26.0
	made.content_margin_top = 7.0
	made.content_margin_bottom = 7.0
	return made


## Aged parchment in a dark frame. Words on it want Gothic.PARCHMENT_INK.
static func note(margin: float = 20.0) -> GothicBox:
	var made := GothicBox.new()
	made.kind = NOTE
	made.set_content_margin_all(margin)
	return made


func _draw(on: RID, rect: Rect2) -> void:
	match kind:
		WINDOW: _draw_window(on, rect)
		PLATE: _draw_plate(on, rect)
		NOTE: _draw_note(on, rect)


func _plain(on: RID, rect: Rect2, ground: Color, edge: Color, width: int, round: int = 8) -> void:
	var box := StyleBoxFlat.new()
	box.bg_color = ground
	box.border_color = edge
	box.set_border_width_all(width)
	box.set_corner_radius_all(round)
	box.draw(on, rect)


func _draw_window(on: RID, rect: Rect2) -> void:
	_plain(on, rect, Gothic.NIGHT, Gothic.BRONZE_DARK, 2, 12)


func _draw_plate(on: RID, rect: Rect2) -> void:
	match state:
		"focus": _plain(on, rect.grow(3.0), Color.TRANSPARENT, Gothic.BRIGHT, 3, 10)
		"hover", "hover_pressed": _plain(on, rect, fill.lightened(0.14), Gothic.BRIGHT, 2)
		"pressed": _plain(on, rect, fill.darkened(0.35), Gothic.GOLD, 2)
		"disabled": _plain(on, rect, Color(fill.lerp(Gothic.NIGHT, 0.6), 0.7), Gothic.BRONZE_DARK, 1)
		"chosen": _plain(on, rect, fill.lightened(0.12), Gothic.GOLD, 4)
		_: _plain(on, rect, fill, Gothic.BRONZE, 1)


func _draw_note(on: RID, rect: Rect2) -> void:
	_plain(on, rect, Gothic.PARCHMENT, Gothic.BRONZE, 2)
