class_name GateStage
extends RoomStage
## Two level meters, as tall as the loudness and the true peak of a master, roll towards a gate with one bar. Seen from the side, so
## heights can be compared. The bar stands for both limits.

const BAR := 2.6 ## how high the bar hangs
const EACH := 0.3 ## metres for a decibel
const STARTS := -9.0
const SHRINK := 0.9 ## seconds
const GATE := 1.6
const HERO := 4.6
const SPEED := 6.0
const STEP := 0.15 ## one light of a meter, half a decibel
const STEPS := 36

var _columns : Array[Node3D] = []
var _names : Array[Label3D] = []
var _gate : Node3D


func build(_p: Dictionary) -> void:
	hero.position = Vector3(HERO, 0, 0)
	hero.rotation.y = PI / 2.0
	_columns.clear()
	_names.clear()
	for i in 2:
		var column := Node3D.new()
		set_pieces.add_child(column)
		_shape(_box(Vector3(1.4, 0.12, 1.4)), METAL, Vector3(0, 0.06, 0), column).name = "Foot"
		for k in STEPS:
			var light := _shape(_box(Vector3(1.3, STEP - 0.03, 1.3)), THREAT if k * STEP >= BAR - 0.001 else [Color("3f86c4"), Color("9a68c4")][i].lightened(k * 0.012), Vector3.ZERO, column)
			light.set_meta("step", k)
		_columns.append(column)
		_names.append(sign_text(["Loudness", "True peak"][i], Vector3.ZERO, 0.34))
	_gate = Node3D.new()
	_gate.position = Vector3(GATE, 0, 0)
	set_pieces.add_child(_gate)
	prop("made/barrier", Vector3.ZERO, 90.0, 1.0, _gate)
	for each in [["props/streetlights", Vector3(-7.0, 0, -5.5), 0.0, 1.0], ["props/streetlights", Vector3(3.5, 0, -5.5), 0.0, 1.0], ["props/vehicle_pickup", Vector3(-3.2, 0, -7.5), 75.0, 0.9],
			["props/trafficcone_1", Vector3(GATE, 0, 2.1), 0.0, 0.8], ["props/trafficcone_1", Vector3(GATE, 0, -2.1), 0.0, 0.8]]:
		prop(each[0], each[1], each[2], each[3], set_pieces)
	var line := glowing(_shape(_box(Vector3(14.0, 0.035, 0.035)), THREAT, Vector3(-6.0, BAR, 1.2), set_pieces))
	line.sorting_offset = 5.0


func _over(i: int) -> float:
	return problem.about.loud if i == 0 else problem.about.peak


## Where the first column is, and how much both were turned down.
func _put(x: float, cut: float) -> void:
	for i in 2:
		var tall := maxf(BAR + (_over(i) - cut) * EACH, 0.25)
		_columns[i].position = Vector3(x - i * 1.9, 0, 0)
		for light : MeshInstance3D in _columns[i].get_children():
			if light.has_meta("step"):
				# the last one is only as high as what is left, so the top is where the level is
				var high := minf(tall - light.get_meta("step") * STEP, STEP - 0.03)
				light.visible = high > 0.004
				light.scale.y = maxf(high, 0.004) / (STEP - 0.03)
				light.position.y = light.get_meta("step") * STEP + high / 2.0
		_names[i].position = Vector3(x - i * 1.9, tall + 0.3, 0)


func hang(progress: float) -> void:
	_put(lerpf(STARTS, -2.2, progress), 0.0)
	_gate.rotation.z = 0.0
	hero.lean(0.0)


func pose_start(share: float) -> void:
	_put(lerpf(STARTS - 4.0, STARTS, share), 0.0)


func _cut(o: Dictionary) -> float:
	return o.answer if o.answer != null else 0.0


## The column that hits the bar first, or -1.
func _stuck(o: Dictionary) -> int:
	for i in 2:
		if _over(i) - _cut(o) > 0.000001:
			return i
	return -1


func _hits(o: Dictionary) -> float:
	return SHRINK + (GATE - 0.65 - lerpf(STARTS, -2.2, _from) + maxi(_stuck(o), 0) * 1.9) / SPEED


func length(o: Dictionary) -> float:
	return _hits(o) + (1.6 if o.passes else 1.4)


func show_moment(o: Dictionary, t: float) -> void:
	var from := lerpf(STARTS, -2.2, _from)
	var goes := minf(t, _hits(o)) if not o.passes else t
	_put(from + maxf(goes - SHRINK, 0.0) * SPEED, _cut(o) * part(t, 0.0, SHRINK))
	hero.position.z = -2.2 * part(t, SHRINK, SHRINK + 0.6) if o.passes else 0.0
	if o.passes:
		return
	var falls := part(t, _hits(o), _hits(o) + 0.6)
	_gate.rotation.z = -falls * 1.25
	hero.lean(part(t, _hits(o) + 0.3, _hits(o) + 0.8))
	if passed(_hits(o)) == 1:
		burst(Vector3(GATE, BAR, 0), METAL)


func in_view() -> Array:
	return [Vector3(-8.5, 0, 0), Vector3(HERO + 1.0, 0, 0), Vector3(0, BAR + 2.2, 0)]


func pitch() -> float:
	return -0.16


func sunk() -> float:
	return 0.6


func marks(_chosen: int) -> Array:
	return [{ "kind": "text", "a": Vector3(GATE, BAR + 0.5, 0), "text": "Limit", "shift": Vector2(0, -60) }]
