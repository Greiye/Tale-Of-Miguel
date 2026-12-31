extends Node
## Checks the Atmos course: works every made problem out again from what the player is shown, the grades, the reviews, the clips,
## and plays each encounter through. Run: godot --headless --path . res://game/tests/atmos_test.tscn
## Add "-- --lines" to print samples instead.

const MADE := 1500
const FILE := "user://atmos_test_reviews.cfg"

var _failed : int = 0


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
	if "--lines" in OS.get_cmdline_user_args():
		_print_lines()
		get_tree().quit()
		return
	Reviews.file = FILE
	DirAccess.remove_absolute(FILE)
	Reviews.forget()
	_check_course()
	_check_reading()
	_check_sounds()
	_check_clips()
	_check_delays()
	_check_limits()
	_check_state()
	for kind in AtmosMaker.KINDS:
		await _check_scene(kind)
	await _check_menu()
	DirAccess.remove_absolute(FILE)
	print("ATMOS TEST: ", "PASSED" if _failed == 0 else "%d FAILED" % _failed)
	get_tree().quit(1 if _failed else 0)


func _print_lines() -> void:
	for kind in AtmosMaker.KINDS:
		for i in 4:
			var p := AtmosMaker.make(kind, i)
			print("\n=== %s, %s: %s\n  %s" % [kind, p.form, p.words, p.facts])
			for k in p.says.size():
				print("  > %s || %s" % [p.says[k], p.slate[k]])
			for answer in (range(p.choices.size()) if p.choices else [p.line.answer, p.line.answer + 0.4, maxf(p.line.answer - 1.0, 0.0)]) + [null]:
				var o := AtmosMaker.outcome(p, answer)
				print("  %s -> %s %s" % [answer, o.grade, AtmosMaker.told(p, o)])


func _check_course() -> void:
	var course := Course.called("atmos")
	_check(course != null and Course.all().size() == 1, "there is one course")
	_check(course.topic_ids() == AtmosMaker.KINDS, "with a topic for each kind")
	_check(course.kinds_in("res://game/atmos/atmos_trial.tscn").map(func(e): return e.kind) == AtmosMaker.KINDS, "and an entry for each kind")
	for entry in course.entries:
		_check(course.label_of(entry) != "", "%s: %s" % [entry.name, course.label_of(entry)])
	var book := Spellbook.of(course)
	add_child(book)
	_check(book.pages.size() >= 6, "the handbook opens")
	book.free()


func _check_reading() -> void:
	for each in [["2.9", 2.9], ["2,9 ms", 2.9], [" 140 samples", 140.0], ["0", 0.0], [".5dB", 0.5], ["−3", -3.0]]:
		_check(AtmosAnswer.read(each[0]).problem == "" and is_equal_approx(AtmosAnswer.read(each[0]).value, each[1]), "~reads %s" % each[0])
	for junk in ["", "abc", "1e3", "2.9.1", "nan", "ms"]:
		_check(AtmosAnswer.read(junk).problem != "", "~asks again for \"%s\"" % junk)
	print("  ok: answers are read")


func _check_sounds() -> void:
	var seen := {}
	for kind in ["bearing", "height"]:
		for i in MADE:
			var p := AtmosMaker.make(kind, i)
			var ways : Array = p.about.ways
			var it : String = ways[p.right]
			seen[it] = true
			_check(ways.size() == 4 and p.choices.size() == 4 and ways.all(func(w): return ways.count(w) == 1), "~four different places")
			for k in 4:
				var grade : String = AtmosMaker.outcome(p, k).grade
				var x := AtmosMaker.way(ways[k]).x
				_check(grade == ("right" if k == p.right else "near" if absf(x - AtmosMaker.way(it).x) < 0.1 else "miss"), "~the grade of %s for %s" % [ways[k], it])
				_check((p.whys[k] == "") == (k == p.right), "~a wrong place says why")
	_check(seen.size() == AtmosMaker.WAYS.size(), "every direction comes up")
	_check(AtmosMaker.way("left").x < -0.99 and AtmosMaker.way("front").z < -0.99 and AtmosMaker.way("above").y > 0.99, "directions point where they say")
	_check(AtmosMaker.same_side("front", "above") and AtmosMaker.same_side("top_front_left", "top_back_left") and not AtmosMaker.same_side("left", "right"), "only what sounds equally far to one side is nearly right")


