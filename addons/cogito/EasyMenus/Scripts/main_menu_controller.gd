class_name CogitoMainMenuController
extends Control
signal start_game_pressed

@export var first_focus_button: Button
@export var credits_packed_scene : PackedScene
@onready var v_box_container_title: VBoxContainer = %VBoxContainerTitle
@onready var game_menu: MarginContainer = $ContentMain/GameMenu
@onready var options_tab_menu: OptionsTabMenu = $ContentMain/OptionsTabMenu
@onready var options_button: CogitoUiButton = $ContentMain/GameMenu/VBoxContainer/MarginContainer4/OptionsButton
@onready var save_load_menu: Control = $ContentMain/SaveLoadMenu

var sub_menu : Node
var is_sub_menu_open : bool = false
var previously_focused_button : Button = null

## A page for each course in res://game/courses, by its id.
var course_pages : Dictionary = {}
## The course whose page is open, or null while the list of courses is.
var course : Course
var _title : Label
var _under : Label
var _first_title : String
var _first_under : String

#region UI AUDIO
@export var sound_hover : AudioStream
@export var sound_click : AudioStream
var playback : AudioStreamPlaybackPolyphonic


func _enter_tree() -> void:
	_put_on_gothic()
	# Create an audio player
	var player = AudioStreamPlayer.new()
	add_child(player)

	# Create a polyphonic stream so we can play sounds directly from it
	var stream = AudioStreamPolyphonic.new()
	stream.polyphony = 32
	player.stream = stream
	player.play()
	# Get the polyphonic playback stream to play sounds
	playback = player.get_stream_playback()

	get_tree().node_added.connect(_on_node_added)


func _on_node_added(node:Node) -> void:
	if node is Button and not node.pressed.is_connected(_play_pressed): # one that moved to another column is added again
		# If the added node is a button we connect to its mouse_entered and pressed signals
		# and play a sound
		node.mouse_entered.connect(_play_hover)
		node.pressed.connect(_play_pressed)


func _play_hover() -> void:
	playback.play_stream(sound_hover, 0, 0, 1)


func _play_pressed() -> void:
	playback.play_stream(sound_click, 0, 0, 1)
#endregion


## The dark look of this folder: res://game/gothic. Has to be there before the buttons read their theme.
func _put_on_gothic() -> void:
	if theme == Gothic.menu_theme():
		return
	theme = Gothic.menu_theme()
	var sky := GothicSky.new()
	add_child(sky)
	move_child(sky, 0)
	var content : VBoxContainer = $ContentMain
	content.offset_left = -400
	content.offset_right = 400
	resized.connect(_fit_content)
	_fit_content.call_deferred()
	for piece in find_children("*", "Control", true, false):
		if piece.theme:
			piece.theme = null # they had the old one
	var tabs : TabContainer = find_children("TabContainer", "TabContainer", true, false)[0]
	tabs.remove_theme_font_override("font")
	tabs.custom_minimum_size = Vector2(760, 640)
	for scroll : ScrollContainer in tabs.find_children("ScrollContainer", "", true, false):
		scroll.custom_minimum_size.x = 580
	($ContentMain/SaveLoadMenu as Control).theme = Gothic.slot_theme()
	($ContentMain/SaveLoadMenu/ScrollContainer as Control).custom_minimum_size.y = 640
	var title : Label = find_child("TitleLabel")
	var row := Gothic.heading(title.text, 62)
	title.get_parent().add_child(row)
	title.get_parent().move_child(row, 0)
	title.hide()
	var under : Label = find_child("SubTitleLabel")
	under.add_theme_font_size_override("font_size", 24)
	under.add_theme_color_override("font_color", Gothic.SOFT)
	var list : VBoxContainer = $ContentMain/GameMenu/VBoxContainer
	list.add_theme_constant_override("separation", 1)
	_title = row.get_child(1)
	_under = under
	_first_title = _title.text
	_first_under = under.text
	_add_courses(list)
	_add_language(list)
	for button : Button in $ContentMain/GameMenu.find_children("*", "Button", true, false):
		button.text = button.text.strip_edges()
		var on_page : bool = course_pages.values().any(func(page): return page.is_ancestor_of(button)) and button.name != "Back"
		button.custom_minimum_size = Vector2(300, 36) if on_page else Vector2(660, 52)
		button.add_theme_font_size_override("font_size", 21 if on_page else 27)
		Gothic.dress(button, button.get_meta("role", Gothic.LEAVE if button.name == "QuitButton" else Gothic.ORDINARY))
	for button : Button in find_children("ApplyChanges", "Button", true, false):
		Gothic.dress(button, Gothic.GO)


