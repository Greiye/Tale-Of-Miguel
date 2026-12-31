class_name BlankWords
extends Translation
## Translates texts that were put together with numbers or names in them: "You take 20, and have 80 of 100 left." Labels and buttons
## ask here by themselves, so the rules and the saves keep the English text whatever the language is. What has no blanks is in the .po
## files beside it. A text of several sentences or lines is looked up one by one when it isn't known as a whole.
## The pairs are in game/i18n/<locale>_blanks.json. The first that fits is taken, and what stands in a blank is translated too.

const FOLDER := "res://game/i18n/"

static var _started := false

var _patterns : Array[Dictionary] = []
var _said : Dictionary = {}
static var _ends := RegEx.create_from_string("([.!?]) ")
static var _hole := RegEx.create_from_string("\\{(\\w+)\\}")


static func start() -> void:
	if _started:
		return
	_started = true
	for language in ["es"]:
		var made := BlankWords.new()
		made.locale = language
		made._read(FOLDER + language + "_blanks.json")
		TranslationServer.add_translation(made)


func _read(path: String) -> void:
	var pairs : Dictionary = JSON.parse_string(FileAccess.get_file_as_string(path))
	for text : String in pairs:
		var pattern := "\\A"
		var longest := ""
		var from := 0
		for hole in _hole.search_all(text) + [null]:
			var part : String = text.substr(from, hole.get_start() - from) if hole else text.substr(from)
			longest = part if part.length() > longest.length() else longest
			for letter in part:
				pattern += "\\" + letter if letter in "\\^$.|?*+()[]{}/-" else letter
			if hole:
				pattern += "(?<%s>(?:(?![.!?] |\\n).)+?)" % hole.get_string(1) # never reaches into another sentence
				from = hole.get_end()
		_patterns.append({ "part": longest, "pattern": RegEx.create_from_string(pattern + "\\z"), "to": pairs[text] })


func _get_message(text: StringName, context: StringName) -> StringName:
	if context != &"":
		return &""
	if not _said.has(text):
		if _said.size() > 1000:
			_said.clear()
		_said[text] = &"" # what asks for itself on the way gets nothing
		_said[text] = StringName(_find(text))
	return _said[text]


## "" when it isn't known.
func _find(text: String) -> String:
	for one in _patterns:
		if not one.part in text:
			continue
		var hit : RegExMatch = one.pattern.search(text)
		if hit:
			var blanks := {}
			for name in hit.names:
				blanks[name] = ", ".join(Array(hit.get_string(name).split(", ")).map(_other)) if _other(hit.get_string(name)) == hit.get_string(name) \
						else _other(hit.get_string(name))
			return one.to.format(blanks)
	return _by_parts(text, "\n") if "\n" in text else _by_parts(text, " ", _ends)


## Every part has to be known.
func _by_parts(text: String, gap: String, ends: RegEx = null) -> String:
	var parts := Array(text.split(gap) if ends == null else ends.sub(text, "$1\n", true).split("\n"))
	if parts.size() < 2:
		return ""
	var others := parts.map(_other)
	for i in parts.size():
		if others[i] == parts[i] and parts[i] != "":
			return ""
	return gap.join(others)


func _other(text: String) -> String:
	return TranslationServer.translate(text)
