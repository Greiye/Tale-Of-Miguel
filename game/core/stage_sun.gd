class_name StageSun
extends DirectionalLight3D
## The one light with shadows that every scene of plain shapes has.


func _init() -> void:
	rotation_degrees = Vector3(-52, 34, 0)
	# The browser's renderer adds a light with shadows on top of colours that are already encoded, which washes them out.
	light_energy = 0.12 if RenderingServer.get_current_rendering_method() == "gl_compatibility" else 0.85
	shadow_enabled = true
	shadow_opacity = 0.6
	directional_shadow_max_distance = 60.0
	if Browser.here():
		directional_shadow_mode = DirectionalLight3D.SHADOW_ORTHOGONAL
