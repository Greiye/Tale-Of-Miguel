class_name ApproachScene
extends EncounterScene
## An encounter in which something is on its way, slowed down, and one answer decides how it ends: it begins at real speed,
## hangs while the player works, plays out, and can be run back. What there is to see is in an ApproachStage.
## An encounter that builds on this says which panel, stage and solution it has, and what comes next.

## The player is finished with it. The state tells whether anything was decided.
signal over

var stage : ApproachStage
var _sway : float = 0.0


#region Each encounter has its own
func _make_stage() -> ApproachStage:
	return ApproachStage.new()


## How this one goes, as SolutionPage wants it.
func _solution() -> Dictionary:
	return {}


func _rewind_note() -> String:
	return SolutionPage.NOTE


## Another one, for trying again from the main menu.
func _next_state() -> EncounterState:
	return state


## What is pointed out in the scene while the player works.
func _marks() -> Array:
	return stage.marks(state.chosen)
#endregion


func open(encounter: EncounterState) -> void:
	_take_over(encounter)
	_set_stage()
	panel.refresh_bars()
	match state.phase:
		EncounterState.READY:
			stage.look(0.0)
			panel.show_ready()
		EncounterState.WORK:
			stage.hang(state.progress)
			stage.look(panel.share_taken())
			pause()
		EncounterState.DONE:
			stage.pose(state.outcome, stage.length(state.outcome))
			show_result()


func _set_stage() -> void:
	if stage:
		stage.queue_free()
	stage = _make_stage()
	add_child(stage)
	stage.set_up(state.problem)
	stage.camera.make_current()
	panel.labels.camera = stage.camera


func _on_key(event: InputEvent) -> void:
	if event.is_action_pressed("menu") or event.is_action_pressed("ui_cancel"):
		if state.phase == EncounterState.READY:
			leave()
		elif state.phase == EncounterState.DONE:
			if not state.is_right() and not _solution_seen and not is_trial:
				show_solution()
			else:
				leave()
		elif state.paused:
			resume()
		else:
			pause()


#region What the player does
func begin() -> void:
	state.begin()
	_play_start()


func pause() -> void:
	keep_draft()
	state.paused = true
	panel.show_pause()
	panel.labels.marks = []


func resume() -> void:
	state.paused = false
	_show_work()


func leave() -> void:
	if busy:
		return
	if state.phase == EncounterState.WORK:
		keep_draft()
	over.emit()


func again() -> void:
	var next := _next_state()
	next.set_timer(state.timer_on, state.minutes)
	state = next
	_solution_seen = false
	_set_stage()
	panel.refresh_bars()
	begin()
#endregion


func _show_work() -> void:
	panel.show_work()
	stage.hang(state.progress)
	stage.look(panel.share_taken())
	_mark_facts()


func _mark_facts() -> void:
	panel.labels.marks = _marks()


func _process(delta: float) -> void:
	if state == null or busy or state.phase != EncounterState.WORK:
		return
	var arrived := state.advance(delta)
	stage.hang(state.progress)
	if not state.paused:
		_sway += delta
		stage.look(panel.share_taken(), _sway)
	if arrived:
		keep_draft()
		play_out()


#region Scenes that play
## How it begins, at real speed. From then on it hangs, slowed down.
func _play_start() -> void:
	_start_scene()
	await _over(stage.start_length(), stage.pose_start)
	if not is_inside_tree():
		return
	busy = false
	_show_work()


## At real speed again: what the answer leads to.
func play_out() -> void:
	if not is_trial and save_action.is_valid() and state.outcome.harm > 0: # so quitting never brings it back
		save_action.call()
	_start_scene()
	stage.starts_from(state.progress)
	var seconds := stage.length(state.outcome)
	await _over(seconds, func(k):
		stage.pose(state.outcome, k * seconds)
		stage.follow(state.outcome, k * seconds))
	if not is_inside_tree():
		return
	busy = false
	show_result()


func show_result() -> void:
	panel.refresh_bars()
	stage.look(panel.share_taken())
	var coin_text : String = pay.call() if pay.is_valid() else ""
	var buttons := []
	if is_trial:
		buttons = [["Another", again], ["Back", leave]]
	if not state.is_right():
		buttons.push_front(["See how it goes", show_solution])
	elif not is_trial:
		buttons = [["Go on", leave]]
	panel.show_result(coin_text, buttons)
	panel.labels.marks = stage.marks_after(state.outcome)


func show_solution() -> void:
	_solution_seen = true
	panel.labels.marks = []
	var part := _solution()
	if state.can_rewind():
		panel.show_solution("How it goes", [part], _rewind_note(), [["Rewind", rewind], ["Move on", show_result if is_trial else leave]])
	else:
		panel.show_solution("How it goes", [part], "That was as much as you could take. It can't be run back from here.", [["Move on", show_result if is_trial else leave]])


## Runs the scene back to the start of the same one. Health stays as it is.
func rewind() -> void:
	if busy or not state.can_rewind():
		return
	_start_scene()
	stage.look(0.0)
	var film := _start_film()
	var seconds := stage.length(state.outcome)
	await _over(minf(seconds * 0.6, 3.2), func(k):
		stage.pose(state.outcome, seconds * (1.0 - k))
		stage.follow(state.outcome, seconds * (1.0 - k)))
	if not is_inside_tree():
		return
	film.stop()
	busy = false
	_solution_seen = false
	state.rewind()
	stage.set_up(state.problem)
	_show_work()
#endregion
