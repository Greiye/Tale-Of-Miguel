class_name Gothic
## The dark look of the menu and the book. Its names are from Artheria : Academy, its colours and frames are plain ones for as long
## as this game's setting is open. All colours, fonts and frames come from
## this folder, so any course can use it as it is. Nothing here knows about a game, a scene or a course.
##
##     page.theme = Gothic.theme()                       everything below it gets the look
##     column.add_child(Gothic.heading("Settings", 42))  a title between two gold rules
##     row.add_child(Gothic.button("Start", go, Gothic.GO))

#region Fonts. To change one, change its line.
const HEADING_FONT := preload("res://game/gothic/fonts/Lato-Bold.ttf")
const BODY_FONT := preload("res://game/gothic/fonts/Lato-Regular.ttf")
const BOLD_FONT := preload("res://game/gothic/fonts/Lato-Bold.ttf")
const CODE_FONT := preload("res://game/gothic/fonts/CascadiaMono.ttf")
const HEADING_WEIGHT := 650 ## for a font with a range of weights
const BODY_SCALE := 1.08 ## Lato is small for its size
#endregion

#region Colours
const NIGHT := Color("1b222c") ## panels
const NIGHT_LOW := Color("151b24")
const FIELD := Color("11161d") ## behind code and numbers that are typed: plain, nothing on it
const SKY_TOP := Color("232d3a")
const SKY_LOW := Color("171d27")
const BRONZE_DARK := Color("3a4656")
const BRONZE := Color("6d7d91")
const GOLD := Color("a9c4e0")
const BRIGHT := Color("ffffff")
const TEXT := Color("e9edf2")
const SOFT := Color("b4bfcc")
const GOOD := Color("a8d08c")
const WARN := Color("e6bd66")
const BAD := Color("f0917c")
const PARCHMENT := Color("f3f5f8")
const PARCHMENT_INK := Color("1f2630") ## text on parchment
const PARCHMENT_SOFT := Color("4a5666")
const PARCHMENT_GOLD := Color("28527a") ## headings on parchment
const HEALTH := [Color("7a1919"), Color("c23a34")] ## from left to right
const CHARGE := [Color("205b89"), Color("3f9ad0")]
#endregion

## What a button is for.
const ORDINARY := "ordinary"
const MAIN := "main"
const GO := "go" ## accept, start, cast
const LEAVE := "leave" ## cancel, leave, close
const FILLS := { ORDINARY: Color("26313f"), MAIN: Color("2d4c6b"), GO: Color("1f5a63"), LEAVE: Color("502a2e") }

static var _theme : Theme
static var _menu_theme : Theme
static var _slot_theme : Theme
static var _heading_font : Font


#region Words
static func label(text: String, size: int = 28, color: Color = TEXT, bold: bool = false) -> Label:
	var made := Label.new()
	made.text = text
	made.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	made.add_theme_font_size_override("font_size", roundi(size * BODY_SCALE))
	made.add_theme_color_override("font_color", color)
	made.add_theme_font_override("font", BOLD_FONT if bold else BODY_FONT)
	return made


static func heading_font() -> Font:
	if _heading_font == null:
		var made := FontVariation.new()
		made.base_font = HEADING_FONT
		made.variation_opentype = { TextServerManager.get_primary_interface().name_to_tag("wght"): HEADING_WEIGHT }
		_heading_font = made
	return _heading_font


## Just the words of a heading. This font has small capitals for small letters, so never set code in it.
static func title(text: String, size: int = 40, color: Color = GOLD) -> Label:
	var made := Label.new()
	made.text = text
	made.add_theme_font_override("font", heading_font())
	made.add_theme_font_size_override("font_size", size)
	made.add_theme_color_override("font_color", color)
	return made


## A heading in the middle, between two gold rules.
static func heading(text: String, size: int = 40, color: Color = GOLD) -> HBoxContainer:
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 18)
	row.add_child(GothicRule.make(1))
	row.add_child(title(text, size, color))
	row.add_child(GothicRule.make(-1))
	return row
#endregion


#region Buttons
static func button(text: String, action: Callable, role: String = ORDINARY) -> Button:
	var made := Button.new()
	made.text = text
	made.custom_minimum_size.y = 60
	made.pressed.connect(action)
	dress(made, role)
	return made


## Gives a button the colours of what it's for.
static func dress(made: Button, role: String) -> void:
	for state in ["normal", "hover", "pressed", "disabled", "hover_pressed"]:
		made.add_theme_stylebox_override(state, GothicBox.plate(FILLS[role], state))


## One of a row of buttons of which one stays pressed. The chosen one is bronze with a diamond at both ends.
static func choice(text: String, action: Callable, group: ButtonGroup) -> Button:
	var made := button(text, action)
	made.toggle_mode = true
	made.button_group = group
	for state in ["pressed", "hover_pressed"]:
		made.add_theme_stylebox_override(state, GothicBox.plate(FILLS[MAIN], "chosen"))
		made.add_theme_color_override("font_%s_color" % state, BRIGHT)
	return made
