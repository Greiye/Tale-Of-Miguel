class_name CourseWords
extends Translation
## Shows the words of the story, or the real terms that a course is about, as the player chose ("words" in SpellOptions).
## The texts in the game are the story's. Each course brings a file of its own with the other form, named in its course file. Every
## label and button asks here by itself, the way it would for another language, so nothing has to be called for them. Only text
## that is drawn by hand has to ask with say(). Code is kept out of it with [method keep].

## Where the next line of an answer begins, below the words and not below its letter.
const NEXT_LINE := "\n      "

## The pairs that were found so far, for the tests.
static var used : Dictionary = {}
static var _books : Dictionary = {}
static var _said : Dictionary = {}
static var _one : CourseWords
static var _gaps := RegEx.create_from_string("“[^”]*”|(?<=[.!?:”])[ \\n]+|\\n+")


static func start() -> void:
	if _one == null:
		_one = CourseWords.new()
		_one.locale = TranslationServer.get_locale()
		TranslationServer.add_translation(_one)
	elif _one.locale != TranslationServer.get_locale():
		_one.locale = TranslationServer.get_locale()


## After the choice changed: everything on the screen asks again.
static func refresh() -> void:
	_said.clear()
	(Engine.get_main_loop() as SceneTree).root.propagate_notification(Node.NOTIFICATION_TRANSLATION_CHANGED)


## For code and whatever else has to stay as it is.
static func keep(node: Node) -> Node:
	node.auto_translate_mode = Node.AUTO_TRANSLATE_MODE_DISABLED
	return node


func _get_message(text: StringName, _context: StringName) -> StringName:
	var asked := String(text)
	var said := say(asked)
	return &"" if said == asked else StringName(said)


static func say(text: String) -> String:
	if text == "" or SpellOptions.of("words") == "story":
		return text
	var key := Course.last_open + "\n" + text
	if not _said.has(key):
		if _said.size() > 2000:
			_said.clear()
		_said[key] = _find(text)
	return _said[key]


## The text as a whole, or else sentence by sentence. What stands in “quotes” within a text was said or printed by someone, and stays.
static func _find(text: String) -> String:
	var whole := _look_up(text)
	if whole != "":
		return whole
	if text.begins_with("“") and text.ends_with("”") and text.count("“") == 1:
		return "“%s”" % _find(text.substr(1, text.length() - 2))
	if text.substr(1, 3) == "   ": # an answer behind its letter, with its other lines moved in: "A   One thing"
		return text.left(4) + _find(text.substr(4).replace(NEXT_LINE, "\n")).replace("\n", NEXT_LINE)
	var made := ""
	var from := 0
	for gap in _gaps.search_all(text):
		if gap.get_string().begins_with("“"):
			continue
		made += _sentence(text.substr(from, gap.get_start() - from)) + gap.get_string()
		from = gap.get_end()
	return made + _sentence(text.substr(from))


static func _sentence(text: String) -> String:
	var found := _look_up(text)
	if found != "":
		return found
	return _topics(text)


## Topics in a list: "You had right: one, another."
static func _topics(text: String) -> String:
	var end := text.right(1) if text.right(1) in [".", ":"] else ""
	var names := Array(text.trim_suffix(end).split(", "))
	for book in _open_books():
		if names.any(func(one): return book.topics.has(one)):
			return ", ".join(names.map(func(one): return book.exact.get(one, one) if book.topics.has(one) else one)) + end
	return text


## "" when there is no pair for it.
static func _look_up(text: String) -> String:
	for book in _open_books():
		if book.exact.has(text):
			used[text] = true
			return book.exact[text]
		for one in book.patterns:
			if not one.has_part in text:
				continue
			var hit : RegExMatch = one.pattern.search(text)
			if hit:
				used[one.story] = true
				var blanks := {}
				for name in hit.names:
					blanks[name] = _topics(hit.get_string(name)) if name == "topics" else hit.get_string(name)
				return one.real.format(blanks)
	return ""


## The one of the course that is open, or those of all courses when none is.
static func _open_books() -> Array:
	if _books.is_empty():
		for course in Course.all():
			_books[course.id] = _read(course)
	return [_books[Course.last_open]] if _books.has(Course.last_open) else _books.values()


static func _read(course: Course) -> Dictionary:
	var book := { "exact": {}, "patterns": [], "topics": {} }
	for topic in course.topics:
		book.topics[topic.title] = true
	var pairs : Variant = JSON.parse_string(FileAccess.get_file_as_string(course.words)) if course.words else []
	var blank := RegEx.create_from_string("\\{(\\w+)\\}")
	for pair in pairs if pairs is Array else []:
		var blanks := blank.search_all(pair.story)
		if blanks.is_empty():
			book.exact[pair.story] = pair.real
			continue
		# A blank never reaches into another sentence or line.
		var pattern := "(?s)\\A"
		var from := 0
		var longest := ""
		for hole in blanks + [null]:
			var part : String = pair.story.substr(from, hole.get_start() - from) if hole else pair.story.substr(from)
			longest = part if part.length() > longest.length() else longest
			pattern += _escaped(part)
			if hole:
				pattern += "(?<%s>(?:(?![.!?] |\\n).)+?)" % hole.get_string(1)
				from = hole.get_end()
		book.patterns.append({ "story": pair.story, "real": pair.real, "has_part": longest, "pattern": RegEx.create_from_string(pattern + "\\z") })
	return book


static func _escaped(text: String) -> String:
	var made := ""
	for letter in text:
		made += "\\" + letter if letter in "\\^$.|?*+()[]{}/-" else letter
	return made
