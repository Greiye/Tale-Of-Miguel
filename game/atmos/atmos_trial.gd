extends Node3D
## Opens the encounter that was picked on the course's page. Health isn't carried over, but every first answer counts for the reviews.

var scene : AtmosScene


func _ready() -> void:
	if Course.last_open == "":
		Course.last_open = "atmos"
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-52, 34, 0)
	# The browser's renderer adds a light with shadows on top of colours that are already encoded, which washes them out.
	sun.light_energy = 0.12 if RenderingServer.get_current_rendering_method() == "gl_compatibility" else 0.85
	sun.shadow_enabled = true
	sun.shadow_opacity = 0.6
	sun.directional_shadow_max_distance = 60.0
	if Browser.here():
		sun.directional_shadow_mode = DirectionalLight3D.SHADOW_ORTHOGONAL
	add_child(sun)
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
