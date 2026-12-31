class_name SpellOptions
## How much help and movement there is while studying, in every course. Kept between sessions.

const FILE := "user://spell_options.cfg"
## What each can be, the first being how it starts.
const ALL := {
	"glyph": ["fades", "steps", "end", "off"], ## the glyph answers every step as long as a topic is new, always, only a finished spell, or not at all
	"movement": ["full", "reduced"],
	"watch": ["on", "off"], ## a try on chalk is shown line by line
	"book": ["open", "closed"],
	"words": ["real", "story"], ## the real terms, or the words of the story
}
## What the choices for "words" are called.
const WORDS := { "real": "Real world", "story": "Story" }

## Files from before 2 were written when "steps" was how the glyph started, whether or not anybody had chosen it.
const FORMAT := 2

static var _now : Dictionary = {}


static func of(key: String) -> String:
	if _now.is_empty():
		read()
	return _now.get(key, ALL[key][0])


static func read() -> void:
	var file := ConfigFile.new()
	file.load(FILE)
	for key in ALL:
		var kept : Variant = file.get_value("spell", key, "")
		_now[key] = kept if kept in ALL[key] else ALL[key][0]
	var format : Variant = file.get_value("spell", "format", 1)
	if _now.glyph == "steps" and not (format is int and format >= FORMAT):
		_now.glyph = ALL.glyph[0]


static func put(key: String, value: String) -> void:
	if of(key) == value or not value in ALL[key]:
		return
	_now[key] = value
	var file := ConfigFile.new()
	for each in _now:
		file.set_value("spell", each, _now[each])
	file.set_value("spell", "format", FORMAT)
	file.save(FILE)
	if key == "words":
		CourseWords.refresh()
