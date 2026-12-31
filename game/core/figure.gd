class_name Figure
extends Node3D
## A plain figure without any setting: a body, a head, and a visor that shows which way it looks (along -Z). It can be swapped
## for a real character later: whatever takes its place needs "animation", play(), play_back() and lean().

const BODY := Color("4d6f94")
const HEAD := Color("d9dee6")
const VISOR := Color("1f2630")

var animation : String = "idle"
var _pose := Node3D.new()


static func make(color: Color = BODY) -> Figure:
	var made := Figure.new()
	made.add_child(made._pose)
	var body := CapsuleMesh.new()
	body.radius = 0.32
	body.height = 1.35
	made._part(body, color, Vector3(0, 0.68, 0))
	var head := SphereMesh.new()
	head.radius = 0.24
	head.height = 0.48
	made._part(head, HEAD, Vector3(0, 1.58, 0))
	var visor := BoxMesh.new()
	visor.size = Vector3(0.34, 0.1, 0.16)
	made._part(visor, VISOR, Vector3(0, 1.62, -0.17))
	return made


func _part(mesh: Mesh, color: Color, spot: Vector3) -> void:
	var piece := MeshInstance3D.new()
	piece.mesh = mesh
	piece.position = spot
	piece.material_override = StandardMaterial3D.new()
	piece.material_override.albedo_color = color
	_pose.add_child(piece)


## Where its head is in the world, however it stands or lies.
func head() -> Vector3:
	return _pose.to_global(Vector3(0, 1.6, 0))


func play(called: String) -> void:
	animation = called
	if called == "idle":
		lean(0.0)


func play_back(_called: String) -> void:
	play("idle")


## From upright, 0, to flat on its back, 1, falling along "way" (in its own directions).
func lean(share: float, way: Vector3 = Vector3.BACK) -> void:
	_pose.basis = Basis(Vector3.UP.cross(way).normalized(), share * PI * 0.47) if share > 0.0 else Basis.IDENTITY
