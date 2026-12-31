extends Node
## Looks after what is different in a browser: a first click for sound, getting the mouse back after Esc, pausing while the
## player looks at another tab, and buttons that make no sense there. On the desktop it removes itself.

const WAIT := 0.35 ## seconds without the mouse before anything is done about it
const SETTLED := 0.5 ## seconds with the mouse before losing it means that the player pressed Esc
const LET_GO := 0.1 ## seconds with the mouse although a page or menu needs the pointer
const BAG_KEY := KEY_I ## besides Tab, which moves on to the browser's own buttons if the game isn't in focus
const USELESS := ["QuitButton", "VBoxContainer_Resolution", "HBoxContainer_VSyncMode"]

## The tests put something else here.
var has_mouse : Callable = func() -> bool: return Input.mouse_mode == Input.MOUSE_MODE_CAPTURED

var cover : CanvasLayer
var started : bool = false
var _had_mouse : bool = false
var _with : float = 0.0
var _without : float = 0.0
var _unwanted : float = 0.0
var _away : JavaScriptObject # has to be kept, or the browser's news stops coming
var _we_paused : bool = false


func _ready() -> void:
	if not Browser.here():
		queue_free()
		return
	process_mode = Node.PROCESS_MODE_ALWAYS
	get_tree().node_added.connect(_on_node_added)
	for piece in get_tree().root.find_children("*", "Control", true, false):
		_on_node_added(piece)
	_listen_to_window()
	_get_ready.call_deferred()


func _on_node_added(node: Node) -> void:
	if node is Control and str(node.name) in USELESS:
		node.hide()


## Godot only hears about the canvas, which isn't what has the focus while a number is being typed.
func _listen_to_window() -> void:
	if not OS.has_feature("web"):
		return
	_away = JavaScriptBridge.create_callback(went_away)
	JavaScriptBridge.get_interface("window").addEventListener("blur", _away)
	JavaScriptBridge.get_interface("document").addEventListener("visibilitychange", _away)


## The player clicked on something else or looks at another tab.
func went_away(_details: Array = []) -> void:
	if started and in_game() and not get_tree().paused:
		_show_cover("Paused", "Click to go on")


func _process(delta: float) -> void:
	if not InputMap.action_get_events("inventory").any(func(event): return event is InputEventKey and event.physical_keycode == BAG_KEY):
		var key := InputEventKey.new()
		key.physical_keycode = BAG_KEY
		InputMap.action_add_event("inventory", key)
	if is_instance_valid(cover) and _we_paused and not in_game():
		# The player was on the way to the main menu.
		cover.queue_free()
		cover = null
		get_tree().paused = false
	if not started or is_instance_valid(cover) or not wants_mouse():
		_had_mouse = false
		_with = 0.0
		_without = 0.0
		# Browsers hand the mouse over a moment after it was asked for. When a page has opened by then, it must be let go again.
		_unwanted = _unwanted + delta if has_mouse.call() else 0.0
		if _unwanted > LET_GO:
			_unwanted = 0.0
			Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
		return
	_unwanted = 0.0
	if has_mouse.call():
		# An Esc that closes the pause menu is also the browser's sign to free the mouse again, right after it was given.
		_with += delta
		_had_mouse = _with > SETTLED
		_without = 0.0
		return
	_with = 0.0
	_without += minf(delta, 0.1)
	if _without < WAIT:
		return
	_without = 0.0
	if _had_mouse:
		# Browsers keep the Esc that frees the mouse to themselves. It should still open the pause menu.
		_had_mouse = false
		if get_tree().current_scene.has_method("lost_mouse"):
			get_tree().current_scene.lost_mouse()
			return
		var press := InputEventAction.new()
		press.action = "menu"
		press.pressed = true
		InputRouter.on_input.emit(press)
		if get_tree().paused:
			return
	_show_cover("Ready?", "Click to go on. Esc frees the mouse again.")


