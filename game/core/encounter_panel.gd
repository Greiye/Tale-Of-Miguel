class_name EncounterPanel
extends CanvasLayer
## The written side every encounter shares: the panel for the answers on the left, health, the clock, and the pages before,
## between and after. What is asked, and in which words, belongs to the panels that build on it. So does another look:
## _frame(), _title(), _words() and _button() are all there is to change.

const WIDTH := 640.0
const KEYS := ["1", "2", "3", "4", "5", ".", "Erase", "6", "7", "8", "9", "0", "Clear"]

## The scene this belongs to.
var scene : EncounterScene
var root : Control
var labels : SceneLabels
var fields : Array[LineEdit] = []
var notes : Array[Label] = []
var clock : Label
var _bars : Array[ProgressBar] = []
var _side : PanelContainer
var _page : Control
var _active : LineEdit
var _skip_note : PanelContainer
## How wide the panel on the left is.
var _width : float = WIDTH
## The window this side was drawn for. In a smaller one it shrinks, so that no button is ever out of reach.
var _drawn_for := Vector2(1400, 1080)
## How wide a window a page of its own needs to be shown in full.
var _page_needs : float = 1100.0
var _tag_room : float = 14.0


func _ready() -> void:
	layer = 45
	labels = SceneLabels.new()
	add_child(labels)
	root = Control.new()
	root.theme = Paper.theme()
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(root)
	_skip_note = PanelContainer.new()
	_skip_note.add_theme_stylebox_override("panel", _frame("card"))
	_skip_note.add_child(_plain("Space or click to skip", 22))
	root.add_child(_skip_note)
	_skip_note.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_RIGHT, Control.PRESET_MODE_MINSIZE, 28)
	_skip_note.grow_horizontal = Control.GROW_DIRECTION_BEGIN
	_skip_note.grow_vertical = Control.GROW_DIRECTION_BEGIN
	_add_bars()
	root.get_viewport().size_changed.connect(_fit)
	_fit()


func _fit() -> void:
	var window := root.get_viewport_rect().size
	var share := minf(1.0, minf(window.x / _drawn_for.x, window.y / _drawn_for.y))
	root.scale = Vector2.ONE * share
	root.size = window / share
	labels.tag_size = roundi(28 * clampf(share, 0.5, 1.0))
	labels.tag_room = _tag_room * clampf(share, 0.5, 1.0)
	_fit_page()
	if is_instance_valid(_side):
		labels.left_edge = taken()


## A page of its own has the whole window, so it needs to shrink less.
func _fit_page() -> void:
	if not is_instance_valid(_page):
		return
	var window := root.get_viewport_rect().size
	var share := minf(1.0, minf(window.x / _page_needs, window.y / 1060.0)) / root.scale.x
	_page.set_anchors_preset(Control.PRESET_TOP_LEFT)
	_page.scale = Vector2.ONE * share
	_page.size = root.size / share


## How much of the window the panel on the left takes when it is there.
func taken() -> float:
	return (_width + 40.0) * root.scale.x


func share_taken() -> float:
	return taken() / root.get_viewport_rect().size.x


## The same, but nothing while the panel is away.
func covered() -> float:
	return share_taken() if is_instance_valid(_side) else 0.0


func _add_bars() -> void:
	var row := HBoxContainer.new()
	row.set_anchors_and_offsets_preset(Control.PRESET_TOP_RIGHT, Control.PRESET_MODE_MINSIZE, 28)
	row.grow_horizontal = Control.GROW_DIRECTION_BEGIN
	row.add_theme_constant_override("separation", 28)
	root.add_child(row)
	for who in _who():
		var card := PanelContainer.new()
		card.add_theme_stylebox_override("panel", _frame("card"))
		row.add_child(card)
		var pair := HBoxContainer.new()
		card.add_child(pair)
		pair.add_child(_plain(who, 24, true))
		var bar := ProgressBar.new()
		bar.custom_minimum_size = Vector2(220, 26)
		bar.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		bar.show_percentage = false
		bar.add_theme_stylebox_override("background", Paper.box(Paper.PAGE_DARK, Paper.FADED, 2, 0, 4))
		bar.add_theme_stylebox_override("fill", Paper.box(Paper.RUST, Color.TRANSPARENT, 0, 0, 4))
		bar.value = 100
		pair.add_child(bar)
		_bars.append(bar)


## Whose bars there are.
func _who() -> Array:
	return ["You"]


func _process(_delta: float) -> void:
	if scene == null or scene.state == null:
		return
	_skip_note.visible = scene.busy
	if is_instance_valid(clock):
		clock.text = clock_text()
	for bar in _bars:
		bar.get_parent().get_parent().visible = scene.state.has_stakes()


## Health only changes on screen when the blow has landed.
func refresh_bars() -> void:
	_bars[0].value = scene.state.health


