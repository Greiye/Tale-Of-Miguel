class_name Spellbook
extends Control
## A course's own book: two pages at a time, turned one leaf at a time, with a contents page. How it is turned and laid out
## follows the reading book of the Artheria Compendium (site/book.js). What it says is in the folder that the course's file names,
## one .json file for each chapter, in the order of their names. A new file there is a new chapter.

const PLACE := "user://spellbook.cfg"
const CHALK := Color("f1efe2")
const DESK := Vector2(1800, 1040)
const TURN_SECONDS := 0.55
const RUSTLE := preload("res://game/art/own/page_turn.wav")
const OPENS := preload("res://addons/cogito/Assets/Audio/Kenney/bookOpen.ogg")

signal closed

var course : Course
## Text for the corner, such as the time that is left. Nothing when nothing runs.
var clock : Callable
## The left one of the two pages that are open.
var at : int = 0
var is_turning : bool = false
## Each { topic, head, blocks }.
var pages : Array[Dictionary] = []
var _topics : Array = []
var _desk : Control
var _spread : Control
var _time : Label
var _back : Button
var _on : Button
var _voice := AudioStreamPlayer.new()
var _turn : Tween
var _focus_before : Control


## Null for a course without one.
static func of(whose: Course) -> Spellbook:
	if whose == null or whose.book.is_empty():
		return null
	var made := Spellbook.new()
	made.course = whose
	return made


static func read_topics(folder: String) -> Array:
	var names := Array(DirAccess.get_files_at(folder)).filter(func(file): return file.ends_with(".json"))
	names.sort()
	return names.map(func(file): return JSON.parse_string(FileAccess.get_file_as_string(folder.path_join(file))))


func _ready() -> void:
	name = "Spellbook"
	theme = Gothic.theme()
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	_focus_before = get_viewport().gui_get_focus_owner()
	if _focus_before:
		_focus_before.release_focus()
	var dim := ColorRect.new()
	dim.color = Color(Gothic.NIGHT_LOW, 0.9)
	dim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	dim.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(dim)
	_desk = Control.new()
	_desk.size = DESK
	_desk.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_desk)
	_voice.bus = &"SFX"
	add_child(_voice)
	_build_bar()
	var cover := Panel.new()
	cover.position = Vector2(DESK.x / 2.0 - BookPage.SIZE.x - 26, 76)
	cover.size = BookPage.SIZE * Vector2(2, 1) + Vector2(52, 58)
	cover.mouse_filter = Control.MOUSE_FILTER_IGNORE
	cover.add_theme_stylebox_override("panel", GothicBox.window(0, 13))
	_desk.add_child(cover)
	for i in 4: # the pages underneath
		var edge := ColorRect.new()
		edge.color = Color("e2cfa2") if i % 2 else Color("b79a64")
		edge.position = Vector2(26 - i, 24 + BookPage.SIZE.y + i * 2)
		edge.size = Vector2(BookPage.SIZE.x * 2.0 + i * 2, 2)
		edge.mouse_filter = Control.MOUSE_FILTER_IGNORE
		cover.add_child(edge)
	_spread = Control.new()
	_spread.position = Vector2(DESK.x / 2.0 - BookPage.SIZE.x, 100)
	_spread.size = BookPage.SIZE * Vector2(2, 1)
	_spread.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	_spread.gui_input.connect(_on_spread)
	_desk.add_child(_spread)
	resized.connect(_fit)
	_fit()
	_topics = read_topics(course.book.folder)
	_set_pages()
	at = _last_place()
	_draw_spread()
	_play(OPENS)


func _build_bar() -> void:
	var bar := HBoxContainer.new()
	bar.position = Vector2(DESK.x / 2.0 - BookPage.SIZE.x - 20, 12)
	bar.size = Vector2(BookPage.SIZE.x * 2.0 + 40, 58)
	_desk.add_child(bar)
	_back = _button("‹  Back", turn.bind(-1))
	_on = _button("Turn  ›", turn.bind(1))
	bar.add_child(_back)
	bar.add_child(_button("Contents", go_to.bind(0)))
	_time = Gothic.label("", 32, Gothic.BRIGHT, true)
	_time.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_time.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	bar.add_child(_time)
	bar.add_child(_button("Close (F1)", close, Gothic.LEAVE))
	bar.add_child(_on)


