class_name AtmosScene
extends ApproachScene
## Shows an AtmosState and passes on what the player does. The numbers and what an answer leads to are in AtmosMaker.

const CLIPS := "res://game/atmos/sound/%s.wav"

var voice := AudioStreamPlayer.new()


func _ready() -> void:
	super()
	add_child(voice)


func _make_panel() -> EncounterPanel:
	return AtmosPanel.new()


func _make_stage() -> ApproachStage:
	return { "sound": SoundStage, "waves": WaveStage, "gate": GateStage }[state.problem.scene].new()


func _next_state() -> EncounterState:
	return AtmosState.start(state.problem.kind, randi())


func _solution() -> Dictionary:
	var p : Dictionary = state.problem
	var why : String = p.whys[state.outcome.answer] if p.whys and state.outcome.answer != null else ""
	return { "words": p.words if why == "" else why, "says": p.says, "slate": p.slate }


#region Sound
## Plays the sound from one direction, as it is heard on headphones.
func hear(called: String) -> void:
	voice.stream = load(CLIPS % called)
	voice.play()


## The one that is asked about.
func hear_it() -> void:
	if state.problem.scene == "sound":
		hear(state.problem.about.ways[state.problem.right])


func compare() -> void:
	state.helped = true
	hear("front")


func _play_start() -> void:
	await super()
	if is_inside_tree() and state.phase == EncounterState.WORK and not state.paused:
		hear_it()


func pause() -> void:
	voice.stop()
	super()
#endregion


func _on_key(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo and panel.choices and event.keycode >= KEY_1 and event.keycode <= KEY_4:
		mark(event.keycode - KEY_1)
	else:
		super(event)


func mark(choice: int) -> void:
	if busy or state.paused or state.phase != EncounterState.WORK:
		return
	state.mark(choice)
	panel.show_mark()
	_mark_facts()


func keep_draft() -> void:
	if panel.fields:
		state.draft = panel.written()[0]


func settle() -> void:
	if busy or state.paused or state.phase != EncounterState.WORK:
		return
	keep_draft()
	var result : Dictionary = state.settle()
	if result.has("problem"):
		panel.show_problems([result.problem])
	else:
		voice.stop()
		play_out()
