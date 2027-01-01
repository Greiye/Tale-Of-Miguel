class_name StoryStage
extends EncounterStage
## The sets of the story. The dialogue only knows people by name; what they look like stands in Cast.

const TILES := Color("8f8a80")
const BOARDS := Color("6b5442")
## The packs of furniture were made at different sizes. This brings the one for the home to metres.
const HOME := 0.56

## For each scene: "air", the light of the hour; "wall" and "floor", or none outdoors; "people": name, where, the way they face in
## degrees (0 looks at the camera), and how high the seat is for who sits, or how far the bed is raised for who lies; "props": model, where, turn, size; "things": plain boxes
## with a size, a place and a colour; "lamp": where one hangs.
const SETS := {
	"kitchen": { "air": Color("39435a"), "wall": Color("7d8a86"), "floor": TILES, "lamp": Vector3(0.2, 2.5, 0.6),
		"people": [["Miguel", Vector3(-1.75, 0, 0.9), 60, 0.0], ["Elena", Vector3(1.25, 0, 0.9), -50, 0.0], ["Rubén", Vector3(2.75, 0, 0.05), -25, 0.46], ["Lucía", Vector3(-0.15, 0, -0.45), 0, 0.5]],
		"props": [["props/kitchen_fridge", Vector3(-3.5, 0, -1.1), 0, HOME], ["props/kitchen_2drawers", Vector3(-2.82, 0, -1.15), 0, HOME], ["props/kitchen_sink", Vector3(-2.25, 0, -1.15), 0, HOME], ["props/kitchen_2drawers", Vector3(-1.68, 0, -1.15), 0, HOME], ["props/kitchen_oven", Vector3(-1.11, 0, -1.15), 0, HOME],
			["props/kitchen_cabinet1", Vector3(-2.82, 1.5, -1.25), 0, HOME], ["props/kitchen_cabinet2", Vector3(-1.68, 1.5, -1.25), 0, HOME], ["props/window_large1", Vector3(0.5, 1.15, -1.48), 0, 0.75],
			["props/table_roundsmall", Vector3(-0.15, 0, 0.3), 0, 0.64], ["props/chair_1", Vector3(-0.15, 0, -0.5), 0, 0.55], ["props/couch_small2", Vector3(2.75, 0, -0.15), -25, 0.5], ["props/door_1", Vector3(3.9, 0, -1.45), 0, 0.52],
			["made/letter", Vector3(-0.3, 0.74, 0.55), 20, 1.0], ["props/light_ceiling1", Vector3(0.2, 2.55, 0.4), 0, 0.8], ["props/trashcan_small1", Vector3(1.6, 0, -1.2), 0, 0.8]] },
	"site": { "air": Color("c8b89a"), "floor": Color("a08d6e"),
		"people": [["Miguel", Vector3(-1.0, 0, 0.6), 50, 0.0], ["Beto at work", Vector3(1.0, 0, 0.45), -35, 0.44]],
		"props": [["free/scaffold", Vector3(0.9, 0, -2.4), 90, 1.0], ["made/planks", Vector3(-2.9, 0, -0.5), 12, 1.0], ["made/planks", Vector3(-2.85, 0.14, -0.5), 9, 1.0], ["free/cementbag", Vector3(2.6, 0, -0.5), 70, 1.0], ["free/cementbag", Vector3(3.35, 0, -0.6), 95, 1.0], ["free/cementbag", Vector3(3.0, 0.17, -0.55), 80, 1.0],
			["props/pallet", Vector3(3.0, 0, -1.9), 0, 0.5], ["props/trafficcone_1", Vector3(-1.9, 0, -1.3), 0, 0.8], ["props/trafficcone_1", Vector3(3.9, 0, 0.6), 0, 0.8], ["props/container_red", Vector3(-5.2, 0, -7.0), 75, 0.7], ["props/vehicle_pickup", Vector3(5.2, 0, -6.5), -60, 0.8], ["props/pipes", Vector3(-3.9, 0, -2.3), 0, 0.5]],
		"things": [[Vector3(1.3, 0.44, 0.5), Vector3(1.05, 0.22, 0.3), Color("9a948a")], [Vector3(30, 5.0, 0.3), Vector3(0, 2.5, -12), Color("b0a593")], [Vector3(30, 0.4, 0.5), Vector3(0, 5.1, -12), Color("918878")], [Vector3(1.6, 1.9, 0.1), Vector3(-3.0, 2.3, -11.8), Color("6f6a60")], [Vector3(1.6, 1.9, 0.1), Vector3(0.6, 2.3, -11.8), Color("6f6a60")], [Vector3(1.6, 1.9, 0.1), Vector3(4.2, 2.3, -11.8), Color("6f6a60")]] },
	"studio": { "air": Color("232a38"), "wall": Color("414b5e"), "floor": Color("4a3f3a"), "lamp": Vector3(0.6, 2.4, 0.6),
		"people": [["Miguel", Vector3(-1.3, 0, 0.6), 55, 0.0], ["Okafor", Vector3(1.45, 0, 0.35), -40, 0.5]],
		"props": [["props/desk", Vector3(0.2, 0, -0.8), 0, 1.0], ["made/screen", Vector3(0.2, 0.93, -1.08), 0, 0.9], ["free/mixer", Vector3(0.2, 0.93, -0.74), 0, 1.3], ["made/speaker", Vector3(-2.0, 1.1, -0.95), 25, 0.95], ["made/speaker", Vector3(1.95, 1.1, -0.95), -25, 0.95],
			["props/officechair", Vector3(1.45, 0, 0.25), -40, 1.0], ["made/panel", Vector3(-3.1, 1.2, -1.42), 0, 0.85], ["made/panel", Vector3(0.2, 1.55, -1.45), 0, 0.85], ["made/panel", Vector3(3.3, 1.2, -1.42), 0, 0.85], ["props/houseplant_3", Vector3(3.3, 0, -1.0), 0, 1.1], ["made/mic", Vector3(-3.7, 0, -0.5), 0, 1.0], ["free/flightcase", Vector3(-2.95, 0, -0.95), 8, 0.8]],
		"things": [[Vector3(0.1, 1.1, 0.1), Vector3(-2.0, 0.55, -0.98), Color("22262d")], [Vector3(0.1, 1.1, 0.1), Vector3(1.95, 0.55, -0.98), Color("22262d")], [Vector3(0.45, 0.04, 0.4), Vector3(-2.0, 0.02, -0.98), Color("22262d")], [Vector3(0.45, 0.04, 0.4), Vector3(1.95, 0.02, -0.98), Color("22262d")]] },
	"house": { "air": Color("6b5442"), "wall": Color("b39a7c"), "floor": BOARDS, "lamp": Vector3(0.0, 2.3, 0.6),
		"people": [["Miguel", Vector3(-1.75, 0, 0.95), 60, 0.0], ["Beto", Vector3(0.95, 0, 0.5), -25, 0.46], ["Carmen", Vector3(-0.25, 0, -0.4), 5, 0.0]],
		"extras": [["cousin 1", Vector3(-2.35, 0, 0.1), 40], ["cousin 2", Vector3(2.5, 0, -0.5), -60], ["cousin 3", Vector3(1.75, 0, -1.0), 10], ["cousin 4", Vector3(-1.2, 0, -0.6), 30], ["cousin 5", Vector3(3.2, 0, 0.45), -80]],
		"props": [["props/bed_bunk", Vector3(-3.6, 0, -0.55), 90, 0.55], ["props/couch_small2", Vector3(0.95, 0, 0.3), -25, 0.5], ["props/table_roundsmall", Vector3(-0.6, 0, 0.55), 0, 0.55], ["props/shelf_small1", Vector3(1.0, 1.62, -1.36), 0, 0.6], ["made/pills", Vector3(0.85, 1.94, -1.3), 0, 1.5],
			["props/drawer_4", Vector3(-1.75, 0, -1.2), 0, 0.5], ["free/television", Vector3(-1.75, 0.78, -1.1), 0, 1.1], ["made/picture", Vector3(-1.84, 1.04, -0.84), 0, 1.1], ["props/window_large1", Vector3(2.6, 1.15, -1.48), 0, 0.75], ["props/carpet_1", Vector3(-0.2, 0.02, 0.7), 90, 0.9], ["props/light_ceiling1", Vector3(0, 2.35, 0.3), 0, 0.8]] },
	"hospital": { "air": Color("aebfc4"), "wall": Color("d5dde0"), "floor": Color("a9b8ba"),
		"people": [["Miguel", Vector3(-1.1, 0, 0.75), 55, 0.0], ["Carmen", Vector3(-2.45, 0, -0.1), 45, 0.47], ["Beto in bed", Vector3(0.75, 0.9, -0.2), -90, 0.45]],
		"props": [["free/hospitalbed", Vector3(1.6, 0, -0.2), -90, 1.0], ["made/blanket", Vector3(1.15, 0.98, -0.2), 0, 1.0], ["free/waiting", Vector3(-3.0, 0, -0.35), 20, 1.0], ["made/drip", Vector3(2.75, 0, -0.95), 0, 1.0], ["free/vitals", Vector3(0.2, 0, -1.0), 10, 1.0], ["made/trace", Vector3(0.22, 1.3, -0.8), 10, 1.0], ["props/window_large1", Vector3(-1.5, 1.15, -1.48), 0, 0.75], ["props/curtains_double", Vector3(3.9, 0.2, -1.3), 0, 0.55]] },
}
## Scenes that happen in the same place as another one.
const SAME := { "first_night": "studio", "room": "studio", "call": "studio", "table": "kitchen" }
## What is different the second time.
const AIR := { "room": Color("56627a"), "table": Color("8a8794") }