func _button(text: String, action: Callable, role: String = Gothic.ORDINARY) -> Button:
	var button := Gothic.button(text, action, role)
	button.custom_minimum_size = Vector2(190, 54)
	button.focus_mode = Control.FOCUS_NONE
	button.add_theme_font_size_override("font_size", 25)
	return button


func _fit() -> void:
	var fits := minf(minf(size.x / DESK.x, size.y / DESK.y), 1.4)
	_desk.scale = Vector2.ONE * fits
	_desk.position = (size - DESK * fits) / 2.0


func _process(_delta: float) -> void:
	_time.text = clock.call() if clock.is_valid() else ""


#region Setting the type
## Every topic begins on a left page. A block is never split, and "turn" on a block takes it to the right page.
func _set_pages() -> void:
	pages = [{ "topic": -1, "head": "", "blocks": [] }, { "topic": -1, "head": "", "blocks": [] }]
	for i in _topics.size():
		if pages.size() % 2 == 1:
			pages.append({ "topic": i - 1, "head": "", "blocks": [] })
		_topics[i].starts = pages.size()
		var page := _new_page(i)
		var used := _height(_title(_topics[i].title))
		for block : Dictionary in _topics[i].page:
			var tall := _height(_block(block)) + 13.0
			if block.get("turn", false) and pages.size() % 2 == 1 or used + tall > BookPage.room():
				page = _new_page(i)
				used = 0.0
			page.blocks.append(block)
			used += tall


func _new_page(topic: int) -> Dictionary:
	pages.append({ "topic": topic, "head": str(course.book.title) if pages.size() % 2 == 0 else str(_topics[topic].title), "blocks": [] })
	return pages.back()


func _height(piece: Control) -> float:
	var column := VBoxContainer.new()
	column.size.x = BookPage.SIZE.x - BookPage.MARGIN * 2.0
	add_child(column)
	column.add_child(piece)
	column.notification(Container.NOTIFICATION_SORT_CHILDREN) # wraps the words now, and not in the next frame
	for child in column.find_children("*", "Container", true, false):
		child.notification(Container.NOTIFICATION_SORT_CHILDREN)
	var tall := column.get_combined_minimum_size().y
	column.free()
	return tall


func _words(text: String, color: Color = Gothic.PARCHMENT_INK, font_size: int = BookPage.TEXT, bold: bool = false) -> Label:
	var label := Gothic.label(text, font_size, color, bold)
	label.custom_minimum_size.x = BookPage.SIZE.x - BookPage.MARGIN * 2.0
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return label


## Words in the heading font, but code as it is written: that font has no small letters, and code cares about them.
func _title(text: String) -> Control:
	var row := HBoxContainer.new()
	row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.add_theme_constant_override("separation", 10)
	text = CourseWords.say(text)
	var cut := text.find(": ")
	var code := text.substr(cut + 2) if cut >= 0 else ""
	var is_code := code != "" and not code.is_valid_identifier()
	row.add_child(Gothic.title(text.left(cut + 1) if is_code else text, 34, BookPage.RUBRIC))
	if is_code:
		var piece := Gothic.label(code, 28, BookPage.RUBRIC)
		piece.autowrap_mode = TextServer.AUTOWRAP_OFF
		piece.add_theme_font_override("font", Gothic.CODE_FONT)
		row.add_child(piece)
	for label : Label in row.get_children():
		label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return row


func _small_title(text: String) -> Label:
	var made := Gothic.title(text, 25, BookPage.RUBRIC)
	made.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return made


