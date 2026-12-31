class_name EncounterScene
extends Node3D
## Shows an encounter and passes on what the player does. This is the part every encounter shares: its panel, its keys,
## and scenes that play forwards or backwards and can be skipped. The rules are in an EncounterState.

var state : EncounterState
var panel : EncounterPanel
## Set by whoever keeps the game. Saves it from the pause page.
var save_action : Callable
## Set by whoever keeps the coin: gives it out and returns a line about it.
var pay : Callable
## On its own from the main menu: nothing is kept, and it can be tried again at once.
var is_trial : bool = false
## A scene is playing. The clock waits, and nothing can be pressed but the key that skips it.
var busy : bool = false
var _skip : bool = false
var _solution_seen : bool = false


func _ready() -> void:
	panel = _make_panel()
	panel.scene = self
	add_child(panel)


func _make_panel() -> EncounterPanel:
	return EncounterPanel.new()


## Takes the keys and the mouse for this encounter.
func _take_over(encounter: EncounterState) -> void:
	state = encounter
	InputRouter.push(on_input)
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE


func _exit_tree() -> void:
	InputRouter.remove(on_input)


func on_input(event: InputEvent) -> void:
	if not busy:
		_on_key(event)
	elif event.is_action_pressed("ui_accept") or event.is_action_pressed("interact") or event.is_action_pressed("menu") \
			or (event is InputEventMouseButton and event.pressed):
		_skip = true


## What the keys do while no scene is playing.
func _on_key(_event: InputEvent) -> void:
	pass


#region What the panel asks for
func begin() -> void:
	pass


func settle() -> void:
	pass


func keep_draft() -> void:
	pass


func pause() -> void:
	pass


func resume() -> void:
	pass


func leave() -> void:
	pass
#endregion


#region Scenes that play
## Calls "each" with 0 to 1 over some seconds. Skipping jumps to 1.
func _over(seconds: float, each: Callable) -> void:
	var passed := 0.0
	while passed < seconds and not _skip:
		each.call(passed / seconds)
		await get_tree().process_frame
		if not is_inside_tree():
			return
		passed += get_process_delta_time()
	each.call(1.0)


func _start_scene() -> void:
	busy = true
	_skip = false
	panel.clear()
	panel.labels.marks = []


func _start_film() -> RewindFilm:
	return RewindFilm.start(self)
#endregion
