class_name EncounterStage
extends Node3D
## What every stage needs: a plain floor with a figure standing on it, a camera that finds its place beside the panel,
## bits that fly off and come together again, and simple shapes to build the rest from. One unit is a metre.

var hero : Figure
var grid : MeshInstance3D
var camera : Camera3D
var _rng := RandomNumberGenerator.new()


## A floor, the player's own figure and a camera. What stands on it is up to each stage.
func _build_room() -> void:
	_rng.seed = 3
	_build_floor()
	hero = Figure.make()
	add_child(hero)
	camera = Camera3D.new()
	camera.fov = 38.0
	camera.far = 300.0
	camera.environment = _air()
	add_child(camera)


#region Effects
## Bits fly off and fall.
func burst(where: Vector3, color: Color, fiery: bool = false) -> void:
	for i in 14:
		var bit := _shape(_rock(_rng.randf_range(0.12, 0.3)), color, where)
		var way := Vector3(_rng.randf_range(-3, 3), _rng.randf_range(1, 5), _rng.randf_range(-2, 2))
		var tween := bit.create_tween()
		tween.tween_method(func(t: float): bit.position = where + way * t + Vector3(0, -4.9 * t * t, 0), 0.0, 1.1, 1.1)
		tween.tween_callback(bit.queue_free)
	if not fiery:
		return
	var fire := _shape(_ball(1.0, 10, 6), Color(1.0, 0.55, 0.15, 0.85), where)
	fire.material_override = _color(Color(1.0, 0.55, 0.15, 0.85), true)
	fire.material_override.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	var light := OmniLight3D.new()
	light.light_color = Color(1.0, 0.6, 0.25)
	light.light_energy = 6.0
	light.omni_range = 14.0
	fire.add_child(light)
	var grow := fire.create_tween().set_parallel()
	grow.tween_property(fire, "scale", Vector3.ONE * 3.2, 0.7).from(Vector3.ONE * 0.4).set_ease(Tween.EASE_OUT)
	grow.tween_property(fire.material_override, "albedo_color:a", 0.0, 0.9)
	grow.tween_property(light, "light_energy", 0.0, 0.9)
	grow.chain().tween_callback(fire.queue_free)


## The same bits coming together again.
func gather(where: Vector3, color: Color, seconds: float) -> void:
	for i in 14:
		var bit := _shape(_rock(_rng.randf_range(0.12, 0.3)), color, where)
		var way := Vector3(_rng.randf_range(-3, 3), _rng.randf_range(1, 5), _rng.randf_range(-2, 2))
		var tween := bit.create_tween()
		tween.tween_method(func(t: float): bit.position = where + way * t + Vector3(0, -4.9 * t * t, 0), 1.0, 0.0, seconds)
		tween.tween_callback(bit.queue_free)
#endregion


#region Camera
## Where the camera must stand to show this part of the scene (x and height) beside a panel that covers
## "covered" of the screen's width.
func framing(area: Rect2, covered: float) -> Vector3:
	var screen := get_viewport().get_visible_rect().size
	var free := 1.0 - covered
	var tall := maxf(area.size.y / 0.74, area.size.x / (free * 0.86) * screen.y / screen.x)
	var wide := tall * screen.x / screen.y
	var middle := area.get_center()
	return Vector3(middle.x - covered / 2.0 * wide, area.position.y + tall * 0.38, tall / 2.0 / tan(deg_to_rad(camera.fov / 2.0)))


func look_from(spot: Vector3) -> void:
	camera.position = spot
	camera.rotation = Vector3.ZERO
#endregion


#region Making things
func _air() -> Environment:
	var air := Environment.new()
	air.background_mode = Environment.BG_COLOR
	air.background_color = Color("aeb9c6")
	air.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	air.ambient_light_color = Color("dfe6ef")
	air.ambient_light_energy = 0.55
	return air


## A grid with a line each metre, so that distances can be judged.
func _build_floor() -> void:
	_shape(_plane(Vector2(300, 300)), Color("8793a1"), Vector3.ZERO)
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_LINES)
	for i in range(-30, 31):
		for ends in [[Vector3(i, 0, -30), Vector3(i, 0, 30)], [Vector3(-30, 0, i), Vector3(30, 0, i)]]:
			for end in ends:
				st.add_vertex(end)
	grid = _shape(st.commit(), Color("a3aebb"), Vector3(0, 0.012, 0))
	grid.material_override.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED


## A model from game/art: "props/desk" or "made/bed". It stands on the middle of its base and its front looks at +Z.
func prop(called: String, spot: Vector3, turn: float = 0.0, size: float = 1.0, parent: Node3D = self) -> Node3D:
	var made : Node3D = load("res://game/art/%s.glb" % called).instantiate()
	made.position = spot
	made.rotation_degrees.y = turn
	made.scale = Vector3.ONE * size
	parent.add_child(made)
	return made


func _shape(mesh: Mesh, color: Color, spot: Vector3, parent: Node3D = self) -> MeshInstance3D:
	var made := MeshInstance3D.new()
	made.mesh = mesh
	made.material_override = _color(color)
	made.position = spot
	parent.add_child(made)
	return made


func _color(color: Color, glows: bool = false) -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.roughness = 0.95
	if glows:
		material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	return material


func _clear(node: Variant) -> void:
	if is_instance_valid(node):
		node.queue_free()


func _plane(size: Vector2) -> PlaneMesh:
	var mesh := PlaneMesh.new()
	mesh.size = size
	return mesh


func _box(size: Vector3) -> BoxMesh:
	var mesh := BoxMesh.new()
	mesh.size = size
	return mesh


func _ball(radius: float, around: int, rings: int) -> SphereMesh:
	var mesh := SphereMesh.new()
	mesh.radius = radius
	mesh.height = radius * 2.0
	mesh.radial_segments = around
	mesh.rings = rings
	return mesh


func _cylinder(top: float, bottom: float, height: float, around: int) -> CylinderMesh:
	var mesh := CylinderMesh.new()
	mesh.top_radius = top
	mesh.bottom_radius = bottom
	mesh.height = height
	mesh.radial_segments = around
	mesh.rings = 1
	return mesh


## A ball with dents and flat faces.
func _rock(radius: float) -> ArrayMesh:
	var arrays := _ball(radius, 8, 5).get_mesh_arrays()
	var points : PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	st.set_smooth_group(-1)
	for index in arrays[Mesh.ARRAY_INDEX]:
		var point := points[index]
		var dent := 1.0 + 0.16 * sin(point.x / radius * 5.0 + 1.0) * cos(point.y / radius * 4.0 + point.z / radius * 3.0)
		st.add_vertex(point * dent)
	st.generate_normals()
	return st.commit()
#endregion
