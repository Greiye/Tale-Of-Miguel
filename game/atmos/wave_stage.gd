class_name WaveStage
extends RoomStage
## Two speakers at different distances, and something large that comes at the figure from between them. Drawn to scale.

const AT := 0.62 ## radians to either side of the middle
const SECONDS_PER_MS := 0.2
const COMES := 0.6 ## seconds before the first speaker fires
const TALL := 1.3
const STARTS := -11.0
const HALTS := -1.9

var _thing : MeshInstance3D
var _rings : Array[MeshInstance3D] = []


## 0 is the left speaker, 1 the right one.
func _far_off(i: int) -> float:
	return problem.about.near if (i == 0) == problem.about.on_left else problem.about.far


func _speaker(i: int) -> Vector3:
	return Vector3((-1 if i == 0 else 1) * sin(AT), 0, -cos(AT)) * _far_off(i)


func build(_p: Dictionary) -> void:
	_rings.clear()
	for i in 2:
		var foot := _speaker(i)
		var box := _shape(_box(Vector3(0.42, 0.62, 0.36)), METAL, foot + Vector3(0, TALL, 0), set_pieces)
		box.rotation.y = atan2(-foot.x, -foot.z)
		_shape(_cylinder(0.14, 0.14, 0.03, 16), Color("aeb9c6"), Vector3(0, -0.06, 0.19), box).rotation.x = PI / 2.0
		stick(foot, foot + Vector3(0, TALL - 0.3, 0), 0.04, METAL)
		_rings.append(ring(WAVE, foot + Vector3(0, 0.08, 0), 0.03))
	_thing = _shape(_box(Vector3(1.6, 2.2, 1.6)), THREAT, Vector3.ZERO, set_pieces)


func _put(z: float) -> void:
	_thing.position = Vector3(0, 1.1, z)


func hang(progress: float) -> void:
	_put(lerpf(STARTS, -5.2, progress))
	for one in _rings:
		one.hide()
	hero.lean(0.0)


func pose_start(share: float) -> void:
	_put(lerpf(STARTS - 5.0, STARTS, share))


func _delay_of(o: Dictionary, i: int) -> float:
	if o.answer == null or (i == 0) != problem.about.on_left:
		return 0.0
	return o.answer / AtmosMaker.PER_MS if problem.about.samples else o.answer


## When a wave is at the figure, in seconds of the scene. A very late one is only shown as late.
func _arrives(o: Dictionary, i: int) -> float:
	return COMES + (_far_off(i) / AtmosMaker.SOUND * 1000.0 + minf(_delay_of(o, i), 22.0)) * SECONDS_PER_MS


func length(o: Dictionary) -> float:
	return 2.6 if o.answer == null else maxf(_arrives(o, 0), _arrives(o, 1)) + 1.4


func show_moment(o: Dictionary, t: float) -> void:
	var from := lerpf(STARTS, -5.2, _from)
	if o.answer == null:
		_put(lerpf(from, -0.4, ease_in(t / 1.4)))
		hero.lean(part(t, 1.2, 1.7))
		return
	var first := minf(_arrives(o, 0), _arrives(o, 1))
	var last := maxf(_arrives(o, 0), _arrives(o, 1))
	for i in 2:
		var way := _far_off(i)
		var gone := way - (_arrives(o, i) - t) / SECONDS_PER_MS / 1000.0 * AtmosMaker.SOUND
		_rings[i].visible = gone > 0.05 and gone <= way + 0.02
		_rings[i].scale = Vector3.ONE * maxf(gone, 0.05)
	var here := lerpf(from, HALTS, ease_in(t / first))
	var right : bool = o.grade == "right"
	if t > first:
		here = HALTS
		if right:
			here -= part(t, first, last + 1.2) * 7.0
		elif o.grade == "miss":
			here = lerpf(HALTS, -0.4, part(t, first, first + 0.6))
	_put(here)
	if passed(first) == 1:
		burst(Vector3(0, 1.2, HALTS + 0.8), WAVE)
	hero.lean(0.0 if right else part(t, first + 0.3, first + 0.8) * (1.0 if o.grade == "miss" else 0.3))


func in_view() -> Array:
	return [Vector3(-3.2, 0, 0), Vector3(3.2, 0, 0), Vector3(0, 0, 1.4), Vector3(0, 2.4, -7), Vector3(0, 0, -7)]


func pitch() -> float:
	return -0.78


func marks(_chosen: int) -> Array:
	return range(2).map(func(i): return { "kind": "line", "a": Vector3(0, 0.1, 0), "b": _speaker(i) + Vector3(0, 0.1, 0), "text": "%.1f m" % _far_off(i) })


func marks_after(_o: Dictionary) -> Array:
	return marks(-1)
