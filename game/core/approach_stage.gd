class_name ApproachStage
extends EncounterStage
## What there is to see while something is on its way. While the player works, hang() puts everything where
## the slowed clock says. Afterwards pose() shows any moment of what came of it, so the same scene can run backwards too.

var problem : Dictionary
## Everything that belongs to this one problem.
var set_pieces : Node3D
var _now : float = 0.0
var _before : float = -1.0
var _from : float = 0.0


func set_up(p: Dictionary) -> void:
	problem = p
	_clear(set_pieces)
	set_pieces = Node3D.new()
	add_child(set_pieces)
	_before = -1.0
	_from = 0.0
	hero.play("idle")
	build(p)
	hang(0.0)


## How much of the clock was over when the answer came. The rest of the scene goes on from there.
func starts_from(progress: float) -> void:
	_from = progress


func pose(outcome: Dictionary, seconds: float) -> void:
	_now = seconds
	show_moment(outcome, seconds)
	_before = seconds


## 1 when this moment was just passed, -1 when it was passed on the way back, else 0.
func passed(moment: float) -> int:
	if _before < moment and _now >= moment:
		return 1
	return -1 if _before >= moment and _now < moment else 0


## Somebody falls or flinches at some moment, and gets up again on the way back.
func act_at(who: Figure, animation: String, moment: float) -> void:
	match passed(moment):
		1: who.play(animation)
		-1: who.play_back(animation)


#region Each stage has its own
func build(_p: Dictionary) -> void:
	pass


func hang(_progress: float) -> void:
	pass


func start_length() -> float:
	return 2.0


func pose_start(_share: float) -> void:
	pass


func length(_outcome: Dictionary) -> float:
	return 4.0


func show_moment(_outcome: Dictionary, _seconds: float) -> void:
	pass


## Places that have to be in view.
func in_view() -> Array:
	return []


func pitch() -> float:
	return -0.5


func marks(_chosen: int) -> Array:
	return []


func marks_after(_outcome: Dictionary) -> Array:
	return []
#endregion


#region Camera
## Close to what is happening, at a moment of what came of it. Empty for the wide view.
func close_to(_outcome: Dictionary, _seconds: float) -> Array:
	return []


## How far in the camera has gone by then, from 0 to 1.
func closeness(_outcome: Dictionary, _seconds: float) -> float:
	return 0.0


## The view while the answer plays out: from the wide one in close, and back if there is something to see from there.
func follow(outcome: Dictionary, seconds: float) -> void:
	look(0.0)
	var near := closeness(outcome, seconds)
	if near > 0.0:
		var wide := camera.transform
		see(close_to(outcome, seconds), close_pitch(), 0.0)
		camera.transform = wide.interpolate_with(camera.transform, near)


func close_pitch() -> float:
	return pitch()


## Where the view sits in the height of the screen when there is room to spare: 0.5 is the middle, 1 the bottom.
func sunk() -> float:
	return 0.5


func look(covered: float, sway: float = 0.0) -> void:
	see(in_view(), pitch(), covered)
	camera.position += camera.basis.x * sin(sway * 0.23) * 0.12 + camera.basis.y * sin(sway * 0.17) * 0.07


## Puts the camera as near as it can be with all these places in view, beside a panel that covers part of the width.
func see(places: Array, tilt: float, covered: float) -> void:
	var screen := get_viewport().get_visible_rect().size
	var tall := tan(deg_to_rad(camera.fov / 2.0))
	var wide := tall * screen.x / screen.y
	var way := Basis.from_euler(Vector3(tilt, 0, 0))
	var bounds := [[way.x, wide * (-0.95 + 2.0 * covered), wide * 0.95], [way.y, -tall * 0.92, tall * 0.88]]
	var back := INF
	var ends := []
	for b in bounds:
		var most := -INF
		var least := INF
		for place : Vector3 in places:
			var along := place.dot(b[0])
			var deep := place.dot(-way.z)
			most = maxf(most, along - b[2] * deep)
			least = minf(least, along - b[1] * deep)
		ends.append([most, least])
		back = minf(back, -(most - least) / (b[2] - b[1]))
	var spot := -way.z * back
	for i in 2:
		spot += bounds[i][0] * lerpf(ends[i][0] + bounds[i][2] * back, ends[i][1] + bounds[i][1] * back, sunk() if i else 0.5)
	camera.position = spot
	camera.basis = way
#endregion


#region Making things
## Also works once the comic look has changed the material.
func dye(piece: MeshInstance3D, color: Color) -> void:
	if piece.material_override is ShaderMaterial:
		piece.material_override.set_shader_parameter("color", color)
	else:
		piece.material_override.albedo_color = color


func stick(from: Vector3, to: Vector3, thick: float, color: Color, parent: Node3D = set_pieces) -> MeshInstance3D:
	var made := _shape(_cylinder(thick, thick, from.distance_to(to), 6), color, (from + to) / 2.0, parent)
	made.quaternion = Quaternion(Vector3.UP, (to - from).normalized())
	return made


func sign_text(words: String, spot: Vector3, size: float, parent: Node3D = set_pieces, color: Color = SceneLabels.INK) -> Label3D:
	var made := Label3D.new()
	made.text = words
	made.font = Paper.BOLD
	made.font_size = 64
	made.pixel_size = size / 64.0
	made.modulate = color
	made.outline_modulate = SceneLabels.LINE
	made.outline_size = 18
	made.render_priority = 3 # the ground is drawn late, and would cover the lower half
	made.outline_render_priority = 2
	made.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	made.position = spot
	parent.add_child(made)
	return made


## Flat strips on the ground as one piece: each is [from, to], both (x, z).
func strips(all: Array, width: float, height: float, color: Color, parent: Node3D = set_pieces) -> MeshInstance3D:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	st.set_normal(Vector3.UP)
	for strip in all:
		var from := Vector3(strip[0].x, 0, strip[0].y)
		var to := Vector3(strip[1].x, 0, strip[1].y)
		var side := (to - from).normalized().cross(Vector3.UP) * width / 2.0
		for corner in [from - side, to - side, to + side, from - side, to + side, from + side]:
			st.add_vertex(corner)
	return _on_ground(st, height, color, parent)


## A flat patch from its corners, each (x, z).
func patch(corners: PackedVector2Array, height: float, color: Color, parent: Node3D = set_pieces) -> MeshInstance3D:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	st.set_normal(Vector3.UP)
	for index in Geometry2D.triangulate_polygon(corners):
		st.add_vertex(Vector3(corners[index].x, 0, corners[index].y))
	return _on_ground(st, height, color, parent)


func _on_ground(st: SurfaceTool, height: float, color: Color, parent: Node3D) -> MeshInstance3D:
	var made := _shape(st.commit(), color, Vector3(0, height, 0), parent)
	made.material_override.cull_mode = BaseMaterial3D.CULL_DISABLED
	made.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	made.add_to_group("no_ink")
	made.sorting_offset = height * 1500.0 # flat things are drawn back to front, so the order has to be told
	return made
#endregion
