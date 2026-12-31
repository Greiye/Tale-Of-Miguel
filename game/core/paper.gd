class_name Paper
## Shared look for the panels: light, plain, big readable text. The colours are all here, so another setting only changes these.

const INK := Color("1f2630")
const FADED := Color("566273")
const PAGE := Color("f3f5f8")
const PAGE_DARK := Color("dde3ea")
const LEATHER := Color("3a4656")
const RUST := Color("a8321f")
const MOSS := Color("22693f")

const REGULAR := preload("res://addons/cogito/Assets/Fonts/Montserrat/Montserrat-Medium.ttf")
const BOLD := preload("res://addons/cogito/Assets/Fonts/Montserrat/Montserrat-Bold.ttf")

static var _theme : Theme


static func box(color: Color, border: Color = Color.TRANSPARENT, border_width: int = 0, margin: int = 16, radius: int = 8) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = color
	style.border_color = border
	style.set_border_width_all(border_width)
	style.set_corner_radius_all(radius)
	style.set_content_margin_all(margin)
	return style


static func theme() -> Theme:
	if _theme:
		return _theme
	_theme = Theme.new()
	_theme.default_base_scale = 1.0
	_theme.default_font = REGULAR
	_theme.default_font_size = 28
	for type in ["Label", "CheckBox", "CheckButton", "Button", "LineEdit"]:
		for state in ["font_color", "font_hover_color", "font_focus_color", "font_pressed_color", "font_hover_pressed_color"]:
			_theme.set_color(state, type, INK)
	_theme.set_color("default_color", "RichTextLabel", INK)
	_theme.set_color("font_disabled_color", "Button", Color(INK, 0.4))
	_theme.set_color("font_disabled_color", "CheckBox", Color(INK, 0.4))
	_theme.set_color("font_placeholder_color", "LineEdit", Color(INK, 0.35))
	_theme.set_color("font_uneditable_color", "LineEdit", Color(INK, 0.4))
	_theme.set_color("caret_color", "LineEdit", INK)
	_theme.set_stylebox("normal", "Button", box(PAGE_DARK, FADED, 2, 14))
	_theme.set_stylebox("hover", "Button", box(PAGE_DARK.lightened(0.3), FADED, 2, 14))
	_theme.set_stylebox("pressed", "Button", box(PAGE_DARK.darkened(0.12), INK, 2, 14))
	_theme.set_stylebox("disabled", "Button", box(Color(PAGE_DARK, 0.4), Color(FADED, 0.3), 2, 14))
	_theme.set_stylebox("normal", "LineEdit", box(Color("ffffff"), FADED, 2, 12, 4))
	_theme.set_stylebox("read_only", "LineEdit", box(PAGE_DARK, Color(FADED, 0.4), 2, 12, 4))
	var focus := box(Color.TRANSPARENT, RUST, 4, 12)
	focus.draw_center = false
	for type in ["Button", "LineEdit", "CheckBox", "CheckButton", "HSlider"]:
		_theme.set_stylebox("focus", type, focus)
	for type in ["CheckBox", "CheckButton"]:
		for state in ["normal", "hover", "pressed", "hover_pressed", "disabled"]:
			_theme.set_stylebox(state, type, box(Color.TRANSPARENT, Color.TRANSPARENT, 0, 6))
	_theme.set_stylebox("panel", "PanelContainer", box(PAGE, LEATHER, 10, 32, 12))
	_theme.set_constant("separation", "VBoxContainer", 14)
	_theme.set_constant("separation", "HBoxContainer", 16)
	return _theme


static func label(text: String, size: int = 28, color: Color = INK, bold: bool = false) -> Label:
	var made := Label.new()
	made.text = text
	made.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	made.add_theme_font_size_override("font_size", size)
	made.add_theme_color_override("font_color", color)
	if bold:
		made.add_theme_font_override("font", BOLD)
	return made


static func button(text: String, action: Callable) -> Button:
	var made := Button.new()
	made.text = text
	made.custom_minimum_size.y = 64
	made.pressed.connect(action)
	return made