## Anywhere but in the menus before a game.
func in_game() -> bool:
	return is_instance_valid(get_tree().current_scene) and not get_tree().current_scene is CogitoMainMenuController \
			and not CogitoSceneManager.is_currently_loading


## True while the player walks around, looking with the mouse.
func wants_mouse() -> bool:
	if in_game() and get_tree().current_scene.has_method("wants_mouse"): # a scene with a player of its own
		return get_tree().current_scene.wants_mouse()
	var player := CogitoSceneManager._current_player_node
	return in_game() and not get_tree().paused and InputHelper.device_index == -1 and is_instance_valid(player) \
			and player.is_inside_tree() and InputRouter.is_input_active(player) and not player.is_movement_paused and not player.is_showing_ui


## On a first visit the browser takes half a minute to prepare the drawing programs. It can do nothing else meanwhile, so
## they go one at a time, with a count to watch. After that the browser remembers them.
func _get_ready() -> void:
	_show_cover("The Tale of Miguel", "Getting ready", "Only the first visit takes this long: up to a minute, depending on your computer.")
	var count : Label = cover.find_children("*", "Label", true, false)[1]
	var warm := WarmUp.new()
	add_child(warm)
	while warm.left() > 0:
		count.text = "Getting ready: %d of %d" % [warm.done + 1, warm.done + warm.left()]
		# Two frames, so that the new count is really on the screen before the browser gets busy.
		await get_tree().process_frame
		await get_tree().process_frame
		warm.step()
	await get_tree().process_frame
	warm.queue_free()
	cover.queue_free()
	cover = null
	_show_start()


func _show_start() -> void:
	var lines := "Your game is kept in this browser, on this computer. A private window forgets it, and so does clearing the browser's data."
	if not OS.is_userfs_persistent() and OS.has_feature("web"):
		lines = "This browser won't let the game keep anything. You can play, but your progress will be gone when you close or reload the page. A normal window instead of a private one usually helps."
	_show_cover("The Tale of Miguel", "Click to start", lines)


func _show_cover(title: String, action: String, more: String = "") -> void:
	if is_instance_valid(cover):
		return
	_we_paused = started
	if _we_paused:
		get_tree().paused = true
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	cover = CanvasLayer.new()
	cover.layer = 120
	add_child(cover)
	var shade := ColorRect.new()
	shade.color = Color(Gothic.NIGHT_LOW, 0.72 if started else 0.94)
	shade.set_anchors_preset(Control.PRESET_FULL_RECT)
	shade.mouse_filter = Control.MOUSE_FILTER_STOP
	shade.gui_input.connect(_on_cover_input)
	cover.add_child(shade)
	var middle := CenterContainer.new()
	middle.theme = Gothic.theme()
	middle.set_anchors_preset(Control.PRESET_FULL_RECT)
	middle.mouse_filter = Control.MOUSE_FILTER_IGNORE
	shade.add_child(middle)
	var page := PanelContainer.new()
	page.add_theme_stylebox_override("panel", GothicBox.window(44, 26, true))
	page.custom_minimum_size.x = minf(800, middle.get_viewport_rect().size.x - 40.0)
	page.mouse_filter = Control.MOUSE_FILTER_IGNORE
	middle.add_child(page)
	var column := VBoxContainer.new()
	column.mouse_filter = Control.MOUSE_FILTER_IGNORE
	page.add_child(column)
	column.add_child(Gothic.heading(title, 48))
	for line in [Gothic.label(action, 34, Gothic.BRIGHT, true), Gothic.label(more, 26, Gothic.SOFT)]:
		if line.text != "":
			line.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			column.add_child(line)


func _on_cover_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		go_on()


## Has to be called while a click is being handled: browsers give sound and the mouse to nothing else.
func go_on() -> void:
	if not is_instance_valid(cover) or is_instance_valid(get_node_or_null("WarmUp")):
		return
	cover.queue_free()
	cover = null
	if _we_paused:
		get_tree().paused = false
	started = true
	if wants_mouse():
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
