class_name StoryStage
extends EncounterStage
## The sets of the story, from the same plain shapes as the encounters. Swap a Figure or a box for real art later: the
## dialogue only knows people by name.

const PEOPLE := {
	"Miguel": Color("4d6f94"), "Elena": Color("8d5a86"), "Rubén": Color("6c7350"), "Lucía": Color("d3a63c"),
	"Beto": Color("d9702b"), "Carmen": Color("b8566a"), "Okafor": Color("2f7f7a"),
}
const WOOD := Color("7a6251")
const DARK := Color("39424f")
const PALE := Color("c3cbd4")
const CLOTH := Color("8b93a8")

## For each scene: "air", the light of the hour; "wall", or none outdoors; "people": name, where, the way they face in degrees
## (0 looks at the camera), and how low they sit; "things": size, where, colour; "lamp": where one hangs.
const SETS := {
	"kitchen": { "air": Color("39435a"), "wall": Color("6f7a8c"), "lamp": Vector3(0.2, 2.5, 0.4),
		"people": [["Miguel", Vector3(-1.5, 0, 0.7), 60, 0.0], ["Elena", Vector3(1.0, 0, 0.9), -50, 0.0], ["Rubén", Vector3(2.5, 0, 0.0), -20, 0.45], ["Lucía", Vector3(0.0, -0.15, -0.6), 0, 0.3]],
		"things": [[Vector3(1.5, 0.75, 0.8), Vector3(-0.1, 0.37, 0.2), WOOD], [Vector3(0.7, 0.45, 0.6), Vector3(2.5, 0.2, -0.1), CLOTH], [Vector3(0.7, 1.1, 0.12), Vector3(2.5, 0.55, -0.45), CLOTH],
			[Vector3(0.9, 1.9, 0.7), Vector3(-3.0, 0.95, -1.1), PALE], [Vector3(1.7, 0.9, 0.6), Vector3(-1.6, 0.45, -1.1), DARK], [Vector3(0.3, 0.01, 0.2), Vector3(-0.3, 0.76, 0.4), Color("ffffff")]] },
	"site": { "air": Color("c8b89a"),
		"people": [["Miguel", Vector3(-1.0, 0, 0.6), 50, 0.0], ["Beto", Vector3(0.9, 0, 0.4), -35, 0.35]],
		"things": [[Vector3(1.6, 0.4, 0.7), Vector3(1.0, 0.2, 0.3), WOOD], [Vector3(2.6, 0.12, 0.5), Vector3(-2.8, 0.06, -0.6), WOOD], [Vector3(2.6, 0.12, 0.5), Vector3(-2.7, 0.19, -0.5), WOOD], [Vector3(2.4, 0.12, 0.5), Vector3(-2.8, 0.31, -0.6), WOOD],
			[Vector3(0.16, 4.2, 0.16), Vector3(-1.8, 2.1, -2.4), DARK], [Vector3(0.16, 4.2, 0.16), Vector3(0.6, 2.1, -2.4), DARK], [Vector3(0.16, 4.2, 0.16), Vector3(3.0, 2.1, -2.4), DARK], [Vector3(5.2, 0.14, 0.6), Vector3(0.6, 2.2, -2.4), WOOD]] },
	"studio": { "air": Color("232a38"), "wall": Color("414b5e"), "lamp": Vector3(0.6, 2.4, 0.6),
		"people": [["Miguel", Vector3(-1.2, 0, 0.6), 55, 0.0], ["Okafor", Vector3(1.3, 0, 0.3), -40, 0.35]],
		"things": [[Vector3(2.6, 0.8, 0.7), Vector3(0.2, 0.4, -0.8), DARK], [Vector3(0.9, 0.55, 0.06), Vector3(0.2, 1.15, -0.9), Color("7fb4dc")], [Vector3(0.45, 0.7, 0.4), Vector3(-1.9, 1.5, -1.0), DARK], [Vector3(0.45, 0.7, 0.4), Vector3(2.4, 1.5, -1.0), DARK],
			[Vector3(0.08, 1.2, 0.08), Vector3(-1.9, 0.6, -1.0), DARK], [Vector3(0.08, 1.2, 0.08), Vector3(2.4, 0.6, -1.0), DARK], [Vector3(0.6, 0.45, 0.6), Vector3(1.3, 0.2, 0.2), CLOTH]] },
	"house": { "air": Color("6b5442"), "wall": Color("a08871"), "lamp": Vector3(0.0, 2.3, 0.6),
		"people": [["Miguel", Vector3(-1.7, 0, 0.9), 60, 0.0], ["Beto", Vector3(0.9, 0, 0.5), -30, 0.4], ["Carmen", Vector3(-0.3, 0, -0.3), 5, 0.0]],
		"extras": [[Vector3(-2.7, 0, -0.5), 40], [Vector3(2.4, 0, -0.4), -60], [Vector3(1.6, 0, -0.9), 10], [Vector3(-1.4, -0.35, -0.8), 30], [Vector3(3.0, 0, 0.5), -80]],
		"things": [[Vector3(0.9, 0.45, 0.8), Vector3(0.9, 0.2, 0.4), Color("9a4b3c")], [Vector3(0.9, 1.2, 0.16), Vector3(0.9, 0.6, -0.05), Color("9a4b3c")], [Vector3(1.8, 0.45, 0.7), Vector3(-3.1, 0.22, 0.6), CLOTH], [Vector3(1.8, 0.45, 0.7), Vector3(-3.1, 1.2, 0.0), CLOTH],
			[Vector3(1.0, 0.7, 0.6), Vector3(-0.6, 0.35, 0.5), WOOD], [Vector3(1.1, 0.08, 0.3), Vector3(1.2, 1.75, -1.25), WOOD], [Vector3(0.12, 0.22, 0.12), Vector3(1.0, 1.9, -1.2), Color("e08a2c")], [Vector3(0.9, 0.6, 0.1), Vector3(-1.9, 1.7, -1.25), Color("9cc3e6")]] },
	"hospital": { "air": Color("aebfc4"), "wall": Color("d5dde0"),
		"people": [["Miguel", Vector3(-1.2, 0, 0.7), 55, 0.0], ["Carmen", Vector3(-2.4, 0, -0.1), 50, 0.4], ["Beto", Vector3(0.75, 1.0, -0.2), 0, 0.0]],
		"things": [[Vector3(2.4, 0.5, 1.0), Vector3(1.5, 0.45, -0.2), Color("ffffff")], [Vector3(0.1, 1.2, 1.0), Vector3(2.75, 0.7, -0.2), PALE], [Vector3(0.6, 0.45, 0.6), Vector3(-2.4, 0.2, -0.2), DARK], [Vector3(0.6, 0.45, 0.6), Vector3(-3.1, 0.2, -0.2), DARK],
			[Vector3(0.05, 1.9, 0.05), Vector3(0.1, 0.95, -0.9), DARK], [Vector3(0.24, 0.34, 0.1), Vector3(0.1, 1.85, -0.85), Color("cfe8f5")]] },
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
	for thing in here.things:
		_shape(_box(thing[0]), thing[2], thing[1])
	if here.has("lamp"):
		var lamp := OmniLight3D.new()
		lamp.position = here.lamp
		lamp.light_color = Color("ffdca8")
		lamp.light_energy = 0.5 if RenderingServer.get_current_rendering_method() == "gl_compatibility" else 1.4
		lamp.omni_range = 7.0
		add_child(lamp)
	for each in here.people:
		var who := hero if each[0] == "Miguel" else Figure.make(PEOPLE[each[0]])
		if who != hero:
			add_child(who)
		_stand(who, each[1] - Vector3(0, each[3], 0), each[2])
		people[each[0]] = who
	for each in here.get("extras", []):
		var who := Figure.make(Color("8d8378"))
		add_child(who)
		_stand(who, each[0], each[1])
	if called == "hospital":
		people.Beto.rotation_degrees = Vector3(0, 90, 0)
		people.Beto.lean(1.0)


## In a window that is narrower than it was made for, such as a phone held upright, everybody still has to be in the picture.
func _fit() -> void:
	var screen := get_viewport().get_visible_rect().size
	var narrow := screen.x / screen.y < 16.0 / 9.0
	camera.keep_aspect = Camera3D.KEEP_WIDTH if narrow else Camera3D.KEEP_HEIGHT
	camera.fov = 54.0 if narrow else 32.0


## A Figure looks along -Z, away from the camera.
func _stand(who: Figure, where: Vector3, faces: float) -> void:
	who.position = where
	who.rotation_degrees.y = 180.0 + faces
	who.set_meta("height", where.y)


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
