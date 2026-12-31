class_name StoryBox
extends CanvasLayer
## The words of the story: who speaks, what they say, and what can be answered. Also the short titles between scenes.

signal moved_on
signal answered(index: int)
signal skipped
signal left

const LETTERS := 48.0 ## a second

var labels := SceneLabels.new()
var _root := Control.new()
var _dark := ColorRect.new()
var _when := Paper.label("", 40, Color.WHITE, true)
var _panel := PanelContainer.new()
var _name := Paper.label("", 28, Paper.RUST, true)
var _text := Paper.label("", 32)
var _hint := Paper.label("Tap, click or space", 20, Paper.FADED)
var _answers := VBoxContainer.new()
var _corner := HBoxContainer.new()
var _shown : float = 0.0


func _ready() -> void:
	_root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_root.theme = Paper.theme()
	_root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_root)
	_root.add_child(labels)
	_dark.color = Color("12161d")
	_dark.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_dark.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root.add_child(_dark)
	_when.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_when.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_when.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_root.add_child(_when)
	_panel.add_theme_stylebox_override("panel", Paper.box(Paper.PAGE, Paper.LEATHER, 5, 26))
	_panel.anchor_left = 0.14
	_panel.anchor_right = 0.86
	_panel.anchor_top = 0.97
	_panel.anchor_bottom = 0.97
	_panel.grow_vertical = Control.GROW_DIRECTION_BEGIN
	_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root.add_child(_panel)
	var column := VBoxContainer.new()
	column.add_theme_constant_override("separation", 10)
	column.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_panel.add_child(column)
	_text.custom_minimum_size.y = 92
	_hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	for each in [_name, _text, _answers, _hint]:
		column.add_child(each)
	_corner.set_anchors_and_offsets_preset(Control.PRESET_TOP_RIGHT)
	_corner.grow_horizontal = Control.GROW_DIRECTION_BEGIN
	_corner.position += Vector2(-24, 24)
	_root.add_child(_corner)
	for each in [["Skip scene", skipped], ["Leave", left]]:
		var button := Paper.button(each[0], each[1].emit)
		button.focus_mode = Control.FOCUS_NONE # or the space bar would press it
		button.add_theme_font_size_override("font_size", 22)
		_corner.add_child(button)
	clear()


func clear() -> void:
	_panel.hide()
	_corner.hide()
	_when.hide()
	_dark.hide()
	labels.marks = []
	_clear_answers()


## Goes at once: a button that is only queued to be freed could still be pressed.
func _clear_answers() -> void:
	for old in _answers.get_children():
		_answers.remove_child(old)
		old.queue_free()


## A dark page with a few words on it.
func title(words: String) -> void:
	clear()
	_dark.show()
	_when.text = words
	_when.show()
	_corner.show()


func say(who: String, words: String, answers: Array) -> void:
	_dark.hide()
	_when.hide()
	_clear_answers()
	_panel.show()
	_corner.show()
	_name.text = who
	_name.visible = who != ""
	_text.text = words
	_text.add_theme_color_override("font_color", Paper.INK if who else Color("3a4656"))
	_shown = 0.0
	_text.visible_characters = 0
	for i in answers.size():
		var button := Paper.button(answers[i], answered.emit.bind(i))
		button.add_theme_font_size_override("font_size", 26)
		button.alignment = HORIZONTAL_ALIGNMENT_LEFT
		button.custom_minimum_size.y = 54
		_answers.add_child(button)
	_answers.hide()
	_hint.visible = answers.is_empty()


func is_typing() -> bool:
	return _panel.visible and _text.visible_characters >= 0


func finish_typing() -> void:
	_text.visible_characters = -1
	if _answers.get_child_count():
		_answers.show()
		_answers.get_child(0).grab_focus.call_deferred()


func _process(delta: float) -> void:
	if not is_typing():
		return
	_shown += delta * LETTERS
	if _shown >= _text.get_total_character_count():
		finish_typing()
	else:
		_text.visible_characters = int(_shown)


## Everything a key or a click does, but for the buttons.
func press() -> void:
	if is_typing():
		finish_typing()
	elif _answers.get_child_count() == 0:
		moved_on.emit()


func on_input(event: InputEvent) -> void:
	if event.is_echo():
		return
	if event.is_action_pressed("menu") or event.is_action_pressed("ui_cancel"):
		left.emit()


func _unhandled_input(event: InputEvent) -> void:
	if not _corner.visible or event.is_echo():
		return
	if event.is_action_pressed("ui_accept") or event.is_action_pressed("interact") or (event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT):
		get_viewport().set_input_as_handled()
		press()
