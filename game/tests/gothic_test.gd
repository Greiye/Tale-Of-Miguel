extends Node
## Checks the gothic look by itself: that its words can be read, that it dresses every sort of control, and that the folder
## depends on nothing outside it. Run: godot --headless --path . res://game/tests/gothic_test.tscn

var _failed : int = 0
var _checked : int = 0


func _check(ok: bool, what: String) -> void:
	_checked += 1
	if not ok:
		_failed += 1
		print("FAILED: ", what)


func _ready() -> void:
	_test_contrast()
	_test_theme()
	_test_heading_and_bar()
	await _test_fits()
	_test_stands_alone()
	print("GOTHIC TEST %s: %d checks, %d failed" % ["PASSED" if _failed == 0 else "FAILED", _checked, _failed])
	get_tree().quit(1 if _failed else 0)


static func _light(color: Color) -> float:
	var part := func(v: float) -> float: return v / 12.92 if v <= 0.04045 else pow((v + 0.055) / 1.055, 2.4)
	return 0.2126 * part.call(color.r) + 0.7152 * part.call(color.g) + 0.0722 * part.call(color.b)


static func contrast(a: Color, b: Color) -> float:
	var x := _light(a)
	var y := _light(b)
	return (maxf(x, y) + 0.05) / (minf(x, y) + 0.05)


func _test_contrast() -> void:
	var on := {}
	for name in ["TEXT", "SOFT", "GOLD", "BRIGHT", "GOOD", "WARN", "BAD"]:
		var color : Color = (load("res://game/gothic/gothic.gd") as Script).get_script_constant_map()[name]
		for ground in [Gothic.NIGHT, Gothic.NIGHT_LOW, Gothic.FIELD]:
			on["%s on %s" % [name, ground.to_html(false)]] = [color, ground]
	for role in Gothic.FILLS:
		on["button " + role] = [Gothic.TEXT, Gothic.FILLS[role].lightened(0.07)]
		on["hovered button " + role] = [Gothic.BRIGHT, Gothic.FILLS[role].lightened(0.21)]
	on["ink on parchment"] = [Gothic.PARCHMENT_INK, Gothic.PARCHMENT]
	on["soft ink on parchment"] = [Gothic.PARCHMENT_SOFT, Gothic.PARCHMENT]
	on["heading on parchment"] = [Gothic.PARCHMENT_GOLD, Gothic.PARCHMENT]
	on["menu, top"] = [Gothic.SOFT, Gothic.SKY_TOP]
	on["menu, bottom"] = [Gothic.SOFT, Gothic.SKY_LOW]
	on["number on health"] = [Color.WHITE, Gothic.HEALTH[1]]
	for what in on:
		var got := contrast(on[what][0], on[what][1])
		_check(got >= 4.5, "%s: contrast %.1f" % [what, got])


func _test_theme() -> void:
	for theme : Theme in [Gothic.theme(), Gothic.menu_theme(), Gothic.slot_theme()]:
		for need in [["Button", ["normal", "hover", "pressed", "disabled", "focus"]], ["OptionButton", ["normal", "hover", "focus"]], ["LineEdit", ["normal", "focus"]],
				["PanelContainer", ["panel"]], ["HSlider", ["slider", "grabber_area", "focus"]], ["TabContainer", ["panel", "tab_selected", "tab_unselected"]], ["VScrollBar", ["grabber"]]]:
			for look in need[1]:
				_check(theme.has_stylebox(look, need[0]), "%s has a look for %s" % need.map(func(n): return str(n)))
		for type in ["CheckBox", "CheckButton"]:
			_check(theme.has_icon("checked", type) and theme.get_icon("checked", type).get_width() >= 20, type + " has a box to tick")
	_check(Gothic.theme() == Gothic.theme(), "the theme is made once")
	for font in [Gothic.HEADING_FONT, Gothic.BODY_FONT, Gothic.BOLD_FONT, Gothic.CODE_FONT]:
		for letter in "Aaz09()/%…’'\"":
			_check(font.has_char(letter.unicode_at(0)) or font == Gothic.HEADING_FONT, "%s has %s" % [font.get_font_name(), letter])
	var wide := Gothic.CODE_FONT.get_string_size("iiii", HORIZONTAL_ALIGNMENT_LEFT, -1, 25).x
	_check(is_equal_approx(wide, Gothic.CODE_FONT.get_string_size("MMMM", HORIZONTAL_ALIGNMENT_LEFT, -1, 25).x), "letters of code stand under each other")


func _test_heading_and_bar() -> void:
	var row := Gothic.heading("Words", 40)
	_check(row.get_child_count() == 3 and row.get_child(1).text == "Words", "a heading stands between two rules")
	row.free()
	var pressed := [0]
	var button := Gothic.button("Go", func(): pressed[0] += 1, Gothic.GO)
	button.pressed.emit()
	_check(pressed[0] == 1, "a button does what it's for")
	button.free()
	var bar := GothicBar.make("gem", Gothic.CHARGE)
	bar.value = 40
	_check(bar.value == 40 and not bar.show_percentage, "a bar draws its own number")
	bar.free()


## Long words make a button wider instead of running over its points.
func _test_fits() -> void:
	var page := Control.new()
	page.theme = Gothic.theme()
	add_child(page)
	var button := Gothic.button("A button with rather a lot to say", func(): pass)
	page.add_child(button)
	await get_tree().process_frame
	var words := Gothic.BODY_FONT.get_string_size(button.text, HORIZONTAL_ALIGNMENT_LEFT, -1, button.get_theme_font_size("font_size")).x
	_check(button.size.x >= words + 40.0, "room for the points beside the words")
	page.queue_free()


func _test_stands_alone() -> void:
	var folder := "res://game/gothic"
	var ours := ProjectSettings.get_global_class_list().filter(func(one): return not one.path.begins_with(folder)).map(func(one): return one.class)
	for file in DirAccess.get_files_at(folder):
		if not file.ends_with(".gd"):
			continue
		var text := FileAccess.get_file_as_string(folder.path_join(file))
		for other in ours:
			if RegEx.create_from_string("\\b%s\\b" % other).search(text):
				_check(false, "%s uses %s, which is outside the folder" % [file, other])
		for path in RegEx.create_from_string("res://[\\w/.]+").search_all(text):
			_check(path.get_string().begins_with(folder), "%s takes %s from outside the folder" % [file, path.get_string()])
		for word in ["pane", "python", "spell", "merchant", "market", "ledger"]:
			_check(not RegEx.create_from_string("(?i)\\b%ss?\\b" % word).search(text), "%s names a course: %s" % [file, word])
