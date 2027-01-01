class_name Figure
extends Node3D
## A person, put together from the parts in game/art/people and looking along -Z. What somebody is made of stands in Cast.

const FOLDER := "res://game/art/people/"
const SKIN := ["Skin", "Skin_Darker"]
const HAIR := ["Hair", "Hair_Brown", "Hair_Blond", "DarkBrown", "Eyebrows", "Moustache", "Red"]

var animation : String = "idle"
var _pose := Node3D.new()
var _bones : Skeleton3D
var _clips : AnimationPlayer
var _lies : bool = false


static func make(called: String = "Miguel") -> Figure:
	var made := Figure.new()
	made._dress(Cast.LOOKS[called])
	return made


func _dress(look: Dictionary) -> void:
	add_child(_pose)
	var body : Node3D = load(FOLDER + look.body + ".glb").instantiate()
	body.rotation.y = PI
	body.scale = Vector3.ONE * look.get("size", 1.0)
	_pose.add_child(body)
	_bones = body.find_children("*", "Skeleton3D", true, false)[0]
	_clips = body.find_children("*", "AnimationPlayer", true, false)[0]
	for part : MeshInstance3D in body.find_children("*", "MeshInstance3D", true, false):
		if not String(part.name) in look.parts:
			part.free()
			continue
		for i in part.mesh.get_surface_count():
			var was : StandardMaterial3D = part.mesh.surface_get_material(i)
			var called := was.resource_name
			var color : Variant = look.get("colors", {}).get(String(part.name) + "/" + called)
			if color == null and called in SKIN:
				color = look.skin if called == "Skin" else look.skin.darkened(0.15)
			elif color == null and called in HAIR and String(part.name).begins_with("head"):
				color = look.hair
			if color != null:
				var dyed : StandardMaterial3D = was.duplicate()
				dyed.albedo_color = color
				part.set_surface_override_material(i, dyed)
	_clips.get_animation("Idle").loop_mode = Animation.LOOP_LINEAR
	_idle()


func _idle() -> void:
	if _clips.current_animation == "Idle" and _clips.is_playing():
		return
	_clips.play("Idle")
	_clips.seek(float(get_instance_id() % 97) / 40.0, true) # or a family would breathe in step


## Where its head is in the world, however it stands or lies.
func head() -> Vector3:
	return _bones.to_global(_bones.get_bone_global_pose(_bones.find_bone("Head")).origin + Vector3(0, 0.12, 0))


func play(called: String) -> void:
	animation = called
	if called == "idle":
		lean(0.0)


func play_back(_called: String) -> void:
	play("idle")


## From upright, 0, to flat on its back, 1, falling along "way" (in its own directions). Any moment of it can be asked for.
func lean(share: float, way: Vector3 = Vector3.BACK) -> void:
	if _lies:
		return
	if share <= 0.0:
		_pose.rotation.y = 0.0
		_idle()
		return
	_pose.rotation.y = Vector3.BACK.signed_angle_to(way, Vector3.UP) * minf(share * 3.0, 1.0)
	_clips.play("Death")
	_clips.seek(share * _clips.current_animation_length, true)
	_clips.pause()


## On a chair: how high the seat is.
func sit(seat: float) -> void:
	var legs := FigureSits.new()
	_bones.add_child(legs)
	_pose.position.y = seat - _bones.to_global(_bones.get_bone_global_rest(_bones.find_bone("UpperLeg.L")).origin).y + _bones.global_position.y + 0.09


## In a bed: on its back, with its feet where it stood. "back" is how far the head end of the bed is raised, in radians.
func lie(back: float = 0.0) -> void:
	_lies = true
	var legs := FigureSits.new()
	legs.straight = true
	legs.way = Vector3.DOWN.rotated(Vector3.RIGHT, -back)
	_bones.add_child(legs)
	var hip := Vector3(0, _bones.to_global(_bones.get_bone_global_rest(_bones.find_bone("UpperLeg.L")).origin).y - _pose.global_position.y, 0)
	_pose.rotation.x = PI / 2.0 - back
	_pose.position = hip.rotated(Vector3.RIGHT, PI / 2.0) - hip.rotated(Vector3.RIGHT, PI / 2.0 - back) + Vector3(0, 0.12, 0)