## A paragraph, a heading, a drawing ("shows": a script that is a Control with a size of its own), or a piece of code with what it
## answers.
func _block(block: Dictionary) -> Control:
	var column := VBoxContainer.new()
	column.mouse_filter = Control.MOUSE_FILTER_IGNORE
	column.add_theme_constant_override("separation", 6)
	if block.has("heading"):
		column.add_child(_words(block.heading, BookPage.RUBRIC, 26, true) if "(" in block.heading else _small_title(block.heading))
	if block.has("mistake"):
		column.add_child(_small_title("The usual mistake"))
	if block.has("text"):
		column.add_child(_words(block.text))
	if block.has("shows"):
		var drawing : Control = load(block.shows).new()
		drawing.mouse_filter = Control.MOUSE_FILTER_IGNORE
		column.add_child(drawing)
	var code : String = block.get("example", block.get("mistake", ""))
	if code:
		if block.has("lines"):
			column.add_child(_words("Waiting to be read:  " + ",  then  ".join(block.lines), Gothic.PARCHMENT_SOFT, 21))
		column.add_child(_code(code, Gothic.FIELD))
		column.add_child(_words("It prints" if block.has("prints") else "It stops with", Gothic.PARCHMENT_SOFT, 21))
		column.add_child(_code(block.get("prints", block.get("error", "")), Gothic.FILLS[Gothic.GO] if block.has("prints") else Gothic.FILLS[Gothic.LEAVE]))
	return column


func _code(text: String, ground: Color) -> Control:
	var slate := PanelContainer.new()
	slate.mouse_filter = Control.MOUSE_FILTER_IGNORE
	slate.add_theme_stylebox_override("panel", Gothic.flat(ground, Gothic.BRONZE, 1, 12))
	var words := _words(text, CHALK, 25)
	CourseWords.keep(words)
	words.custom_minimum_size.x -= 24.0
	words.add_theme_font_override("font", Gothic.CODE_FONT)
	slate.add_child(words)
	return slate


func _make_page(number: int) -> BookPage:
	var it : Dictionary = pages[number] if number < pages.size() else { "topic": -2, "head": "", "blocks": [] }
	var page := BookPage.new(number, it.head)
	if number == 0:
		_write_front(page.column)
	elif number == 1:
		_write_contents(page.column)
	elif it.topic >= 0 and _topics[it.topic].starts == number:
		page.column.add_child(_title(_topics[it.topic].title))
	for block in it.blocks:
		page.column.add_child(_block(block))
	return page


func _write_front(column: VBoxContainer) -> void:
	var space := Control.new()
	space.custom_minimum_size.y = 190
	column.add_child(space)
	for line in [[course.book.title, 74, BookPage.RUBRIC, true], [course.book.get("says", ""), 30, Gothic.PARCHMENT_INK, false], ["", 40, Gothic.PARCHMENT_INK, false]] \
			+ course.book.get("front", []).map(func(text): return [text, 24, Gothic.PARCHMENT_SOFT, false]):
		var label := _words(line[0], line[2], line[1], line[3])
		if line[3]:
			label.add_theme_font_override("font", Gothic.heading_font())
		label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		column.add_child(label)


func _write_contents(column: VBoxContainer) -> void:
	column.add_child(_title("Contents"))
	for topic in _topics:
		var line := Button.new()
		line.focus_mode = Control.FOCUS_NONE
		line.custom_minimum_size.y = 62
		line.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		for look in ["normal", "pressed", "focus"]:
			line.add_theme_stylebox_override(look, Gothic.flat(Color.TRANSPARENT, Color.TRANSPARENT, 0, 6))
		line.add_theme_stylebox_override("hover", Gothic.flat(Color(0.6, 0.4, 0.16, 0.2), Color.TRANSPARENT, 0, 6))
		line.set_meta("topic", topic.name)
		line.pressed.connect(go_to.bind(topic.starts))
		column.add_child(line)
		var row := HBoxContainer.new()
		row.mouse_filter = Control.MOUSE_FILTER_IGNORE
		row.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT, Control.PRESET_MODE_MINSIZE, 6)
		line.add_child(row)
		var title := Gothic.label(topic.title, 27, Gothic.PARCHMENT_INK)
		title.autowrap_mode = TextServer.AUTOWRAP_OFF
		row.add_child(title)
		var dots := Gothic.label(".".repeat(120), 24, Gothic.PARCHMENT_SOFT)
		dots.autowrap_mode = TextServer.AUTOWRAP_OFF
		dots.clip_text = true
		dots.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		row.add_child(dots)
		var where := Gothic.label(str(topic.starts + 1), 27, Gothic.PARCHMENT_INK)
		where.autowrap_mode = TextServer.AUTOWRAP_OFF
		row.add_child(where)
#endregion


