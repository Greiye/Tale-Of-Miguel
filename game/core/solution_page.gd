class_name SolutionPage
extends Control
## How a problem goes, step by step and with its own numbers, drawn as the panels of a comic. Shown after a miss,
## with the choice to run it back or to move on. Every encounter uses this page.

const NOTE := "Rewind starts the same one over, with the same numbers. What you lost stays lost. Getting it right now earns nothing, because you've just seen how. The same kind comes back another time, with new numbers."
const DARK := Color("1f2630")
const CAPTION := Color("c4d9ee")
const SHEET := Color("ffffff")
const POP_SECONDS := 0.22
const POP_WAIT := 0.12

var _panels : Array[Control] = []
var _gothic : bool = false


## "parts": [{ "words", "says": [], "slate": [] }], and perhaps "sheets": [[make, caption]] to look at, where "make" gets the room there is and returns a Control, or "mono" for code. "buttons": [[text, action]], the first one gets the focus.
static func make(title: String, parts: Array, note: String, buttons: Array, gothic: bool = false) -> SolutionPage:
	var page := SolutionPage.new()
	page._gothic = gothic
	page.theme = Gothic.theme() if gothic else Paper.theme()
	page.set_anchors_preset(Control.PRESET_FULL_RECT)
	page._build(title, parts, note, buttons)
	return page


func _build(title: String, parts: Array, note: String, buttons: Array) -> void:
	var shade := ColorRect.new()
	shade.color = Color(0.08, 0.07, 0.06, 0.6)
	shade.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(shade)
	var center := CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(center)
	var paper := PanelContainer.new()
	paper.add_theme_stylebox_override("panel", GothicBox.window(34, 22, true) if _gothic else Paper.box(Paper.PAGE, DARK, 7, 28, 3))
	paper.custom_minimum_size.x = 1640
	center.add_child(paper)
	var column := VBoxContainer.new()
	paper.add_child(column)
	column.add_child(Gothic.heading(title, 40) if _gothic else Paper.label(title, 40, DARK, true))
	var scroll := ScrollContainer.new()
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	scroll.focus_mode = Control.FOCUS_ALL # so a gamepad can scroll it
	column.add_child(scroll)
	var edge := MarginContainer.new() # room for the shadows of the panels
	edge.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	edge.add_theme_constant_override("margin_right", 20)
	edge.add_theme_constant_override("margin_bottom", 12)
	scroll.add_child(edge)
	var list := VBoxContainer.new()
	list.add_theme_constant_override("separation", 18)
	edge.add_child(list)
	for part in parts:
		list.add_child(_words(part.words, 25, Gothic.TEXT if _gothic else Paper.INK, true))
		var grid := GridContainer.new()
		grid.columns = mini(maxi(part.says.size(), 1), 3 if part.says.size() in [3, 5, 6] else 2)
		grid.add_theme_constant_override("h_separation", 20)
		grid.add_theme_constant_override("v_separation", 20)
		_place(list, grid, part)
		for i in part.says.size():
			grid.add_child(_panel(i + 1, part.says[i], part.slate[i], part.get("mono", false)))
	column.add_child(_words(note, 23, Gothic.SOFT if _gothic else Paper.FADED))
	var row := HBoxContainer.new()
	column.add_child(row)
	for entry in buttons:
		var button := Gothic.button(entry[0], entry[1], Gothic.MAIN if row.get_child_count() == 0 else Gothic.ORDINARY) if _gothic else Paper.button(entry[0], entry[1])
		button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		row.add_child(button)
	(row.get_child(0) as Button).grab_focus.call_deferred()
	# As high as it needs to be, up to what the screen has room for.
	var fit := func(): scroll.custom_minimum_size.y = minf(edge.get_combined_minimum_size().y, maxf(size.y - (350.0 if _gothic else 297.0), 200.0))
	edge.minimum_size_changed.connect(fit)
	resized.connect(fit)
	ready.connect(fit)