#endregion


#region Frames
## A plain dark field with a thin edge, for code and anything that has to be read closely.
static func field(margin: int = 12, edge: Color = BRONZE, width: int = 2) -> StyleBoxFlat:
	return flat(FIELD, edge, width, margin)


static func flat(color: Color, edge: Color = Color.TRANSPARENT, width: int = 0, margin: int = 12) -> StyleBoxFlat:
	var made := StyleBoxFlat.new()
	made.bg_color = color
	made.border_color = edge
	made.set_border_width_all(width)
	made.set_content_margin_all(margin)
	return made


static func focus_ring() -> StyleBoxFlat:
	var made := flat(Color.TRANSPARENT, BRIGHT, 3, 12)
	made.draw_center = false
	return made
#endregion


#region The theme
static func theme() -> Theme:
	if _theme == null:
		_theme = _make_theme(28)
	return _theme


## The same with smaller words, for menus with long lists.
static func menu_theme() -> Theme:
	if _menu_theme == null:
		_menu_theme = _make_theme(21)
	return _menu_theme


## For lists of buttons with a picture or several lines in them. Those are square, with a plain frame.
static func slot_theme() -> Theme:
	if _slot_theme == null:
		_slot_theme = _make_theme(21)
		for state in ["normal", "hover", "pressed", "disabled", "focus"]:
			var ground : Color = { "normal": NIGHT, "pressed": NIGHT_LOW, "disabled": NIGHT_LOW }.get(state, FILLS[ORDINARY].lightened(0.1))
			_slot_theme.set_stylebox(state, "Button", flat(ground, BRIGHT if state in ["hover", "focus"] else BRONZE, 2, 6))
	return _slot_theme