## Reads the clips themselves: the louder ear has to be on the side the game says, and none may give itself away by loudness.
func _check_clips() -> void:
	var levels := []
	for called in AtmosMaker.WAYS:
		var clip : AudioStreamWAV = load(AtmosScene.CLIPS % called)
		_check(clip.stereo and clip.mix_rate == 48000 and clip.format == AudioStreamWAV.FORMAT_16_BITS, "~%s is 48 kHz stereo, uncompressed" % called)
		var sums := [0.0, 0.0]
		for i in range(0, clip.data.size() - 3, 4):
			for ear in 2:
				sums[ear] += pow(clip.data.decode_s16(i + ear * 2) / 32768.0, 2.0)
		var lean := 10.0 * log(sums[0] / sums[1]) / log(10.0)
		levels.append(10.0 * log(sums[0] + sums[1]) / log(10.0))
		var x := AtmosMaker.way(called).x
		_check(lean > 3.0 if x < -0.1 else lean < -3.0 if x > 0.1 else absf(lean) < 1.5, "%s: left ear %+.1f dB" % [called, lean])
	_check(levels.max() - levels.min() < 0.2, "all are equally loud")


func _number(text: String) -> float:
	return text.replace("−", "-").to_float()


func _check_delays() -> void:
	var forms := {}
	for i in MADE:
		var p := AtmosMaker.make("delay", i)
		var ways := [_number(p.facts[0][1]), _number(p.facts[1][1])]
		var ms : float = (ways.max() - ways.min()) / 343.0 * 1000.0
		var answer := ms * 48.0 if p.form == "samples" else ms
		forms[p.form] = true
		_check(absf(answer - p.line.answer) < 0.001, "~worked out again: %s" % answer)
		_check(("left" in p.line.label) == (ways[0] < ways[1]), "~the nearer speaker gets the delay")
		_check(ms > 1.0 and ms < 10.0, "~a delay as in a real room")
		var written := "%d" % roundi(answer) if p.form == "samples" else "%.1f" % answer
		_check(AtmosMaker.outcome(p, _number(written)).grade == "right", "~rounding is fine: %s" % written)
		# With 340 or 344 m/s, and 2.9 ms a metre, it still has to be right.
		for other in [ms * 343.0 / 340.0, ms * 343.0 / 344.0, (ways.max() - ways.min()) * 2.9]:
			_check(AtmosMaker.outcome(p, other * (48.0 if p.form == "samples" else 1.0)).grade == "right", "~another usual speed of sound: %.3f for %.3f" % [other, ms])
		_check(AtmosMaker.outcome(p, 0.0).grade == "miss", "~no delay is a miss")
		var whole : float = ways.max() / 343.0 * 1000.0 * (48.0 if p.form == "samples" else 1.0)
		var o := AtmosMaker.outcome(p, whole)
		_check(o.grade == "miss" and "whole travel time" in AtmosMaker.told(p, o)[1], "~the usual mistake is named")
	_check(forms.size() == 2, "delays in ms and in samples, all worked out again")


func _check_limits() -> void:
	var forms := {}
	for i in MADE:
		var p := AtmosMaker.make("limits", i)
		var loud := roundi(_number(p.facts[0][1]) * 10.0) + 180
		var peak := roundi(_number(p.facts[2][1]) * 10.0) + 10
		var cut := maxi(maxi(loud, peak), 0)
		forms[p.form] = true
		_check(roundi(p.line.answer * 10.0) == cut, "~worked out again: %s" % cut)
		for tenths in range(0, 90):
			var o := AtmosMaker.outcome(p, tenths / 10.0)
			_check(o.passes == (tenths >= cut), "~%s passes or not" % tenths)
			_check(o.grade == ("miss" if tenths < cut else "right" if tenths == cut else "near"), "~%s for %s: %s" % [tenths, cut, o.grade])
			if not o.passes:
				_check(AtmosMaker.told(p, o)[1].contains("%.1f dB over" % ((loud - tenths) / 10.0)) if loud > tenths else true, "~it says how far over")
	_check(forms.size() == 3, "loudness over, peak over and neither, all worked out again")


func _check_state() -> void:
	var course := Course.called("atmos")
	var state := AtmosState.start("limits", 1)
	state.begin()
	state.draft = "?"
	_check(state.settle().has("problem") and state.phase == EncounterState.WORK, "what can't be read costs nothing")
	state.draft = "99"
	_check(state.settle().has("problem"), "nor does what can't be done")
	while state.problem.form == "clear":
		state = AtmosState.start("limits", randi())
		state.begin()
	state.draft = "0"
	state.settle()
	_check(state.outcome.grade == "miss" and state.health == 60.0 and Reviews.of(course).topics.limits.miss == 1, "a miss costs health and comes back in the reviews")
	state.rewind()
	state.draft = str(state.problem.line.answer)
	state.settle()
	_check(state.outcome.grade == "right" and state.health == 60.0 and Reviews.of(course).topics.limits.box == 1, "after running back, right isn't counted")
	var ear := AtmosState.start("bearing", 1)
	ear.begin()
	_check(ear.settle().has("problem"), "one has to be marked first")
	ear.helped = true
	ear.mark(ear.problem.right)
	ear.settle()
	_check(ear.outcome.grade == "right" and Reviews.of(course).topics.bearing.box == 1, "with comparing, it counts as practice")
	ear = AtmosState.start("bearing", 2)
	ear.begin()
	ear.mark(ear.problem.right)
	ear.settle()
	_check(Reviews.of(course).topics.bearing.box == 2, "without, it counts")
	var late := AtmosState.start("delay", 1)
	late.begin()
	late.set_timer(true, 1.0)
	_check(late.advance(61.0) and late.outcome.timed_out and late.outcome.grade == "miss", "too late is a miss")
	var kept : Dictionary = bytes_to_var(var_to_bytes(late.to_dict()))
	var back := AtmosState.new()
	back.fill(kept)
	_check(back.to_dict() == late.to_dict(), "it can be saved")