func _words(text: String, font_size: int, color: Color, bold: bool = false) -> Label:
	return Gothic.label(text, font_size, color, bold) if _gothic else Paper.label(text, font_size, color, bold)


## The sheets stand to the left of the steps, two of them one above the other, so they can be compared.
func _place(list: VBoxContainer, grid: GridContainer, part: Dictionary) -> void:
	var sheets : Array = part.get("sheets", [])
	if sheets.is_empty():
		list.add_child(grid)
		return
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 20)
	list.add_child(row)
	var side := VBoxContainer.new()
	side.add_theme_constant_override("separation", 8)
	row.add_child(side)
	for entry in sheets:
		var paper := PanelContainer.new()
		paper.add_theme_stylebox_override("panel", Paper.box(SHEET, DARK, 5, 10, 2))
		paper.add_child(entry[0].call(Vector2(588, 252) if sheets.size() > 1 else Vector2(700, 480)))
		side.add_child(paper)
		side.add_child(Paper.label(entry[1], 22, Paper.INK, true))
	grid.columns = 1 if part.says.size() < 4 else 2
	grid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(grid)


## One step: the reason on a caption, what gets written below it.
func _panel(number: int, says: String, slate: String, mono: bool = false) -> Control:
	var panel := PanelContainer.new()
	var frame := Gothic.field(0, Gothic.BRONZE, 3) if _gothic else Paper.box(Color("ffffff"), DARK, 5, 0, 2)
	if not _gothic:
		frame.shadow_color = Color(DARK, 0.85)
		frame.shadow_offset = Vector2(7, 7)
		frame.shadow_size = 1
	panel.add_theme_stylebox_override("panel", frame)
	panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var column := VBoxContainer.new()
	column.add_theme_constant_override("separation", 0)
	panel.add_child(column)
	var caption := PanelContainer.new()
	var strip := Gothic.flat(Gothic.FILLS[Gothic.MAIN], Gothic.BRONZE, 0, 12) if _gothic else Paper.box(CAPTION, DARK, 0, 12, 0)
	strip.border_width_bottom = 2 if _gothic else 4
	caption.add_theme_stylebox_override("panel", strip)
	column.add_child(caption)
	var line := HBoxContainer.new()
	caption.add_child(line)
	var badge := PanelContainer.new()
	badge.add_theme_stylebox_override("panel", Paper.box(Gothic.NIGHT_LOW, Gothic.GOLD, 2, 4, 22) if _gothic else Paper.box(DARK, DARK, 0, 4, 22))
	badge.custom_minimum_size = Vector2(44, 44)
	badge.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
	var figure := _words(str(number), 24, Gothic.BRIGHT if _gothic else Color("ffffff"), true)
	figure.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	figure.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	badge.add_child(figure)
	line.add_child(badge)
	var reason := _words(says, 22, Gothic.TEXT if _gothic else DARK)
	reason.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	line.add_child(reason)
	var body := MarginContainer.new()
	body.size_flags_vertical = Control.SIZE_EXPAND_FILL
	for side in ["left", "right", "top", "bottom"]:
		body.add_theme_constant_override("margin_" + side, 16)
	column.add_child(body)
	var written := _words(slate, 27, Gothic.BRIGHT if _gothic else DARK, true)
	if mono:
		written.add_theme_font_override("font", Gothic.CODE_FONT)
		written.add_theme_font_size_override("font_size", 23)
	written.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	written.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	written.size_flags_vertical = Control.SIZE_EXPAND_FILL
	body.add_child(written)
	_panels.append(panel)
	return panel


## The panels land one after the other. The buttons work from the start.
func _ready() -> void:
	for i in _panels.size():
		var panel := _panels[i]
		panel.modulate.a = 0.0
		var pop := create_tween()
		pop.tween_interval(POP_WAIT * i)
		pop.tween_callback(func(): panel.pivot_offset = panel.size / 2.0)
		pop.tween_property(panel, "modulate:a", 1.0, POP_SECONDS)
		pop.parallel().tween_property(panel, "scale", Vector2.ONE, POP_SECONDS).from(Vector2.ONE * 1.12).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