## One press to the other language, named in that language. The options have the same choice.
func _add_language(list: VBoxContainer) -> void:
	var choice : OptionButton = find_child("LanguageOptionButton")
	var button := _menu_button("LanguageButton", "", Gothic.ORDINARY, func():
		choice.set_language_by_code("en" if TranslationServer.get_locale().begins_with("es") else "es"))
	button.auto_translate_mode = Node.AUTO_TRANSLATE_MODE_DISABLED
	list.add_child(button)
	for row in list.get_children(): # above the options
		if row.name == "OptionsButton" or row.find_child("OptionsButton"):
			list.move_child(button, row.get_index())
			break
	_name_language()


func _notification(what: int) -> void:
	if what == NOTIFICATION_TRANSLATION_CHANGED and is_node_ready():
		_name_language()


func _name_language() -> void:
	var button : Button = find_child("LanguageButton", true, false)
	if button:
		button.text = "English" if TranslationServer.get_locale().begins_with("es") else "Español"


#region Courses
## A button for every course at the top of the list, and a page with what each has to play.
func _add_courses(list: VBoxContainer) -> void:
	var all := Course.all()
	for i in all.size():
		var one := all[i]
		var button := _menu_button(one.id, one.heading(), Gothic.MAIN, open_course.bind(one.id))
		list.add_child(button)
		list.move_child(button, i * 2)
		var line := _line("%s: %s" % [one.title, one.says] if not one.title in one.heading() else one.says)
		list.add_child(line)
		list.move_child(line, i * 2 + 1)
		var page := CoursePage.new()
		page.name = "Course_" + one.id
		page.set_up(one, func(entry): return _menu_button(entry.name, entry.title, Gothic.MAIN if entry.get("main", false) else Gothic.ORDINARY, _play.bind(entry, one)),
				_menu_button("Back", "All courses", Gothic.LEAVE, close_course))
		page.hide()
		list.get_parent().add_child(page)
		course_pages[one.id] = page
	list.add_theme_constant_override("separation", 5)


func _line(text: String) -> Label:
	var made := Gothic.label(text, 20, Gothic.SOFT)
	made.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	made.custom_minimum_size = Vector2(780, 38)
	return made


func _menu_button(called: String, text: String, role: String, action: Callable) -> Button:
	var button := CogitoUiButton.new()
	button.name = called
	button.text = text
	button.set_meta("role", role)
	button.pressed.connect(action)
	return button


func open_course(id: String) -> void:
	for one in Course.all():
		if one.id == id:
			course = one
	Course.last_open = id
	$ContentMain/GameMenu/VBoxContainer.hide()
	_title.text = course.heading()
	var reviews := Reviews.line(course)
	_under.text = (course.title + ": " if not course.title in course.heading() else "") + course.says + ("\n" + reviews if reviews else "")
	for button : Button in course_pages[id].buttons:
		if button.name == "Continue":
			button.disabled = not CogitoSceneManager.get_last_saved_slot()
	course_pages[id].show()
	_fit_content()
	_focus_course()


func close_course() -> void:
	if course == null:
		return
	var id := course.id
	course = null
	Course.last_open = ""
	course_pages[id].hide()
	_title.text = _first_title
	_title.add_theme_font_size_override("font_size", 62)
	_under.text = _first_under
	$ContentMain/GameMenu/VBoxContainer.show()
	_fit_content()
	$ContentMain/GameMenu/VBoxContainer.get_node(id).grab_focus()


## The first thing on the open page that can be pressed.
func _focus_course() -> void:
	for button : Button in course_pages[course.id].buttons:
		if not button.disabled:
			button.grab_focus.call_deferred()
			return


## Plays an entry by the name of its button.
func play(called: String) -> void:
	for one in Course.all():
		for entry in one.entries:
			if entry.name == called:
				Course.last_open = one.id
				_play(entry, one)
				return


func _play(entry: Dictionary, whose: Course) -> void:
	match entry.get("does", ""):
		"continue": _on_main_menu_continue_pressed()
		"new_game": start_new_game()
		"load": open_save_load_menu()
		"book": add_child(Spellbook.of(whose))
		_:
			if entry.opens.ends_with(".gd"):
				add_child(load(entry.opens).new())
			else:
				Course.asked = entry.get("kind", "")
				get_tree().change_scene_to_file(entry.opens)
#endregion


## In a window smaller than the one it was drawn for, the whole menu shrinks, so nothing is ever out of reach.
func _fit_content() -> void:
	var content : VBoxContainer = $ContentMain
	var share := minf(1.0, minf(size.x / 880.0, size.y / 1010.0))
	var half := 400.0
	if course and size.x > 0.0: # a course's page takes the room there is, in columns
		var long := _title.get_theme_font("font").get_string_size(_title.text, HORIZONTAL_ALIGNMENT_LEFT, -1, 40).x
		_title.add_theme_font_size_override("font_size", floori(40.0 * minf(1.0, (size.x / share - 260.0) / long)))
		half = maxf(half, course_pages[course.id].fit(size / share) / 2.0)
	content.offset_left = -half
	content.offset_right = half
	content.pivot_offset = Vector2(half, 0)
	content.scale = Vector2.ONE * share