func _frames(count: int = 3) -> void:
	for i in count:
		await get_tree().process_frame


func _until(ready: Callable) -> void:
	for i in 3000:
		if ready.call():
			return
		await get_tree().process_frame
	_check(false, "it took too long")


func _press(from: Node, text: String) -> void:
	for button : Button in from.find_children("*", "Button", true, false):
		if button.text == text and not button.is_queued_for_deletion() and button.is_visible_in_tree():
			button.pressed.emit()
			return
	_check(false, "there is a button \"%s\"" % text)


func _out_of_reach(scene: Node, size: Vector2i) -> Array:
	var room := Rect2(Vector2.ZERO, size).grow(1.0)
	return scene.find_children("*", "Button", true, false).filter(func(b): return b.is_visible_in_tree() and not b.is_queued_for_deletion() \
			and not room.encloses(b.get_global_transform_with_canvas() * Rect2(Vector2.ZERO, b.size))).map(func(b): return b.text)


## Each way it can end, shown at several moments, and run back.
func _check_scene(kind: String) -> void:
	var window := get_window()
	window.content_scale_size = Vector2i.ZERO
	for size in [Vector2i(1920, 1080), Vector2i(1280, 720)]:
		window.size = size
		var scene := AtmosScene.new()
		scene.is_trial = true
		add_child(scene)
		var state := AtmosState.start(kind, 5)
		scene.open(state)
		await _frames()
		_check(_out_of_reach(scene, size).is_empty(), "%s, first page, %s: all in the window %s" % [kind, size, _out_of_reach(scene, size)])
		_press(scene, "Go")
		scene._skip = true
		await _until(func(): return not scene.busy)
		await _frames()
		_check(_out_of_reach(scene, size).is_empty(), "%s, at work, %s: all in the window %s" % [kind, size, _out_of_reach(scene, size)])
		_press(scene, "Pause")
		await _frames()
		_check(state.paused and _out_of_reach(scene, size).is_empty(), "~the pause page fits")
		_press(scene, "Go on")
		if AtmosMaker.has_number(state.problem):
			scene.panel.fields[0].text = str(state.problem.line.high)
		else:
			scene.mark((state.problem.right + 1) % 4)
		_press(scene, AtmosPanel.SETTLE[state.problem.scene])
		_check(scene.busy, "~it plays out")
		await _until(func(): return not scene.busy)
		await _frames()
		_check(not state.is_right() and _out_of_reach(scene, size).is_empty(), "%s, result, %s: all in the window %s" % [kind, size, _out_of_reach(scene, size)])
		_press(scene, "See how it goes")
		await _frames()
		_check(_out_of_reach(scene, size).is_empty(), "~the solution fits %s" % [_out_of_reach(scene, size)])
		_press(scene, "Rewind")
		await _until(func(): return not scene.busy)
		_check(state.phase == EncounterState.WORK and state.again, "~%s runs back" % kind)
		var answers : Array = [null] + (range(4) if state.problem.choices else [0.0, state.problem.line.answer, state.problem.line.answer + 0.3, state.problem.line.high])
		for answer in answers:
			var o := AtmosMaker.outcome(state.problem, answer)
			for k in [0.0, 0.3, 0.6, 1.0, 0.5]:
				scene.stage.pose(o, scene.stage.length(o) * k)
			_check(scene.stage.length(o) < 14.0, "~it doesn't take long")
		scene.queue_free()
		await _frames()


func _check_menu() -> void:
	get_window().size = Vector2i(1920, 1080)
	for entry in Course.called("atmos").entries.filter(func(e): return e.has("opens")):
		Course.last_open = ""
		get_tree().change_scene_to_file("res://addons/cogito/EasyMenus/Scenes/main_menu.tscn")
		await _frames(4)
		var menu : CogitoMainMenuController = get_tree().current_scene
		menu.open_course("atmos")
		await _frames()
		menu.find_child(entry.name, true, false).pressed.emit()
		await _frames(6)
		var opened := get_tree().current_scene
		_check(opened.scene_file_path == entry.opens and opened.scene.state.problem.kind == entry.kind, "%s opens with its own kind" % entry.title)
		opened._leave()
		await _frames(4)
		_check(get_tree().current_scene is CogitoMainMenuController and get_tree().current_scene.course.id == "atmos", "~and leaving goes back to the course")