var people : Dictionary = {}
var speaking : String = ""
var _since : float = 0.0


func set_up(called: String) -> void:
	_build_room()
	var here : Dictionary = SETS[SAME.get(called, called)]
	camera.environment.background_color = AIR.get(called, here.air)
	camera.environment.ambient_light_color = AIR.get(called, here.air).lerp(Color.WHITE, 0.6)
	_fit()
	camera.position = Vector3(0, 2.15, 9.2)
	camera.rotation_degrees = Vector3(-9.0, 0, 0)
	if here.has("wall"):
		_shape(_box(Vector3(24, 6, 0.2)), here.wall, Vector3(0, 3, -1.6))
		_shape(_box(Vector3(24, 0.12, 0.04)), here.wall.darkened(0.35), Vector3(0, 0.06, -1.48))
	_shape(_plane(Vector2(60, 60)), here.floor, Vector3(0, 0.014, 0))
	for each in here.props:
		prop(each[0], each[1], each[2], each[3])
	for thing in here.get("things", []):
		_shape(_box(thing[0]), thing[2], thing[1])
	if here.has("lamp"):
		var lamp := OmniLight3D.new()
		lamp.position = here.lamp
		lamp.light_color = Color("ffdca8")
		lamp.light_energy = 0.5 if RenderingServer.get_current_rendering_method() == "gl_compatibility" else 1.4
		lamp.omni_range = 7.0
		add_child(lamp)
	hero.hide()
	grid.hide()
	for each in here.people:
		var who := _stand(each[0], each[1], each[2])
		if each[0].ends_with("in bed"):
			who.lie(each[3])
		elif each[3] > 0.0:
			who.sit(each[3])
		people[each[0].get_slice(" ", 0)] = who
	for each in here.get("extras", []):
		_stand(each[0], each[1], each[2])