#region Turning
func _put(page: BookPage) -> BookPage:
	page.position.x = 0.0 if page.is_left else BookPage.SIZE.x
	_spread.add_child(page)
	return page


func _clear() -> void:
	for old in _spread.get_children():
		_spread.remove_child(old)
		old.queue_free()


func _draw_spread() -> void:
	_clear()
	_put(_make_page(at))
	_put(_make_page(at + 1))
	_back.disabled = at == 0
	_on.disabled = at + 2 >= pages.size()


func turn(by: int) -> void:
	if at + by * 2 >= 0 and at + by * 2 < pages.size():
		go_to(at + by * 2)


## One leaf goes over, however far that is.
func go_to(page: int) -> void:
	var goal := clampi(page - page % 2, 0, (pages.size() - 1) / 2 * 2)
	if is_turning:
		_land()
	if goal == at:
		return
	var from := at
	at = goal
	_keep_place()
	_play(RUSTLE)
	if SpellOptions.of("movement") == "reduced":
		_draw_spread()
		return
	is_turning = true
	_clear()
	var low := mini(from, goal)
	var high := maxi(from, goal)
	_put(_make_page(low))
	_put(_make_page(high + 1))
	var front := _put(_make_page(low + 1))
	var back := _put(_make_page(high))
	back.pivot_offset.x = BookPage.SIZE.x
	var pose := func(share: float):
		var lean := cos(share * PI)
		front.visible = lean > 0.0
		back.visible = lean < 0.0
		var lift := sin(share * PI)
		for leaf in [front, back]:
			leaf.scale = Vector2(maxf(absf(lean), 0.004), 1.0 + 0.025 * lift)
			leaf.pivot_offset.y = BookPage.SIZE.y / 2.0
			leaf.shade = 0.42 * lift
	pose.call(0.0 if goal > from else 1.0)
	_turn = create_tween()
	_turn.tween_method(pose, 0.0 if goal > from else 1.0, 1.0 if goal > from else 0.0, TURN_SECONDS).set_trans(Tween.TRANS_SINE)
	_turn.tween_callback(_land)


func _land() -> void:
	is_turning = false
	if _turn:
		_turn.kill()
	_draw_spread()


func _play(sound: AudioStream) -> void:
	_voice.stream = sound
	_voice.play()
#endregion


#region Where the reader was
func _keep_place() -> void:
	var file := ConfigFile.new()
	file.load(PLACE)
	var section : String = course.book.get("place", course.id)
	var topic : int = pages[at].topic
	file.set_value(section, "topic", _topics[topic].name if topic >= 0 else "")
	file.set_value(section, "page", at - _topics[topic].starts if topic >= 0 else 0)
	file.save(PLACE)


func _last_place() -> int:
	var file := ConfigFile.new()
	var section : String = course.book.get("place", course.id)
	if file.load(PLACE) != OK:
		return 0
	for topic in _topics:
		if topic.name == file.get_value(section, "topic", ""):
			var page := clampi(topic.starts + int(file.get_value(section, "page", 0)), 0, pages.size() - 1)
			return page - page % 2
	return 0
#endregion


#region Hands
func _on_spread(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		turn(1 if event.position.x > BookPage.SIZE.x else -1)


## While it is open, no key goes anywhere else.
func _input(event: InputEvent) -> void:
	if event is InputEventMouse or is_queued_for_deletion():
		return
	if event.is_pressed():
		if event is InputEventKey and event.keycode == KEY_F1 or event.is_action_pressed("ui_cancel") or event.is_action_pressed("menu"):
			if not event.is_echo():
				close()
		elif event.is_action("ui_right") or event.is_action("ui_page_down"):
			turn(1)
		elif event.is_action("ui_left") or event.is_action("ui_page_up"):
			turn(-1)
		elif event.is_action("ui_home"):
			go_to(0)
		elif event.is_action("ui_end"):
			go_to(pages.size() - 1)
	get_viewport().set_input_as_handled()


func close() -> void:
	if is_queued_for_deletion():
		return
	queue_free()
	hide()
	if is_instance_valid(_focus_before) and _focus_before.is_visible_in_tree():
		_focus_before.grab_focus()
	closed.emit()
#endregion
