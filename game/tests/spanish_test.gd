extends Node
## Plays through the game in Spanish and looks at every text there is: nothing may stay in English, and nothing may stick out of the
## window. Run: godot --headless --path . res://game/tests/spanish_test.tscn

const SIZES := [Vector2i(1280, 720), Vector2i(1920, 1080)]
## The same in both languages: names, units and signs.
const SAME := ["Miguel", "Elena", "Rubén", "Lucía", "Beto", "Carmen", "Okafor", "English", "Español", "Deutsch", "Audio", "COGITO"]

var _failed : int = 0
var _seen : Dictionary = {}
var _spanish : Dictionary = {}
var _letters := RegEx.create_from_string("\\p{L}{3,}")
var _units := RegEx.create_from_string("LKFS|dBTP|kHz")


func _check(ok: bool, what: String) -> void:
	if not ok or not what.begins_with("~"):
		print("  ", "ok: " if ok else "FAIL: ", what)
	if not ok:
		_failed += 1


func _ready() -> void:
	_run.call_deferred()


func _run() -> void:
	reparent(get_tree().root)
	get_tree().current_scene = null
	StoryState.file = "user://spanish_test.cfg"
	Reviews.file = "user://spanish_test_reviews.cfg"
	TranslationServer.set_locale("es")
	for path in ["res://game/i18n/es.po", "res://game/i18n/es_story.po"]:
		var book : Translation = load(path)
		for text in book.get_translated_message_list():
			_spanish[text] = true
	_check_problems()
	await _check_story()
	await _check_menu()
	await _check_encounters()
	await _check_book()
	for text in ["To go over today: Hearing height, Loudness and true peak limits.", "Nothing to go over today. Something comes back tomorrow.",
			"Learn what an immersive audio engineer has to hear, work out and check.\nNothing to go over today. Something comes back in 3 days.",
			"Getting ready: 2 of 9", "Your answer: 1 samples"]:
		_text(text)
	_check(tr("You take 20, and have 80 of 100 left.") == "Recibes 20 de daño y te quedan 80 de 100.", "texts with numbers in them")
	_check(tr("Your answer: 1 samples") == "Tu respuesta: 1 muestra", "one sample: %s" % tr("Your answer: 1 samples"))
	_check(tr("It came from: high, back left. Compare the two ears first.") == "Dirección correcta: arriba, atrás a la izquierda. Compara primero los dos oídos.", "names in them too")
	_check(AtmosAnswer.read("140 muestras").value == 140.0 and AtmosAnswer.read("2,9 milisegundos").value == 2.9 and AtmosAnswer.read("3,5 decibelios").value == 3.5, "Spanish units can be written")
	TranslationServer.set_locale("en")
	_check(tr("You take 20, and have 80 of 100 left.") == "You take 20, and have 80 of 100 left." and tr("Go on") == "Go on", "English stays as it was")
	for file in [StoryState.file, Reviews.file]:
		DirAccess.remove_absolute(file)
	print("SPANISH TEST: ", "PASSED" if _failed == 0 else "%d FAILED" % _failed)
	get_tree().quit(1 if _failed else 0)


## A text that a label or button would ask for.
func _text(text: String) -> void:
	if _seen.has(text) or text.strip_edges() in SAME or not _letters.search(_units.sub(text, "", true)):
		return
	_seen[text] = true
	_check(_spanish.has(text) or tr(text) != text, "~in Spanish: %s" % text)


func _check_problems() -> void:
	for kind in AtmosMaker.KINDS:
		for number in 150:
			var p := AtmosMaker.make(kind, number)
			var answers : Array = [null] + (range(p.choices.size()) if p.choices else [])
			if AtmosMaker.has_number(p):
				var right : float = p.line.answer
				answers += [right, right + 0.3, right + 3.0, right + 400.0, maxf(right - 0.4, 0.0), 0.0, 1.0]
				if p.scene == "waves":
					answers += [p.about.far / 0.343 * (48.0 if p.about.samples else 1.0), p.about.ms, p.about.ms / 1000.0]
				for text in [p.line.label, p.line.unit, p.line.limits]:
					_text(text)
			for text in [p.words] + p.says + p.slate + p.choices + p.whys:
				_text(text)
			for fact in p.facts:
				_text(fact[0])
				_text(fact[1])
			for answer in answers:
				for text in AtmosMaker.told(p, AtmosMaker.outcome(p, answer)):
					_text(text)
			for text in p.whys + p.says:
				_check(tr(text) == "" or not tr(text).contains("{"), "~blanks are filled in: %s" % text)
	_check(true, "the encounters: %d texts" % _seen.size())