func clock_text() -> String:
	if not scene.state.timer_on:
		return "No timer"
	var left := ceili(scene.state.seconds_left() - 0.001)
	return "%d:%02d" % [floori(left / 60.0), left % 60]


func clear() -> void:
	for old in [_side, _page]:
		if is_instance_valid(old):
			old.queue_free()
	_side = null
	_page = null
	clock = null
	fields.clear()
	notes.clear()
	labels.left_edge = 0.0


#region The panel for the answers
func written() -> Array:
	return fields.map(func(field): return field.text.strip_edges())


func show_problems(problems: Array) -> void:
	for i in notes.size():
		notes[i].text = problems[i]
		notes[i].visible = problems[i] != ""


func _side_column() -> VBoxContainer:
	clear()
	_side = PanelContainer.new()
	_side.add_theme_stylebox_override("panel", _frame("side"))
	_side.position = Vector2(28, 28)
	_side.custom_minimum_size.x = _width
	root.add_child(_side)
	labels.left_edge = taken()
	var column := VBoxContainer.new()
	column.add_theme_constant_override("separation", 10)
	_side.add_child(column)
	return column


func _add_facts(column: VBoxContainer, title: String, facts: Array) -> void:
	column.add_child(HSeparator.new())
	column.add_child(Paper.label(title, 23, Paper.RUST, true))
	for fact in facts:
		var row := HBoxContainer.new()
		column.add_child(row)
		row.add_child(_wide(Paper.label(fact[0], 25)))
		row.add_child(_plain(fact[1], 27, true))
	column.add_child(HSeparator.new())


## A line to fill in: what is asked for, what it is counted in, what was written before and what to expect in it.
func _add_field(column: VBoxContainer, what: String, unit_text: String, text: String, hint: String) -> void:
	column.add_child(Paper.label(what, 25, Paper.INK, true))
	var row := HBoxContainer.new()
	column.add_child(row)
	var field := LineEdit.new()
	field.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	field.custom_minimum_size.y = 54
	field.max_length = 16
	field.placeholder_text = hint
	field.text = text
	field.caret_column = text.length()
	field.focus_entered.connect(func(): _active = field)
	field.text_changed.connect(func(_text): scene.keep_draft())
	var index := fields.size()
	field.text_submitted.connect(func(_text): scene.settle() if index == fields.size() - 1 else fields[index + 1].grab_focus())
	row.add_child(field)
	fields.append(field)
	var unit := _plain(unit_text, 25)
	unit.custom_minimum_size.x = 110
	row.add_child(unit)
	var note := Paper.label("", 21, Paper.RUST)
	note.hide()
	column.add_child(note)
	notes.append(note)


## On-screen keys, for a gamepad or a touch screen.
func _add_keys(column: VBoxContainer) -> void:
	var grid := GridContainer.new()
	grid.columns = 7
	grid.add_theme_constant_override("h_separation", 8)
	grid.add_theme_constant_override("v_separation", 8)
	column.add_child(grid)
	for key in _keys():
		var made := Paper.button(key, _press_key.bind(key))
		made.custom_minimum_size = Vector2(74, 46)
		made.focus_mode = Control.FOCUS_ALL if InputHelper.device_index != -1 else Control.FOCUS_NONE
		made.add_theme_font_size_override("font_size", 22 if key.length() == 1 else 17)
		for look in ["normal", "hover", "pressed"]:
			made.add_theme_stylebox_override(look, Paper.box(Paper.PAGE_DARK if look != "hover" else Paper.PAGE_DARK.lightened(0.3), Paper.FADED, 2, 6))
		grid.add_child(made)


func _keys() -> Array:
	return KEYS


func _press_key(key: String) -> void:
	if _active == null:
		return
	match key:
		"Clear": _active.text = ""
		"Erase": _active.text = _active.text.left(-1)
		_:
			if _active.text.length() < _active.max_length:
				_active.text += key
	_active.caret_column = _active.text.length()
	scene.keep_draft()
#endregion


#region Pages
func show_ready() -> void:
	pass


func show_pause() -> void:
	pass


func show_work() -> void:
	pass


func show_result(_coin_text: String, _buttons: Array) -> void:
	pass


## The pause page: what stands still, the timer, and the ways on from here.
func _pause_page(words: String, leave_text: String) -> void:
	var column := _sheet("Paused", 860)
	column.add_child(_words(words, 26))
	_add_timer(column)
	_add_row(column, [["Go on", scene.resume]], true)
	_add_more(column)
	var others := [[leave_text, scene.leave]]
	if scene.save_action.is_valid():
		others.push_front(["Save", _save])
	_add_row(column, others)


## What this encounter practises, by its class and topic: on the first page and on the result. Empty for one without a class.
func _class_label() -> String:
	return ""


