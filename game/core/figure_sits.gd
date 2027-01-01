class_name FigureSits
extends SkeletonModifier3D
## Bends the legs of a Figure as on a chair and puts its hands in its lap, on top of whatever clip is playing.

const ARM := -0.42
const ELBOW := -0.75

var straight := false ## lying down: the legs in one line, this way
var way := Vector3.DOWN


func _process_modification_with_delta(_delta: float) -> void:
	var bones := get_skeleton()
	for side in [".L", ".R"]:
		if straight:
			_straighten(bones, side)
			continue
		var upper := bones.find_bone("UpperLeg" + side)
		var lower := bones.find_bone("LowerLeg" + side)
		var foot := bones.find_bone("Foot" + side)
		var shin := bones.get_bone_global_pose(lower)
		var sole := shin.affine_inverse() * bones.get_bone_global_pose(foot)
		_turn(bones, upper, -PI / 2.0 + 0.06)
		shin.origin = bones.get_bone_global_pose(lower).origin
		bones.set_bone_global_pose(lower, shin)
		bones.set_bone_global_pose(foot, shin * sole) # the feet hang on the ground in this skeleton, not on the legs
		_turn(bones, bones.find_bone("UpperArm" + side), ARM)
		_turn(bones, bones.find_bone("LowerArm" + side), ELBOW)


func _straighten(bones: Skeleton3D, side: String) -> void:
	var upper := bones.find_bone("UpperLeg" + side)
	var lower := bones.find_bone("LowerLeg" + side)
	var foot := bones.find_bone("Foot" + side)
	var sole := bones.get_bone_global_pose(lower).affine_inverse() * bones.get_bone_global_pose(foot)
	_hang(bones, upper, bones.get_bone_global_pose(lower).origin)
	_hang(bones, lower, bones.get_bone_global_pose(lower) * sole.origin)
	bones.set_bone_global_pose(foot, bones.get_bone_global_pose(lower) * sole)


## Turns a bone so that it points the way the legs lie.
func _hang(bones: Skeleton3D, bone: int, end: Vector3) -> void:
	var was := bones.get_bone_global_pose(bone)
	bones.set_bone_global_pose(bone, Transform3D(Basis(Quaternion((end - was.origin).normalized(), way)) * was.basis, was.origin))


func _turn(bones: Skeleton3D, bone: int, angle: float) -> void:
	var was := bones.get_bone_global_pose(bone)
	bones.set_bone_global_pose(bone, Transform3D(Basis(Vector3.RIGHT, angle) * was.basis, was.origin))