func _ready():
	if Course.last_open in course_pages:
		open_course(Course.last_open)
	else:
		$ContentMain/GameMenu/VBoxContainer.get_child(0).grab_focus()


func quit():
	get_tree().quit()


func _input(event):
	if (event.is_action_pressed("ui_cancel") or event.is_action_pressed("menu")) and !game_menu.visible:
		accept_event()
		if is_sub_menu_open:
			return
		
		options_tab_menu.hide()
		CogitoGameConfig.load_options()
		v_box_container_title.show()
		CogitoSceneManager.previous_menu_button_pressed = ""
		save_load_menu.hide()
		game_menu.show()
		if course:
			open_course(course.id) # a saved game may have been deleted
		else:
			options_button.grab_focus.call_deferred()
	elif (event.is_action_pressed("ui_cancel") or event.is_action_pressed("menu")) and course:
		accept_event()
		close_course()


func open_options_menu():
	options_tab_menu.show()
	
	var current_tab: int = options_tab_menu.tab_container.current_tab
	if current_tab != options_tab_menu.tab_container.tab_index_of_bindings:
		options_tab_menu.tab_container.nodes_to_focus[current_tab].grab_focus.call_deferred()
	else:
		var temp_button = options_tab_menu.tab_container.find_input_bind_focus_node()
		if temp_button:
			CogitoGlobals.debug_log(true, "main_menu_controller.gd", "Grabbing focus on " + str(temp_button) + " with action " + temp_button.action)
			temp_button.grab_focus.call_deferred()
	
	game_menu.hide()


func _open_sub_menu(credits_scene : PackedScene) -> Node:
	# Store button the focus was on before submenu.
	previously_focused_button = get_viewport().gui_get_focus_owner() 
	
	is_sub_menu_open = true
	sub_menu = credits_scene.instantiate()
	if sub_menu is Control:
		sub_menu.theme = Gothic.menu_theme()
	add_child(sub_menu)
	v_box_container_title.hide()
	game_menu.hide()
	
	if sub_menu and sub_menu.has_signal("closed"):
		sub_menu.closed.connect(_close_sub_menu)
	
	sub_menu.hidden.connect(_close_sub_menu, CONNECT_ONE_SHOT)
	sub_menu.tree_exiting.connect(_close_sub_menu, CONNECT_ONE_SHOT)
	return sub_menu


func _close_sub_menu() -> void:
	is_sub_menu_open = false
	if sub_menu == null:
		return
	sub_menu.queue_free()
	sub_menu = null
	await get_tree().create_timer(0.25).timeout
	v_box_container_title.show()
	game_menu.show()
	# When using gamepad, set focus back to previously focused button:
	if InputHelper.device_index != -1:
		if previously_focused_button : previously_focused_button.grab_focus()


func _on_start_game_button_pressed():
	emit_signal("start_game_pressed")


func _on_credits_button_pressed() -> void:
	_open_sub_menu(credits_packed_scene)


func start_new_game():
	if CogitoGlobals.cogito_settings.new_game_start_scene:
		CogitoSceneManager.is_loaded_from_start_new_game = true
		CogitoSceneManager.is_starting_new_game = true
		var path_to_scene = CogitoGlobals.cogito_settings.new_game_start_scene.resource_path
		CogitoSceneManager.load_next_scene(path_to_scene, "", "temp", CogitoSceneManager.CogitoSceneLoadMode.RESET) #Load_mode 2 means there's no attempt to load a state.
		#Setting new game world state:
		CogitoSceneManager._current_world_dict = CogitoGlobals.cogito_settings.new_game_world_state.get_world_dict()
	#if start_game_scene: 
		#CogitoSceneManager.load_next_scene(start_game_scene, "", "temp", CogitoSceneManager.CogitoSceneLoadMode.RESET) #Load_mode 2 means there's no attempt to load a state.
	else:
		print("ISSUE: No start game scene set.")


func open_save_load_menu() -> void:
	save_load_menu.initialize()
	save_load_menu.show()
	save_load_menu.focus_slot_on_load()
	game_menu.hide()


func _on_main_menu_continue_pressed() -> void:
	var last_saved_slot: String = CogitoSceneManager.get_last_saved_slot()
	GameSaver.when_fine(last_saved_slot, _continue_in.bind(last_saved_slot))


func _continue_in(last_saved_slot: String) -> void:
	CogitoSceneManager.switch_active_slot_to(last_saved_slot)
	CogitoSceneManager._current_scene_name = get_tree().get_current_scene().get_name()
	CogitoSceneManager._current_scene_path = get_tree().current_scene.scene_file_path
	CogitoSceneManager.delete_temp_saves()
	CogitoSceneManager.copy_slot_saves_to_temp(last_saved_slot)
	CogitoSceneManager._active_slot = last_saved_slot
