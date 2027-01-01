extends Node
## Plays Miguel's story: every line and every answer of the dialogue, saving and going on, and the encounters in between.
## Run: godot --headless --path . res://game/tests/story_test.tscn

const FILE := "user://story_test.cfg"
const SCENE := "res://game/story/story.tscn"
const GRADES := ["right", "again", "near", "miss"]
## Whoever only speaks over the phone in a scene.
const PHONE := { "call": ["Carmen"], "table": ["Beto"] }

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
	StoryState.file = FILE
	Reviews.file = "user://story_test_reviews.cfg"
	DirAccess.remove_absolute(FILE)
	_check_state()
	_check_people()
	await _check_words()
	await _check_box()
	await _check_play()
	for file in [FILE, Reviews.file]:
		DirAccess.remove_absolute(file)
	print("STORY TEST: ", "PASSED" if _failed == 0 else "%d FAILED" % _failed)
	get_tree().quit(1 if _failed else 0)


func _check_state() -> void:
	var kinds := StoryState.STEPS.filter(func(one): return one.has("meets")).map(func(one): return one.meets)
	_check(kinds == AtmosMaker.KINDS, "all encounters are in the story")
	var state := StoryState.new()
	state.at = 5
	state.grades = { "bearing": "near" }
	state.remember("letter", "read")
	state.keep()
	var back := StoryState.load_kept()
	_check(back.at == 5 and back.went("bearing") == "near" and back.chose("letter") == "read" and back.chose("shift") == "", "it is kept, and comes back")
	for damaged in [["at", "x"], ["at", 900], ["grades", 3], ["choices", { 4: [] }]]:
		var kept := ConfigFile.new()
		kept.set_value("story", damaged[0], damaged[1])
		kept.save(FILE)
		back = StoryState.load_kept()
		_check(back.at <= StoryState.STEPS.size() and back.grades.is_empty() and back.choices.is_empty(), "~a damaged file does no harm: %s" % [damaged])
	DirAccess.remove_absolute(FILE)
	var encounter := AtmosState.start("bearing", 1)
	encounter.outcome = { "grade": "right" }
	encounter.again = true
	state.settle(encounter)
	_check(state.went("bearing") == "again", "right after running back is told apart")


## Every way through every scene, by trying the answers and what was done before in many mixtures.
## Everybody is made of parts that exist, and who sits has the head lower than who stands.
func _check_people() -> void:
	for called in Cast.LOOKS:
		var who := Figure.make(called)
		add_child(who)
		var parts := who.find_children("*", "MeshInstance3D", true, false).map(func(one): return String(one.name))
		_check(parts.size() == Cast.LOOKS[called].parts.size(), "~%s has every part: %s" % [called, parts])
		var tall := who.head().y
		who.sit(0.46)
		_check(who.head().y < tall - 0.1, "~%s sits down: %.2f, %.2f" % [called, tall, who.head().y])
		who.free()
	_check(true, "the people: %d" % Cast.LOOKS.size())


func _check_words() -> void:
	var words : DialogueResource = load("res://game/story/chapter_1.dialogue")
	var seen := {}
	var ends := 0
	for step in StoryState.STEPS.filter(func(one): return one.has("scene")):
		_check(words.get_cues().has(step.scene), "~there is a scene %s" % step.scene)
		for round in 48:
			var state := StoryState.new()
			for i in 4:
				state.grades[AtmosMaker.KINDS[i]] = GRADES[(round >> (i % 2)) % 4]
			for what in [["letter", ["read", "left"]], ["shift", ["took", "refused"]], ["told", ["yes", "no"]], ["night", ["stayed", "went", "asked"]]]:
				if round % 5: # as if the scene had been skipped
					state.remember(what[0], what[1][round % what[1].size()])
			var stage := StoryStage.new()
			add_child(stage)
			stage.set_up(step.scene)
			var known := [{ "story": state, "stage": stage }]
			var line : DialogueLine = await words.get_next_dialogue_line(step.scene, known)
			var count := 0
			while line and count < 100:
				count += 1
				seen[line.text] = true
				_check(not line.text.contains("{{") and not line.text.contains("[") and line.text.length() < 200, "~a line as it should be: %s" % line.text)
				_check(not line.text.contains("—") and not line.text.contains(" - "), "~no dashes: %s" % line.text)
				if line.character:
					_check(Cast.LOOKS.has(line.character), "~%s is known" % line.character)
					_check((stage.people.has(line.character) and stage.people[line.character].visible) or line.character in PHONE.get(step.scene, []), "~%s is there to say: %s" % [line.character, line.text])
				var next := line.next_id
				if line.responses:
					var pick : DialogueResponse = line.responses[(round + count) % line.responses.size()]
					seen[pick.text] = true
					next = pick.next_id
				line = await words.get_next_dialogue_line(next, known)
			_check(count >= 4 and count < 100, "~%s comes to an end" % step.scene)
			ends += 1
			stage.free()
	# Every line of the file has to have been said by now.
	var missing := []
	for id in words.lines:
		var one : Dictionary = words.lines[id]
		if one.get("type", "") in ["dialogue", "response"] and not seen.has(one.text):
			missing.append(one.text)
	_check(seen.size() > 100 and missing.is_empty(), "%d lines and answers, all reached in %d ways through %s" % [seen.size(), ends, missing])


