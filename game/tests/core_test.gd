extends Node
## Checks what every course shares: the clock, health, pausing, slow motion, running back and the panels. A made-up encounter
## that no course has is built from the shared parts alone. Run: godot --headless --path . res://game/tests/core_test.tscn

## Nothing in these may lean on a course.
const CORE := ["res://game/core", "res://game/gothic", "res://game/book", "res://game/learning", "res://game/courses/course.gd"]
## Folders that belong to everybody.
const SHARED := ["res://game/core/", "res://game/gothic/", "res://game/courses/", "res://game/book/", "res://game/learning/", "res://game/web/"]
const COURSE_WORDS := ["atmos", "loudness", "speaker", "master", "bearing"]

var _failed : int = 0


class ToyState extends EncounterState:
	func answer(right: bool) -> void:
		outcome = { "grade": "right" if right else "miss", "harm": 0 if right else 30 }
		hurt(outcome.harm)
		phase = DONE

	func _time_up() -> void:
		answer(false)

	func _kept() -> Array:
		return ["phase", "problem", "outcome", "health", "progress", "timer_on", "minutes", "again"]


class ToyStage extends ApproachStage:
	var hung : float = 0.0

	func _ready() -> void:
		camera = Camera3D.new()
		add_child(camera)

	func set_up(p: Dictionary) -> void:
		problem = p

	func hang(progress: float) -> void:
		hung = progress

	func start_length() -> float:
		return 0.05

	func length(_outcome: Dictionary) -> float:
		return 0.1

	func in_view() -> Array:
		return [Vector3(-1, 0, 0), Vector3(1, 1, 0)]


class ToyPanel extends EncounterPanel:
	func show_ready() -> void:
		_add_row(_sheet("Toy", 700), [["Start", scene.begin]], true)

	func show_pause() -> void:
		_pause_page("It has stopped.", "Leave")

	func show_work() -> void:
		var column := _side_column()
		clock = _plain("", 30)
		column.add_child(clock)
		_add_field(column, "How many", "of them", "", "a number")
		_add_row(column, [["Pause", scene.pause]])

	func show_result(_coin_text: String, buttons: Array) -> void:
		_add_row(_side_column(), buttons, true)


class ToyScene extends ApproachScene:
	func _make_panel() -> EncounterPanel:
		return ToyPanel.new()

	func _make_stage() -> ApproachStage:
		return ToyStage.new()

	func _solution() -> Dictionary:
		return { "words": "Toy", "says": ["Count them."], "slate": ["1, 2, 3"] }

	func settle() -> void:
		state.answer(false)
		play_out()


func _check(ok: bool, what: String) -> void:
	print("  ", "ok: " if ok else "FAIL: ", what)
	if not ok:
		_failed += 1


func _ready() -> void:
	_run.call_deferred()


func _run() -> void:
	_check_names()
	_check_state()
	await _check_scene()
	print("CORE TEST: ", "PASSED" if _failed == 0 else "%d FAILED" % _failed)
	get_tree().quit(1 if _failed else 0)


func _files() -> Array:
	var found := []
	for path : String in CORE:
		if path.ends_with(".gd"):
			found.append(path)
			continue
		for file in DirAccess.get_files_at(path):
			if file.ends_with(".gd"):
				found.append(path.path_join(file))
	return found


func _check_names() -> void:
	var foreign := {}
	for one in ProjectSettings.get_global_class_list():
		if one.path.begins_with("res://game/") and not SHARED.any(func(folder): return one.path.begins_with(folder)):
			foreign[str(one["class"])] = one.path
	var words := RegEx.create_from_string("[A-Za-z]+")
	var files := _files()
	_check(files.size() >= 10 and foreign.size() >= 5, "there are %d shared files, and %d classes they must not use" % [files.size(), foreign.size()])
	var leans := []
	for path in files:
		for found in words.search_all(FileAccess.get_file_as_string(path)):
			var word := found.get_string()
			if foreign.has(word) or word.to_lower() in COURSE_WORDS:
				leans.append("%s: %s" % [path.get_file(), word])
	_check(leans.is_empty(), "nothing shared names a course or anything in one %s" % [leans if leans else ""])


func _check_state() -> void:
	var state := ToyState.new()
	state.phase = EncounterState.READY
	_check(not state.advance(1000.0) and state.progress == 0.0, "nothing moves before it begins")
	state.begin()
	state.set_timer(true, 2.0)
	state.advance(30.0)
	_check(is_equal_approx(state.seconds_left(), 90.0), "the clock counts down")
	state.paused = true
	state.advance(30.0)
	_check(is_equal_approx(state.seconds_left(), 90.0), "and stops in a pause")
	state.paused = false
	state.set_timer(true, 4.0)
	_check(is_equal_approx(state.seconds_left(), 180.0), "a longer timer slows it down where it is")
	state.set_timer(false, 4.0)
	state.advance(100000.0)
	_check(state.progress == EncounterState.DRIFT_END and state.phase == EncounterState.WORK, "without a timer it waits just short of the end")
	state.set_timer(true, 4.0)
	_check(state.advance(240.0) and state.phase == EncounterState.DONE and state.health == 70.0, "when the time is up it's settled, once")
	_check(state.can_rewind(), "a miss can be run back")
	state.rewind()
	_check(state.phase == EncounterState.WORK and state.again and state.progress == 0.0 and state.outcome.is_empty() and state.health == 70.0, "from the start, and what was lost stays lost")
	state.answer(true)
	_check(not state.can_rewind(), "what went right isn't run back")
	state.health = 10.0
	state.hurt(30.0)
	state.outcome = { "grade": "miss" }
	_check(state.is_down() and state.health == 0.0 and not state.can_rewind(), "nor is one that put you down")
	state.set_timer(false, 7.0)
	state.keep_timer("toy")
	var next := ToyState.new()
	next.usual_timer("toy")
	var other := ToyState.new()
	other.usual_timer("another")
	_check(not next.timer_on and next.minutes == 7.0 and other.timer_on and other.minutes == 5.0, "each encounter remembers its own timer")


func _wait_for(ready: Callable) -> void:
	for i in 600:
		if ready.call():
			return
		await get_tree().process_frame


func _press(from: Node, text: String) -> void:
	for button : Button in from.find_children("*", "Button", true, false):
		if button.text == text and not button.is_queued_for_deletion() and button.is_visible_in_tree():
			button.pressed.emit()
			return
	_check(false, "there is a button \"%s\"" % text)


func _check_scene() -> void:
	var scene := ToyScene.new()
	scene.is_trial = true
	add_child(scene)
	var state := ToyState.new()
	state.phase = EncounterState.READY
	scene.open(state)
	_press(scene, "Start")
	await _wait_for(func(): return not scene.busy and state.phase == EncounterState.WORK)
	await get_tree().create_timer(0.1).timeout
	_check(state.progress > 0.0 and scene.stage.hung == state.progress and scene.panel.clock.text.begins_with("5:0"), "a made-up encounter runs on the shared parts, slowed down")
	_press(scene, "Pause")
	var here := state.progress
	await get_tree().create_timer(0.1).timeout
	_check(state.progress == here, "it can be paused")
	_press(scene, "Go on")
	scene.settle()
	await _wait_for(func(): return not scene.busy)
	_press(scene, "See how it goes")
	_press(scene, "Rewind")
	_check(scene.busy, "it runs back")
	await _wait_for(func(): return not scene.busy)
	_check(state.phase == EncounterState.WORK and state.again and state.health == 70.0, "to the start of the same one")
	scene.queue_free()
	await get_tree().process_frame
