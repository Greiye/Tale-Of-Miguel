extends Node3D
## Plays Miguel's story: the scenes in chapter_1.dialogue and the encounters between them, in the order of StoryState.STEPS.
## The place is kept after every step. A miss is never in the way: it only changes what people say.

const WORDS := preload("res://game/story/chapter_1.dialogue")

var state : StoryState
var box := StoryBox.new()
var stage : StoryStage
var scene : AtmosScene
## Goes up whenever a step ends, so that what still waits for an answer of an older one gives up.
var _turn : int = 0
var _listening : bool = false


func _ready() -> void:
	if Course.last_open == "":
		Course.last_open = "atmos"
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	add_child(StageSun.new())
	add_child(box)
	box.skipped.connect(skip)
	box.left.connect(leave)
	state = StoryState.load_kept()
	_listen(true)
	if state.at == 0:
		play()
	else:
		_ask_where()


func _exit_tree() -> void:
	_listen(false)


func _listen(on: bool) -> void:
	if on != _listening:
		_listening = on
		if on:
			InputRouter.push(box.on_input)
		else:
			InputRouter.remove(box.on_input)


func _ask_where() -> void:
	_set_stage("table" if state.is_over() else _last_scene())
	if state.is_over():
		box.say("", "You have played chapter 1 to the end.", ["Play it again", "Back to the menu"])
	else:
		box.say("", "Chapter 1, part %d of %d." % [state.at + 1, StoryState.STEPS.size()], ["Go on", "Start over", "Back to the menu"])
	var turn := _turn
	var picked : int = await box.answered
	if turn != _turn:
		return
	if picked == 2 or (picked == 1 and state.is_over()):
		leave()
		return
	if picked == 1 or state.is_over():
		state.start_over()
	play()


func _last_scene() -> String:
	for i in range(state.at, -1, -1):
		if StoryState.STEPS[i].has("scene"):
			return StoryState.STEPS[i].scene
	return "kitchen"


func _set_stage(called: String) -> void:
	_clear_stage()
	stage = StoryStage.new()
	add_child(stage)
	stage.set_up(called)
	stage.camera.make_current()
	box.labels.camera = stage.camera


func _clear_stage() -> void:
	box.labels.camera = null
	if stage:
		stage.queue_free()
		stage = null


## Plays the step the story is at.
func play() -> void:
	_turn += 1
	if state.is_over():
		_end()
	elif state.step().has("meets"):
		_meet(state.step().meets)
	else:
		_play_scene(state.step(), _turn)


func _on() -> void:
	state.go_on()
	play()


## On to the next step without the rest of this one. What wasn't chosen stays open, and the later scenes can do without it.
func skip() -> void:
	if scene == null and not state.is_over() and state.step().has("scene"):
		_on()


func leave() -> void:
	_turn += 1
	get_tree().change_scene_to_packed(CogitoGlobals.cogito_settings.main_menu_scene)


#region Scenes
func _play_scene(step: Dictionary, turn: int) -> void:
	_set_stage(step.scene)
	box.title(step.when)
	await box.moved_on
	if turn != _turn:
		return
	var known := [{ "story": state, "stage": stage }]
	var line : DialogueLine = await WORDS.get_next_dialogue_line(step.scene, known)
	while turn == _turn and line:
		var next := line.next_id
		stage.speaks(line.character)
		box.say(line.character, line.text, line.responses.map(func(one): return one.text))
		box.labels.marks = stage.marks()
		if line.responses:
			var picked : int = await box.answered
			if turn != _turn:
				return
			next = line.responses[picked].next_id
		else:
			await box.moved_on
			if turn != _turn:
				return
		line = await WORDS.get_next_dialogue_line(next, known)
	if turn == _turn:
		_on()


func _end() -> void:
	box.title("End of chapter 1")
	var turn := _turn
	await box.moved_on
	if turn == _turn:
		leave()
#endregion


#region Encounters
func _meet(kind: String) -> void:
	box.clear()
	_clear_stage()
	_listen(false)
	scene = AtmosScene.new()
	add_child(scene)
	scene.over.connect(_met)
	var encounter := AtmosState.start(kind, randi())
	encounter.usual_timer("atmos")
	scene.open(encounter)


func _met() -> void:
	var encounter := scene.state
	encounter.keep_timer("atmos")
	if encounter.phase != EncounterState.DONE:
		leave()
		return
	state.settle(encounter)
	scene.queue_free()
	scene = null
	_listen(true)
	_on()
#endregion