## In a window that is narrower than it was made for, such as a phone held upright, everybody still has to be in the picture.
func _fit() -> void:
	var screen := get_viewport().get_visible_rect().size
	var narrow := screen.x / screen.y < 16.0 / 9.0
	camera.keep_aspect = Camera3D.KEEP_WIDTH if narrow else Camera3D.KEEP_HEIGHT
	camera.fov = 54.0 if narrow else 32.0


## A Figure looks along -Z, away from the camera.
func _stand(called: String, where: Vector3, faces: float) -> Figure:
	var who := Figure.make(called)
	add_child(who)
	who.position = where
	who.rotation_degrees.y = 180.0 + faces
	who.set_meta("height", where.y)
	return who


func gone(who: String) -> void:
	if people.has(who):
		people[who].hide()


func speaks(who: String) -> void:
	for one in people:
		people[one].position.y = people[one].get_meta("height", people[one].position.y)
	speaking = who if people.has(who) and people[who].visible else ""
	_since = 0.0


## The one who speaks nods a little at first, so that it's clear who it is.
func _process(delta: float) -> void:
	_fit()
	_since += delta
	if speaking:
		people[speaking].position.y = people[speaking].get_meta("height", 0.0) + absf(sin(_since * 9.0)) * 0.05 * maxf(1.0 - _since, 0.0)


func marks() -> Array:
	if speaking == "":
		return []
	var who : Figure = people[speaking]
	return [{ "kind": "text", "a": who.head() + Vector3(0, 0.32, 0), "text": speaking, "shift": Vector2(0, -26) }]
