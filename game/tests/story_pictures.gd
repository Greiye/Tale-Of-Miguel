extends Node
## Takes a picture of every set of the story, with somebody speaking, and one with answers.
## Run in a window: godot --path . --resolution 1600x900 res://game/tests/story_pictures.tscn -- <folder>

func _ready() -> void:
	var folder := OS.get_cmdline_user_args()[0]
	add_child(StageSun.new())
	var box := StoryBox.new()
	add_child(box)
	for each in [["kitchen", "Elena", "Shoes. Your father's asleep.", []], ["site", "Beto", "Mine pays Friday.", []], ["studio", "Okafor", "The room is free from two to five in the morning, because nobody wants it from two to five in the morning. You can have that.", []],
			["house", "Beto", "And tomorrow she'll come home, and I'll have made the eggs. I'm here, primo. When was the last time you saw your sister awake?", ["\"I'm doing this for her.\"", "\"Don't you want out of here?\"", "Say nothing."]], ["hospital", "Beto", "Primo. They have a bed here just for me. Nobody's getting up out of it.", []], ["table", "", "Outside it's getting light. Everyone in the kitchen has somewhere to be.", []]]:
		var stage := StoryStage.new()
		add_child(stage)
		stage.set_up(each[0])
		stage.camera.make_current()
		box.labels.camera = stage.camera
		stage.speaks(each[1])
		var said := func(text): return TranslationServer.translate(text, "dialogue")
		box.say(each[1], said.call(each[2]), each[3].map(said))
		box.finish_typing()
		box.labels.marks = stage.marks()
		for i in 5:
			await get_tree().process_frame
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_png("%s/story_%s.png" % [folder, each[0]])
		box.labels.camera = null
		stage.free()
	get_tree().quit()
