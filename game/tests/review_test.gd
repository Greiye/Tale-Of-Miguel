extends Node
## Checks the reviews every course has: progress kept apart and safely, and help that fades. Run: godot --headless --path . res://game/tests/review_test.tscn

const TestClock := preload("res://game/tests/test_clock.gd")
const FILE := "user://review_test.cfg"

var clock : GameClock
var _failed : int = 0


func _check(ok: bool, what: String) -> void:
	print("  ", "ok: " if ok else "FAIL: ", what)
	if not ok:
		_failed += 1


func _ready() -> void:
	_run.call_deferred()


func _run() -> void:
	clock = TestClock.new()
	ReviewSchedule.usual_clock = clock
	Reviews.file = FILE
	_start_empty()
	_check_courses()
	_check_apart()
	_check_file()
	_check_fading()
	_start_empty()
	print("REVIEW TEST: ", "PASSED" if _failed == 0 else "%d FAILED" % _failed)
	get_tree().quit(1 if _failed else 0)


func _start_empty() -> void:
	for path in [FILE, FILE + ".damaged"]:
		if FileAccess.file_exists(path):
			DirAccess.remove_absolute(path)
	Reviews.forget()


func _sorted(list: Array) -> Array:
	var made := list.duplicate()
	made.sort()
	return made


func _check_courses() -> void:
	var ids := {}
	for course in Course.all():
		_check(not ids.has(course.id) and course.id.is_valid_identifier(), "%s has an id of its own" % course.title)
		ids[course.id] = true
		var topics := course.topic_ids()
		_check(topics.size() > 0 and topics.all(func(id): return topics.count(id) == 1 and course.topic_title(id) != ""), "%s lists its topics, each once and with a title" % course.title)
	_check(Course.called("nobody") == null, "a course that isn't there is nobody")


## The same name in two courses is two topics.
func _check_apart() -> void:
	var one := _toy("toy_one")
	var other := _toy("toy_two")
	Reviews.right(one, "reading")
	Reviews.miss(other, "reading")
	_check(Reviews.of(one).topics.reading.box == 2 and Reviews.of(other).topics.reading.box == 1 and Reviews.of(other).topics.reading.miss == 1, "two courses with a topic of the same name don't touch each other")
	Reviews.right(one, "unheard_of")
	_check(not Reviews.of(one).is_met("unheard_of"), "a topic the course doesn't list isn't kept")
	Reviews.forget()
	_check(Reviews.of(one).topics.reading.box == 2 and Reviews.of(other).topics.reading.miss == 1, "both are still there the next time")
	_check(Reviews.of(one).is_ready("reading") and Reviews.of(other).is_ready("reading"), "nobody has to help first")


func _toy(id: String) -> Course:
	var toy := Course.new()
	toy.id = id
	toy.title = "Toy"
	toy.topics = [{ "id": "reading", "title": "Reading" }, { "id": "sums", "title": "Sums" }] as Array[Dictionary]
	return toy


func _check_file() -> void:
	_start_empty()
	var toy := _toy("toy_one")
	_check(Reviews.of(toy).topics.is_empty() and Reviews.line(toy) == "" and not FileAccess.file_exists(FILE), "without a file it starts empty, and only looking writes nothing")
	Reviews.right(toy, "sums")
	_check(Reviews.line(toy).contains("tomorrow"), "after a right one: %s" % Reviews.line(toy))
	clock.seconds += TestClock.DAY
	_check(Reviews.line(toy).contains("Sums"), "the day after it says what is due: %s" % Reviews.line(toy))
	Reviews.practice(toy, "sums")
	_check(Reviews.of(toy).topics.sums.box == 2 and Reviews.of(toy).topics.sums.days.size() == 1 and "sums" in Reviews.of(toy).due(), "practice changes nothing that is due")
	var junk := FileAccess.open(FILE, FileAccess.WRITE)
	junk.store_string("[toy_one\nbroken=")
	junk.close()
	Reviews.forget()
	_check(Reviews.of(toy).topics.is_empty(), "a damaged file starts empty")
	Reviews.right(toy, "sums")
	_check(FileAccess.get_file_as_string(FILE + ".damaged").contains("broken=") and Reviews.of(toy).is_met("sums"), "and is put aside before anything is written over it")
	_start_empty()


func _check_fading() -> void:
	_start_empty()
	var toy := _toy("toy_help")
	toy.topics = [{ "id": "reading", "title": "Reading" }, { "id": "int", "title": "Numbers" }, { "id": "division", "title": "Division" }, { "id": "printing", "title": "Printing" }] as Array[Dictionary]
	_check(FadingHelp.new_ones(toy) == toy.topic_ids(), "nothing met: every topic is helped step by step")
	var told := FadingHelp.take(toy, { "reading": true, "int": false })
	_check(told == { "faded": ["reading"], "back": [] } and not FadingHelp.is_new(toy, "reading") and FadingHelp.is_new(toy, "int"), "one right cast fades a topic by itself, a miss leaves a new one new")
	_check(FadingHelp.take(toy, { "reading": true }) == { "faded": [], "back": [] }, "it is only told once")
	Reviews.forget()
	_check(not FadingHelp.is_new(toy, "reading") and FadingHelp.is_new(toy, "division"), "and is kept when the game is closed")
	Reviews.miss(toy, "int")
	Reviews.forget()
	_check(not FadingHelp.is_new(toy, "reading"), "also when something else is written")
	told = FadingHelp.take(toy, { "reading": false })
	_check(told == { "faded": [], "back": ["reading"] } and FadingHelp.is_new(toy, "reading"), "a miss brings the help back")
	Reviews.forget()
	_check(FadingHelp.is_new(toy, "reading"), "which is kept too")
	_check(FadingHelp.take(toy, { "nonsense": true }) == { "faded": [], "back": [] }, "a topic the course doesn't have is ignored")
	_check(FadingHelp.take(toy, {}) == { "faded": [], "back": [] }, "nothing counted, nothing changes")
	# Progress from before there was fading: what was right without help since the last miss has faded.
	_start_empty()
	Reviews.right(toy, "reading")
	Reviews.miss(toy, "int")
	for damaged in [null, "what", [3, "nonsense", "int"]]:
		var kept := ConfigFile.new()
		kept.load(FILE)
		kept.set_value("toy_help", "faded", damaged)
		kept.save(FILE)
		Reviews.forget()
		if damaged is Array:
			_check(FadingHelp.new_ones(toy) == ["reading", "division", "printing"], "what makes no sense in the file is left out")
		else:
			_check(FadingHelp.new_ones(toy) == ["int", "division", "printing"], "older progress, or a damaged entry: %s" % [damaged])
	_start_empty()
