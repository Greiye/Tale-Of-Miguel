extends Node
## Takes pictures of the menu and of every encounter at work, played out and solved.
## Run in a window: godot --path . --resolution 1600x900 res://game/tests/atmos_pictures.tscn -- <folder> [kind]

func _ready() -> void:
	_run.call_deferred()


func _run() -> void:
	reparent(get_tree().root)
	get_tree().current_scene = null
	var args := OS.get_cmdline_user_args()
	var folder := args[0]
	Reviews.file = "user://atmos_pictures.cfg"
	if args.size() < 2:
		get_tree().change_scene_to_file("res://addons/cogito/EasyMenus/Scenes/main_menu.tscn")
		await _frames(6)
		await _shoot(folder + "/menu.png")
		get_tree().current_scene.open_course("atmos")
		await _frames(6)
		await _shoot(folder + "/course.png")
		get_tree().quit()
		return
	var kind := args[1]
	Course.last_open = "atmos"
	Course.asked = kind
	get_tree().change_scene_to_file("res://game/atmos/atmos_trial.tscn")
	await _frames(6)
	var scene : AtmosScene = get_tree().current_scene.scene
	await _shoot("%s/%s_1_first.png" % [folder, kind])
	scene.state.problem = AtmosMaker.make(kind, 5)
	scene._set_stage()
	scene.begin()
	scene._skip = true
	await _frames(5)
	scene.state.progress = 0.45
	await _frames(3)
	await _shoot("%s/%s_2_work.png" % [folder, kind])
	var p := scene.state.problem
	scene.set_process(false)
	for right in [true, false]:
		var answer : Variant = (p.right if right else (p.right + 1) % 4) if p.choices else (p.line.answer if right else 0.0 if p.line.answer > 0.0 else 3.0)
		var o := AtmosMaker.outcome(p, answer)
		scene.stage.starts_from(0.45)
		for k in [0.5, 0.75]:
			scene.panel.clear()
			scene.panel.labels.marks = []
			scene.stage.pose(o, scene.stage.length(o) * k)
			scene.stage.look(0.0)
			await _frames(2)
			await _shoot("%s/%s_3_%s_%d.png" % [folder, kind, "right" if right else "wrong", k * 100])
	scene.state.draft = "0"
	scene.state.chosen = (p.right + 1) % 4 if p.choices else -1
	scene.state.settle()
	scene.show_result()
	await _frames(4)
	await _shoot("%s/%s_4_result.png" % [folder, kind])
	scene.show_solution()
	await get_tree().create_timer(1.0).timeout
	await _shoot("%s/%s_5_solution.png" % [folder, kind])
	get_tree().quit()


func _frames(count: int) -> void:
	for i in count:
		await get_tree().process_frame


func _shoot(path: String) -> void:
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png(path)
