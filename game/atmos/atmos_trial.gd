extends Node3D
## Opens the encounter that was picked on the course's page. Health isn't carried over, but every first answer counts for the reviews.

var scene : AtmosScene


func _ready() -> void:
	if Course.last_open == "":
		Course.last_open = "atmos"
	add_child(StageSun.new())
	var kind := Course.take_asked()
	scene = AtmosScene.new()
	scene.is_trial = true
	add_child(scene)
	scene.over.connect(_leave)
	var state := AtmosState.start(kind if kind in AtmosMaker.KINDS else AtmosMaker.KINDS[0], randi())
	state.usual_timer("atmos")
	scene.open(state)


func _leave() -> void:
	scene.state.keep_timer("atmos")
	get_tree().change_scene_to_packed(CogitoGlobals.cogito_settings.main_menu_scene)