func _check_story() -> void:
	var words : DialogueResource = load("res://game/story/chapter_1.dialogue")
	var story := load("res://game/i18n/es_story.po") as Translation
	var count := 0
	for line in words.lines.values():
		if line.get("text", ""):
			count += 1
			_check(story.get_message(line.text, "dialogue") != &"", "~a line in Spanish: %s" % line.text)
	_check(count >= 180, "the story: %d lines and answers" % count)
	for step in StoryState.STEPS:
		_text(step.get("when", ""))
	var state := StoryState.new()
	var first : DialogueLine = await words.get_next_dialogue_line("kitchen", [{ "story": state, "stage": Node.new() }])
	_check(first.text.begins_with("La puerta"), "the first line is said in Spanish: %s" % first.text)
	var answers := 0
	var at := first
	for i in 60: # on to the first answers, as the story does
		if at == null or at.responses:
			break
		at = await words.get_next_dialogue_line(at.next_id, [{ "story": state, "stage": Node.new() }])
	for answer in at.responses if at else []:
		answers += 1
		_check(answer.text in ["Leer la carta.", "Dejarla donde está."], "an answer in Spanish: %s" % answer.text)
	_check(answers == 2, "the first two answers")
	get_tree().change_scene_to_file("res://game/story/story.tscn")
	await _look("the story")
	var box : StoryBox = get_tree().current_scene.find_children("*", "StoryBox", true, false)[0]
	for size in SIZES:
		get_tree().root.size = size
		for line in words.lines.values():
			if line.get("text", "").length() > 130:
				box.say("Okafor", story.get_message(line.text, "dialogue"), ["“No. Nadie hizo nada malo.”", "“Vete, que se te va el camión.”", "Desatarle la bota a su papá."])
				box.finish_typing()
				await _frames(2)
				_fits(box, "a long line")
	for text in ["You have played chapter 1 to the end.", "Play it again", "Back to the menu", "Chapter 1, part 2 of 9.", "Start over", "End of chapter 1"]:
		_text(text)


func _check_menu() -> void:
	TranslationServer.set_locale("en")
	var kept := FileAccess.get_file_as_string("user://language.cfg")
	DirAccess.remove_absolute("user://language.cfg")
	get_tree().change_scene_to_file("res://addons/cogito/EasyMenus/Scenes/main_menu.tscn")
	await _frames(4)
	var menu := get_tree().current_scene
	var choice : OptionButton = menu.find_child("LanguageOptionButton")
	choice.set_language_by_code("en")
	var button : Button = menu.find_child("LanguageButton", true, false)
	await _frames(2)
	_check(button.text == "Español" and TranslationServer.get_locale() == "en", "the menu offers Spanish: %s, %s" % [button.text, TranslationServer.get_locale()])
	_check(button.get_index() > 0 and not button.has_focus(), "it isn't the first thing on the menu")
	button.pressed.emit()
	await _frames(2)
	_check(button.text == "English" and TranslationServer.get_locale() == "es" and choice.load_language() == "es" and choice.languages[choice.selected].code == "es", "one press, and it is kept")
	await _look("the menu")
	menu.open_course("atmos")
	await _look("the course")
	menu.close_course()
	menu.find_child("OptionsButton").pressed.emit()
	var tabs : TabContainer = menu.find_children("TabContainer", "TabContainer", true, false)[0]
	for i in tabs.get_tab_count():
		if tabs.is_tab_hidden(i):
			continue
		tabs.current_tab = i
		_text(tabs.get_tab_title(i))
		await _look("options, %s" % tabs.get_tab_title(i))
	if kept:
		choice.save_language(kept.strip_edges())


func _check_encounters() -> void:
	Course.last_open = "atmos"
	for kind in AtmosMaker.KINDS:
		Course.asked = kind
		get_tree().change_scene_to_file("res://game/atmos/atmos_trial.tscn")
		await _look(kind + ", before")
		var scene : AtmosScene = get_tree().current_scene.scene
		scene.state.problem = AtmosMaker.make(kind, 5)
		scene._set_stage()
		scene.begin()
		scene._skip = true
		await _frames(5)
		await _look(kind + ", at work")
		scene.pause()
		await _look(kind + ", paused")
		scene.resume()
		var p := scene.state.problem
		scene.state.draft = "0"
		scene.state.chosen = (p.right + 1) % 4 if p.choices else -1
		scene.state.settle()
		scene.show_result()
		await _look(kind + ", the result")
		scene.show_solution()
		await _look(kind + ", the solution")


func _check_book() -> void:
	get_tree().change_scene_to_file("res://addons/cogito/EasyMenus/Scenes/main_menu.tscn")
	await _frames(4)
	var book := Spellbook.of(Course.called("atmos"))
	get_tree().current_scene.add_child(book)
	await _frames(4)
	for i in 6:
		await _look("the handbook, %d" % i)
		book.turn(1)
		await _frames(30)


## Every text on the screen, in windows of both sizes.
func _look(where: String) -> void:
	for size in SIZES:
		get_tree().root.size = size
		await _frames(4)
		for piece in get_tree().root.find_children("*", "", true, false):
			if (piece is Label or piece is Button or piece is Label3D) and piece.text and (piece is Label3D or piece.is_visible_in_tree()) and piece.can_auto_translate():
				_text(piece.text)
			if piece is LineEdit and piece.is_visible_in_tree():
				_text(piece.placeholder_text)
			if piece is SceneLabels:
				for mark in piece.marks:
					_text(mark.get("text", ""))
		_fits(get_tree().root, where)
	_check(true, "looked at %s" % where)


func _fits(from: Node, where: String) -> void:
	var window := get_tree().root.get_visible_rect().grow(1.0)
	for piece in from.find_children("*", "Control", true, false):
		if not (piece is Label or piece is Button) or not piece.is_visible_in_tree() or not piece.text or _scrolls(piece):
			continue
		var place : Rect2 = piece.get_global_transform_with_canvas() * Rect2(Vector2.ZERO, piece.size)
		_check(window.encloses(place), "~fits (%s, %s): %s %s" % [where, window.size, piece.text.left(50), place])


func _scrolls(piece: Node) -> bool:
	while piece:
		if piece is ScrollContainer:
			return true
		piece = piece.get_parent()
	return false


func _frames(count: int) -> void:
	for i in count:
		await get_tree().process_frame
