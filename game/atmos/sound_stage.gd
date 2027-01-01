class_name SoundStage
extends RoomStage
## Something unseen flies at the figure, which looks away from the camera, so left on the screen is left in the ears.

const FAR := 9.0
const NEAR := 1.5 ## where the shield stands
const MARKS := 3.0
const HEART := Vector3(0, 1.4, 0)
const LANDS := 1.0

var _circle : MeshInstance3D
var _thing : MeshInstance3D
var _shield : Node3D


func build(_p: Dictionary) -> void:
	_circle = ring(THREAT, Vector3(0, 0.05, 0))
	_thing = _shape(_ball(0.45, 16, 8), THREAT, Vector3.ZERO, set_pieces)
	_shield = Node3D.new()
	set_pieces.add_child(_shield)
	prop("made/panel", Vector3(0, -0.75, 0), 180.0, 1.0, _shield) # foam towards what comes
	for each in problem.about.ways:
		var at := HEART + AtmosMaker.way(each) * MARKS
		# a monitor for each direction, looking at the head, on a stand or hung from above
		var to := AtmosMaker.way(each)
		var box := Node3D.new()
		set_pieces.add_child(box)
		box.position = at
		box.basis = Basis.looking_at(to, Vector3.FORWARD if absf(to.y) > 0.9 else Vector3.UP)
		prop("made/speaker", Vector3(0, -0.2, 0), 0.0, 0.62, box)
		if to.y > 0.1:
			stick(at + Vector3(0, 0.15, 0), at + Vector3(0, 9.0, 0), 0.02, METAL)
		else:
			stick(Vector3(at.x, 0, at.z), at - Vector3(0, 0.2, 0), 0.03, METAL)


## The ring closes in from all sides, so it doesn't tell where the thing is.
func hang(progress: float) -> void:
	_circle.scale = Vector3(1, 1, 1) * lerpf(FAR, 2.0, progress)
	_circle.show()
	_thing.hide()
	_shield.hide()
	hero.lean(0.0)


func pose_start(share: float) -> void:
	_circle.scale = Vector3.ONE * lerpf(FAR * 1.6, FAR, share)


func length(_o: Dictionary) -> float:
	return 2.6


func show_moment(o: Dictionary, t: float) -> void:
	_circle.hide()
	var from := AtmosMaker.way(problem.about.ways[problem.right])
	_shield.visible = o.answer != null
	if o.answer != null:
		var to := AtmosMaker.way(problem.about.ways[o.answer])
		_shield.position = HEART + to * NEAR * part(t, 0.0, 0.3)
		_shield.basis = Basis.looking_at(to, Vector3.FORWARD if absf(to.y) > 0.9 else Vector3.UP)
	var right : bool = o.grade == "right"
	var stops := NEAR + 0.5 if right else 0.4
	_thing.visible = true
	_thing.position = HEART + from * (lerpf(FAR, stops, ease_in(t / LANDS)) if t < LANDS else (stops + (t - LANDS) * 5.0 if right else stops))
	if t >= LANDS and not right:
		_thing.visible = false
	if passed(LANDS) == 1:
		burst(HEART + from * stops, CALM if right else THREAT)
	var flat := Vector3(-from.x, 0, -from.z)
	hero.lean(0.0 if right else part(t, LANDS, LANDS + 0.5) * (1.0 if o.grade == "miss" else 0.35), flat.normalized() if flat.length() > 0.1 else Vector3.BACK)


func in_view() -> Array:
	return [Vector3(-4, 0, 0), Vector3(4, 0, 0), Vector3(0, 5.0, 0), Vector3(0, 0, 3.6), Vector3(0, 0, -4)]


func pitch() -> float:
	return -0.42


func marks(chosen: int) -> Array:
	var all := []
	for i in problem.about.ways.size():
		var at := HEART + AtmosMaker.way(problem.about.ways[i]) * MARKS
		all.append({ "kind": "text", "a": at, "text": str(i + 1), "shift": Vector2(0, -34) })
		if i == chosen:
			all.append({ "kind": "ring", "a": at, "size": 22.0 })
	return all


func marks_after(o: Dictionary) -> Array:
	var ways : Array = problem.about.ways
	var all := [{ "kind": "arrow", "a": HEART + AtmosMaker.way(ways[problem.right]) * MARKS, "b": HEART + AtmosMaker.way(ways[problem.right]) * 0.5, "text": "It came from here" }]
	if o.answer != null and o.grade != "right":
		all.append({ "kind": "text", "a": HEART + AtmosMaker.way(ways[o.answer]) * MARKS, "text": "Your shield", "shift": Vector2(0, 40) })
	return all
