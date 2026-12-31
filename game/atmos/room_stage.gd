class_name RoomStage
extends ApproachStage
## The empty floor that all encounters of this course stand on, built from plain shapes only.

const THREAT := Color("b5473a")
const CALM := Color("4f9a6b")
const METAL := Color("3a4656")
const WAVE := Color("f0b43c")


func _ready() -> void:
	_build_room()


## Unlit, so that a wave or a sign keeps its colour.
func glowing(piece: MeshInstance3D) -> MeshInstance3D:
	piece.material_override.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	piece.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return piece


## A flat ring of one metre, to be scaled.
func ring(color: Color, spot: Vector3, thick: float = 0.02) -> MeshInstance3D:
	var mesh := TorusMesh.new()
	mesh.inner_radius = 1.0 - thick
	mesh.outer_radius = 1.0 + thick
	mesh.rings = 64
	mesh.ring_segments = 6
	return glowing(_shape(mesh, color, spot, set_pieces))


static func ease_in(k: float) -> float:
	return clampf(k, 0.0, 1.0) ** 2


static func part(t: float, from: float, to: float) -> float:
	return clampf((t - from) / (to - from), 0.0, 1.0)
