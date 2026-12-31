class_name WarmUp
extends SubViewport
## Draws a tiny scene with each of the game's shaders in turn, lit the way the market is, so that the browser prepares them
## one at a time instead of all at once when the market opens.

var done : int = 0
var _todo : Array[Callable] = []
var _kept : Array[Resource] = []


func _init() -> void:
	name = "WarmUp"
	size = Vector2i(64, 64)
	own_world_3d = true
	msaa_3d = Viewport.MSAA_2X
	render_target_update_mode = SubViewport.UPDATE_ALWAYS
	_todo.append(func() -> void: _kept.append(load("res://game/core/rewind.gdshader")))


func _ready() -> void:
	var world := WorldEnvironment.new()
	world.environment = Environment.new()
	world.environment.background_mode = Environment.BG_SKY
	world.environment.sky = Sky.new()
	world.environment.sky.sky_material = ProceduralSkyMaterial.new()
	world.environment.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	world.environment.fog_enabled = true
	add_child(world)
	var sun := DirectionalLight3D.new()
	sun.shadow_enabled = true
	sun.rotation_degrees = Vector3(-50, 30, 0)
	add_child(sun)
	var fire := OmniLight3D.new()
	fire.shadow_enabled = true
	fire.position = Vector3(1, 1, 2)
	add_child(fire)
	var camera := Camera3D.new()
	camera.position = Vector3(0, 0, 4)
	add_child(camera)
	camera.make_current()


func left() -> int:
	return _todo.size()


func step() -> void:
	_todo.pop_front().call()
	done += 1


## Three of the same, near the fire and far from it, since alike things are drawn together by another program.
func _draw(material: ShaderMaterial) -> void:
	for x in [-1.2, 0.0, 1.2, 30.0]:
		var ball := MeshInstance3D.new()
		ball.mesh = SphereMesh.new() if x == 0.0 else BoxMesh.new()
		ball.material_override = material
		ball.position = Vector3(x, 0, -absf(x) * 2.0 if x > 2.0 else 0.0)
		add_child(ball)