func _frames(count: int = 3) -> void:
	for i in count:
		await get_tree().process_frame


## The longest lines and answers have to fit, also in a small window.
func _check_box() -> void:
	for size in [Vector2i(1920, 1080), Vector2i(1280, 720)]:
		get_window().content_scale_size = Vector2i.ZERO
		get_window().size = size
		var box := StoryBox.new()
		add_child(box)
		box.say("Okafor", "word ".repeat(39), ["An answer that is about as long as they get", "Another", "And one more"])
		box.finish_typing()
		await _frames()
		_check(Rect2(Vector2.ZERO, size).encloses(box._panel.get_global_rect()), "words and three answers fit in %s: %s" % [size, box._panel.get_global_rect()])
		box.queue_free()


func _open() -> Node:
	get_tree().change_scene_to_file(SCENE)
	await _frames(4)
	return get_tree().current_scene


func _in_menu() -> bool:
	return get_tree().current_scene is CogitoMainMenuController


## Plays on to the next encounter or the end, always with the first answer.
func _talk(story: Node, at: int) -> void:
	for i in 600:
		if not is_instance_valid(story) or story != get_tree().current_scene or story.scene or story.state.at != at:
			return
		if story.box._answers.get_child_count() and not story.box.is_typing():
			story.box._answers.get_child(0).pressed.emit()
		else:
			story.box.press()
		await get_tree().process_frame
	_check(false, "the scene went on for too long")


func _check_play() -> void:
	DirAccess.remove_absolute(FILE)
	var story := await _open()
	# Leaving in the middle of a scene comes back to its beginning.
	await _frames(2)
	story.box.press()
	await _frames(2)
	story.box.press()
	story.leave()
	await _frames(4)
	_check(_in_menu() and StoryState.load_kept().at == 0, "leaving goes to the menu")
	story = await _open()
	var met := 0
	while is_instance_valid(story) and not story.state.is_over():
		var at : int = story.state.at
		if story.scene == null:
			await _talk(story, at)
			await _frames(2)
			_check(story.state.at == at + 1 or story.state.is_over(), "~part %d leads on" % at)
			continue
		var scene : AtmosScene = story.scene
		_check(scene.state.problem.kind == story.state.step().meets, "~the right encounter")
		if met == 1: # leaving an encounter keeps the place, and coming back asks
			scene.leave()
			await _frames(4)
			_check(_in_menu() and StoryState.load_kept().at == at, "leaving an encounter keeps the place")
			story = await _open()
			story.box.finish_typing()
			_check(story.box._answers.get_child_count() == 3, "coming back asks where to begin")
			story.box._answers.get_child(0).pressed.emit()
			await _frames(3)
			scene = story.scene
			_check(scene != null and story.state.at == at, "and goes on there")
		scene.begin()
		scene._skip = true
		while scene.busy:
			scene._skip = true
			await get_tree().process_frame
		var p := scene.state.problem
		if p.choices:
			scene.mark(p.right if met == 0 else (p.right + 1) % 4)
		else:
			scene.panel.fields[0].text = str(p.line.answer if met % 2 == 0 else p.line.high)
		scene.settle()
		while scene.busy:
			scene._skip = true
			await get_tree().process_frame
		_check(scene.state.phase == EncounterState.DONE, "~it is settled")
		scene.leave()
		await _frames(3)
		_check(story.state.grades.has(p.kind) and story.state.at == at + 1, "%s went \"%s\", and the story goes on" % [p.kind, story.state.went(p.kind)])
		met += 1
	_check(met == 4 and story.state.went("bearing") == "right", "all four were met")
	_check(InputRouter.input_stack.size() == 1, "nobody else listens to the keys: %d" % InputRouter.input_stack.size())
	story.box.press()
	await _frames(4)
	_check(_in_menu() and StoryState.load_kept().is_over(), "the end leads back to the menu")
	story = await _open()
	story.box.finish_typing()
	story.box._answers.get_child(0).pressed.emit()
	await _frames(3)
	_check(story.state.at == 0 and story.state.grades.is_empty(), "it can be played again from the beginning")
	for i in 3:
		story.skip()
		await _frames(2)
	_check(story.state.at == 3 and story.scene != null, "scenes can be skipped, encounters can't")
	story.skip()
	_check(story.state.at == 3, "~not even by asking")
	story.leave()
	await _frames(4)