func _add_class_label(column: VBoxContainer) -> void:
	if _class_label():
		var made := _words(_class_label(), 21, true)
		made.name = "ClassLabel"
		column.add_child(made)


## Whatever else an encounter offers on its pause page. One with a page for its settings puts the words there.
func _add_more(column: VBoxContainer) -> void:
	var button := _button("", func(): pass)
	var say := func(): button.text = "Words: " + SpellOptions.WORDS[SpellOptions.of("words")]
	button.pressed.connect(func():
		SpellOptions.put("words", "story" if SpellOptions.of("words") == "real" else "real")
		say.call())
	say.call()
	column.add_child(button)


func _save() -> void:
	scene.save_action.call()
	for button : Button in _page.find_children("*", "Button", true, false):
		if button.text == "Save":
			button.text = "Saved"


## How it goes, with this problem's own numbers.
func show_solution(title: String, parts: Array, note: String, buttons: Array) -> void:
	clear()
	_page = SolutionPage.make(title, parts, note, buttons, _is_gothic())
	root.add_child(_page)
	_page_needs = 1700.0
	_fit_page()


func _is_gothic() -> bool:
	return false


func _add_timer(column: VBoxContainer) -> void:
	var state : RefCounted = scene.state
	var on := CheckButton.new()
	on.text = "Timer"
	on.button_pressed = state.timer_on
	column.add_child(on)
	var length := _words("", 28, true)
	column.add_child(length)
	var row := HBoxContainer.new()
	column.add_child(row)
	var shorter := _button("A minute less", func(): pass)
	var longer := _button("A minute more", func(): pass)
	for button in [shorter, longer]:
		button.add_theme_font_size_override("font_size", 24)
		button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		row.add_child(button)
	var refresh := func():
		length.text = ("1 minute" if state.minutes == 1.0 else "%d minutes" % state.minutes) if state.timer_on \
				else _no_timer_text()
		shorter.disabled = not state.timer_on or state.minutes <= 1.0
		longer.disabled = not state.timer_on or state.minutes >= 15.0
	on.toggled.connect(func(pressed):
		state.set_timer(pressed, state.minutes)
		refresh.call())
	shorter.pressed.connect(func():
		state.set_timer(state.timer_on, state.minutes - 1.0)
		refresh.call())
	longer.pressed.connect(func():
		state.set_timer(state.timer_on, state.minutes + 1.0)
		refresh.call())
	refresh.call()


func _no_timer_text() -> String:
	return "Off. It drifts, and waits just short of you."


func _sheet(title: String, width: float) -> VBoxContainer:
	clear()
	_page = Control.new()
	_page.set_anchors_preset(Control.PRESET_FULL_RECT)
	root.add_child(_page)
	var shade := ColorRect.new()
	shade.color = _shade()
	shade.set_anchors_preset(Control.PRESET_FULL_RECT)
	_page.add_child(shade)
	var center := CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	_page.add_child(center)
	var paper := PanelContainer.new()
	paper.add_theme_stylebox_override("panel", _frame("page"))
	paper.custom_minimum_size.x = width
	center.add_child(paper)
	var column := VBoxContainer.new()
	paper.add_child(column)
	column.add_child(_title(title))
	_page_needs = width + 60.0
	_fit_page()
	return column


func _add_row(column: VBoxContainer, buttons: Array, focus: bool = false) -> void:
	var row := HBoxContainer.new()
	column.add_child(row)
	for entry in buttons:
		var button := _button(entry[0], entry[1])
		button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		button.add_theme_font_size_override("font_size", 26)
		row.add_child(button)
	if focus:
		(row.get_child(0) as Button).grab_focus.call_deferred()
#endregion


#region How it looks
## What the panel, a page of its own or a small card stands on: "side", "page" or "card".
func _frame(what: String) -> StyleBox:
	match what:
		"side": return Paper.box(Paper.PAGE, Paper.LEATHER, 8, 22, 12)
		"page": return Paper.box(Paper.PAGE, Paper.LEATHER, 10, 32, 12)
	return Paper.box(Color(Paper.PAGE, 0.92), Paper.LEATHER, 3, 10)


## What lies between a page and the scene behind it.
func _shade() -> Color:
	return Color(0.08, 0.07, 0.06, 0.4)


func _title(text: String) -> Control:
	return Paper.label(text, 42, Paper.INK, true)


func _words(text: String, size: int, bold: bool = false) -> Label:
	return Paper.label(text, size, Paper.INK, bold)


func _button(text: String, action: Callable) -> Button:
	return Paper.button(text, action)


func _plain(text: String, size: int, bold: bool = false) -> Label:
	var made := _words(text, size, bold)
	made.autowrap_mode = TextServer.AUTOWRAP_OFF
	return made


func _wide(label: Label) -> Label:
	label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	return label
#endregion