static func _make_theme(size: int) -> Theme:
	var made := Theme.new()
	made.default_base_scale = 1.0
	made.default_font = BODY_FONT
	made.default_font_size = size
	var pressable := ["Button", "CheckBox", "CheckButton", "OptionButton", "MenuButton"]
	for type in ["Label", "LineEdit"] + pressable:
		made.set_color("font_color", type, TEXT)
	for type in pressable:
		for state in ["hover", "focus", "pressed", "hover_pressed"]:
			made.set_color("font_%s_color" % state, type, BRIGHT)
		made.set_color("font_disabled_color", type, Color(SOFT, 0.55))
	made.set_color("default_color", "RichTextLabel", TEXT)
	for type in ["Button", "OptionButton", "MenuButton"]:
		for state in ["normal", "hover", "pressed", "disabled", "hover_pressed"]:
			made.set_stylebox(state, type, GothicBox.plate(FILLS[ORDINARY], state))
		made.set_stylebox("focus", type, GothicBox.plate(Color.TRANSPARENT, "focus"))
	for type in ["CheckBox", "CheckButton"]:
		for state in ["normal", "hover", "pressed", "hover_pressed", "disabled"]:
			made.set_stylebox(state, type, flat(Color.TRANSPARENT, Color.TRANSPARENT, 0, 6))
		made.set_stylebox("focus", type, focus_ring())
		for ticked in [true, false]:
			for state in ["", "_disabled", "_mirrored", "_disabled_mirrored"]:
				made.set_icon(("checked" if ticked else "unchecked") + state, type, _tick_box(ticked, "disabled" in state, size))
	made.set_icon("arrow", "OptionButton", _svg('<path d="M3 5l5 6 5-6" fill="none" stroke="#a9c4e0" stroke-width="2"/>', 16, 1.25))
	made.set_constant("arrow_margin", "OptionButton", 22)
	made.set_constant("icon_max_width", "OptionButton", 32)

	made.set_stylebox("normal", "LineEdit", field(12))
	made.set_stylebox("read_only", "LineEdit", field(12, BRONZE_DARK))
	made.set_stylebox("focus", "LineEdit", focus_ring())
	made.set_color("font_placeholder_color", "LineEdit", Color(SOFT, 0.75))
	made.set_color("font_uneditable_color", "LineEdit", SOFT)
	made.set_color("caret_color", "LineEdit", TEXT)

	made.set_stylebox("panel", "PanelContainer", GothicBox.window(34))
	made.set_stylebox("panel", "Panel", GothicBox.window(34))
	var frame := flat(NIGHT, BRONZE, 2, 10)
	frame.expand_margin_top = 46 # the bar with the title
	frame.expand_margin_left = 10
	frame.expand_margin_right = 10
	frame.expand_margin_bottom = 10
	for state in ["embedded_border", "embedded_unfocused_border"]:
		made.set_stylebox(state, "Window", frame)
	made.set_constant("title_height", "Window", 46)
	made.set_font("title_font", "Window", heading_font())
	made.set_font_size("title_font_size", "Window", 26)
	made.set_color("title_color", "Window", GOLD)
	made.set_stylebox("panel", "AcceptDialog", flat(NIGHT, Color.TRANSPARENT, 0, 20))
	made.set_stylebox("panel", "PopupMenu", flat(NIGHT, BRONZE, 2, 8))
	made.set_stylebox("hover", "PopupMenu", flat(FILLS[MAIN].lightened(0.08), GOLD, 1, 4))
	made.set_color("font_color", "PopupMenu", TEXT)
	made.set_color("font_hover_color", "PopupMenu", BRIGHT)
	made.set_constant("v_separation", "PopupMenu", 10)
	made.set_stylebox("panel", "TooltipPanel", flat(NIGHT_LOW, BRONZE, 2, 8))
	made.set_color("font_color", "TooltipLabel", TEXT)

	var track := flat(FIELD, BRONZE, 1, 0)
	track.content_margin_top = 3
	track.content_margin_bottom = 3
	made.set_stylebox("slider", "HSlider", track)
	for state in ["grabber_area", "grabber_area_highlight"]:
		made.set_stylebox(state, "HSlider", flat(GOLD if state == "grabber_area" else BRIGHT, Color.TRANSPARENT, 0, 0))
	made.set_stylebox("focus", "HSlider", focus_ring())
	var jewels := { "grabber": "#3f9ad0", "grabber_highlight": "#7cc6ee", "grabber_disabled": "#555a66" }
	for state in jewels:
		made.set_icon(state, "HSlider", _svg('<circle cx="12" cy="12" r="10.5" fill="#3a4656" stroke="#a9c4e0" stroke-width="1.8"/><circle cx="12" cy="12" r="6.6" fill="%s"/><path d="M8.4 10.2a4.2 4.2 0 0 1 4-2.6" fill="none" stroke="#fff" stroke-opacity=".7" stroke-width="1.4"/>' % jewels[state], 24))

	for type in ["TabContainer", "TabBar"]:
		made.set_stylebox("tab_selected", type, _tab(FILLS[MAIN].lightened(0.1), GOLD, 3))
		made.set_stylebox("tab_unselected", type, _tab(NIGHT_LOW, BRONZE_DARK, 1))
		made.set_stylebox("tab_hovered", type, _tab(FILLS[ORDINARY], BRONZE, 2))
		made.set_stylebox("tab_disabled", type, _tab(NIGHT_LOW, BRONZE_DARK, 1))
		made.set_stylebox("tab_focus", type, focus_ring())
		made.set_color("font_selected_color", type, BRIGHT)
		made.set_color("font_unselected_color", type, SOFT)
		made.set_color("font_hovered_color", type, TEXT)
		made.set_font("font", type, BOLD_FONT)
	made.set_stylebox("panel", "TabContainer", GothicBox.window(26, 14.0))
	made.set_stylebox("tabbar_background", "TabContainer", StyleBoxEmpty.new())

	var handles := { "grabber": BRONZE, "grabber_highlight": GOLD, "grabber_pressed": BRIGHT }
	for type in ["VScrollBar", "HScrollBar"]:
		made.set_stylebox("scroll", type, flat(NIGHT_LOW, Color.TRANSPARENT, 0, 5))
		for state in handles:
			made.set_stylebox(state, type, flat(handles[state], Color.TRANSPARENT, 0, 5))
	for type in ["HSeparator", "VSeparator"]:
		var line := StyleBoxLine.new()
		line.color = Color(GOLD, 0.55)
		line.thickness = 1
		line.vertical = type == "VSeparator"
		made.set_stylebox("separator", type, line)
	made.set_constant("separation", "VBoxContainer", 14)
	made.set_constant("separation", "HBoxContainer", 16)
	return made


static func _tab(color: Color, edge: Color, top: int) -> StyleBoxFlat:
	var made := flat(color, edge, 1, 12)
	made.border_width_top = top
	made.border_width_bottom = 0
	made.content_margin_left = 22
	made.content_margin_right = 22
	return made


static func _tick_box(ticked: bool, dim: bool, size: int) -> Texture2D:
	var strong := "0.4" if dim else "1"
	return _svg('<g opacity="%s"><rect x="1.5" y="1.5" width="21" height="21" fill="#0f131b" stroke="%s" stroke-width="2"/><rect x="4.5" y="4.5" width="15" height="15" fill="none" stroke="#3a4656"/>%s</g>' % [
			strong, "#a9c4e0" if ticked else "#6d7d91", '<path d="M6.5 12.5l4 4.5 7.5-10" fill="none" stroke="#ffffff" stroke-width="3"/>' if ticked else ""], 24, size / 21.0)


## Drawn again for every size of the window, so it stays sharp.
static func _svg(inside: String, size: int, grow: float = 1.0) -> Texture2D:
	return DPITexture.create_from_string('<svg xmlns="http://www.w3.org/2000/svg" width="%d" height="%d">%s</svg>' % [size, size, inside], grow)
#endregion
