class_name GameSaver
## Saved games, for every course that is played in a world of its own. The files are COGITO's, one folder for each slot. This keeps
## them safe: it knows a damaged one without opening it, keeps a copy of what it writes over, and reads back what it wrote.
##
## Opening a file that was cut off can hang Godot for good, so nothing may load a save that look() doesn't call FINE.

enum { FINE, MISSING, DAMAGED }

## Beside the saves, one folder for each slot with the save before the last one, and "<slot>-damaged-<time>" for damaged ones.
const COPIES := "user://save_copies/"
const MARK := "RSRC" ## how Godot begins and ends such a file
const NOT_SAVED := "The game couldn't be saved. The save from before is still there."


#region Looking
static func folder(slot: String) -> String:
	return CogitoSceneManager.cogito_state_dir + slot + "/"


## Whether a file is there from beginning to end.
static func is_whole(path: String) -> bool:
	var file := FileAccess.open(path, FileAccess.READ)
	if file == null or file.get_length() < MARK.length() * 2:
		return false
	var begins := file.get_buffer(MARK.length()).get_string_from_ascii()
	file.seek_end(-MARK.length())
	return begins == MARK and file.get_buffer(MARK.length()).get_string_from_ascii() == MARK


static func look(slot: String) -> int:
	return _look_in(folder(slot))


static func _look_in(dir: String) -> int:
	if DirAccess.get_files_at(dir).is_empty() if DirAccess.dir_exists_absolute(dir) else true:
		return MISSING
	var player := _open(dir + CogitoSceneManager.cogito_player_state_prefix + ".res") as CogitoPlayerState
	if player == null:
		return DAMAGED
	var world := _open(dir + CogitoSceneManager.cogito_scene_state_prefix + player.player_current_scene + ".res") as CogitoSceneState
	return FINE if world != null and world.saved_states.all(func(one): return one is Dictionary and one.has("node_path")) else DAMAGED


## Null when it isn't there or not whole.
static func _open(path: String) -> Resource:
	return ResourceLoader.load(path, "", ResourceLoader.CACHE_MODE_IGNORE) if is_whole(path) else null
#endregion


#region Writing
## A name for a new game, so that its slot is never taken by another.
static func new_id() -> String:
	return "%x%x" % [int(Time.get_unix_time_from_system()), randi()]


## The slot this game saves in: its own, or else the first empty one. A damaged slot belongs to nobody.
static func slot_for(own: String, game_id: String) -> String:
	if own != "" and _is_free_or_ours(own, game_id):
		return own
	var number := 1
	while not _is_free_or_ours(str(number), game_id):
		number += 1
	return str(number)


static func _is_free_or_ours(slot: String, game_id: String) -> bool:
	if not DirAccess.dir_exists_absolute(folder(slot)):
		return not CogitoSceneManager.is_saved_slot_exist(slot)
	var name : String = CogitoSceneManager.get_tree().current_scene.name
	var world := _open(folder(slot) + CogitoSceneManager.cogito_scene_state_prefix + name + ".res") as CogitoSceneState
	return world != null and world.saved_states.any(func(one): return one.get("game_id", "") == game_id)


## Saves the player and the scene around them. False when that didn't work. Then the slot is as it was.
static func write(player: Node, slot: String) -> bool:
	var csm := CogitoSceneManager
	var before := look(slot)
	mend_list()
	csm.is_loaded_from_start_new_game = false
	csm._current_scene_name = csm.get_tree().current_scene.name
	csm._current_scene_path = csm.get_tree().current_scene.scene_file_path
	csm.save_player_state(player, slot)
	csm.save_scene_state(csm._current_scene_name, "temp")
	if look("temp") != FINE:
		return false
	var kept := COPIES + slot + "/"
	if before == DAMAGED:
		kept = _aside(slot)
	if before != MISSING and not _copy(folder(slot), kept):
		return false
	if before == MISSING and DirAccess.dir_exists_absolute(kept): # of a game that was deleted
		DirAccess.rename_absolute(kept.trim_suffix("/"), COPIES + "%s-deleted-%d" % [slot, int(Time.get_unix_time_from_system())])
	if not csm.copy_temp_saves_to_slot(slot) or look(slot) != FINE or not _is_same("temp", slot):
		if before != MISSING:
			_copy(kept, folder(slot))
		return false
	csm._active_slot = slot
	csm.save_last_saved_slot(slot)
	return true


static func _aside(slot: String) -> String:
	var name := COPIES + "%s-damaged-%d" % [slot, int(Time.get_unix_time_from_system())]
	while DirAccess.dir_exists_absolute(name):
		name += "b"
	return name + "/"


static func _copy(from: String, to: String) -> bool:
	DirAccess.make_dir_recursive_absolute(to)
	return Array(DirAccess.get_files_at(from)).all(func(file):
		return DirAccess.copy_absolute(from + file, to + file) == OK and FileAccess.get_md5(from + file) == FileAccess.get_md5(to + file))


static func _is_same(one: String, other: String) -> bool:
	return Array(DirAccess.get_files_at(folder(one))).all(func(file): return FileAccess.get_md5(folder(one) + file) == FileAccess.get_md5(folder(other) + file))


## The list of slots, in the order they were saved. When it's gone or can't be read, it's made again from the saves.
static func mend_list() -> void:
	var path : String = CogitoSceneManager.saves_data_file_path
	var list := ConfigFile.new()
	if FileAccess.file_exists(path):
		if list.load(path) == OK and list.has_section_key("save", "slots") and list.get_value("save", "slots") is Array:
			return
		DirAccess.make_dir_recursive_absolute(COPIES)
		DirAccess.copy_absolute(path, COPIES + "list-damaged-%d.data" % int(Time.get_unix_time_from_system()))
	var player_file : String = CogitoSceneManager.cogito_player_state_prefix + ".res"
	var slots := Array(DirAccess.get_directories_at(CogitoSceneManager.cogito_state_dir)).filter(func(slot): return slot.is_valid_int())
	slots.sort_custom(func(a, b): return FileAccess.get_modified_time(folder(a) + player_file) < FileAccess.get_modified_time(folder(b) + player_file))
	if slots or FileAccess.file_exists(path):
		list = ConfigFile.new()
		list.set_value("save", "slots", slots)
		list.save(path)
#endregion


#region Opening
## Goes on when the save in this slot can be opened. Otherwise the player is told, and may go on with the copy from before.
static func when_fine(slot: String, go_on: Callable) -> void:
	var found := look(slot)
	if found == FINE:
		go_on.call()
	elif found == MISSING:
		tell("There is no saved game here any more.")
	elif _look_in(COPIES + slot + "/") != FINE:
		tell("This saved game is damaged and can't be opened. Nothing was changed.")
	else:
		var time := FileAccess.get_modified_time(COPIES + slot + "/" + CogitoSceneManager.cogito_player_state_prefix + ".res")
		var written := Time.get_datetime_string_from_unix_time(time + Time.get_time_zone_from_system().bias * 60, true)
		tell("This saved game is damaged and can't be opened. There is a copy from just before it, written %s.\n\nGo on with the copy? The damaged one is kept too." % written,
				func():
					if use_copy(slot):
						go_on.call()
					else:
						tell("The copy couldn't be opened either. Nothing was changed."))


## Puts the copy in the slot, and what was there aside.
static func use_copy(slot: String) -> bool:
	return _copy(folder(slot), _aside(slot)) and _copy(COPIES + slot + "/", folder(slot)) and look(slot) == FINE


static func tell(text: String, on_yes: Callable = Callable()) -> void:
	var message : AcceptDialog = ConfirmationDialog.new() if on_yes.is_valid() else AcceptDialog.new()
	message.name = "SaveMessage"
	message.title = "Saved game"
	message.theme = Gothic.theme()
	message.dialog_text = text
	message.dialog_autowrap = true
	message.min_size = Vector2i(640, 200)
	message.process_mode = Node.PROCESS_MODE_ALWAYS
	if on_yes.is_valid():
		message.ok_button_text = "Go on with the copy"
		(message as ConfirmationDialog).cancel_button_text = "Not now"
	message.confirmed.connect(func():
		message.queue_free()
		if on_yes.is_valid():
			on_yes.call())
	message.canceled.connect(message.queue_free)
	CogitoSceneManager.get_tree().root.add_child(message)
	message.popup_centered()
#endregion
