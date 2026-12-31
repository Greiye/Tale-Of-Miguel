class_name Course
extends Resource
## One course of the game: what the menu says about it and what can be played in it. The menu shows every course it finds in this
## folder, so a new one needs a .tres file here and nothing in the menu. Names belong in those files, never in this script.

const FOLDER := "res://game/courses"
## What an entry can do instead of opening something: the first three for a course with a saved game, and "book" opens its book.
const DOES := ["continue", "new_game", "load", "book"]

@export var id : String
@export var title : String
## One line under the title.
@export_multiline var says : String
## The class it belongs to, such as "C955" and its name. Leave both empty for a course that isn't a class, or
## only the code when it has none: it then goes by its name and title.
@export var code : String
@export var full_name : String
## What the class is made of, in order. The course's page has a heading for each: { "id", "title": in small letters }, and if it
## has them "module": its number, "heading": another one than its title, "outside": true for what the class doesn't ask for.
@export var parts : Array[Dictionary]
## Where it stands among the others.
@export var place : int
## Each is { "name": of its button, "title": on it, "opens": a scene, or a script that puts a page over the menu }, or has "does"
## instead of "opens": one of DOES. "main" marks what stands out.
## "part": the id of its part, "practises": one line under it, "skill": a few words for its label. "kind": which one to open of a
## scene with several, and then its skill is that of the topic with this name. "id": what label() finds it by.
@export var entries : Array[Dictionary]
## What comes back for review, in the order it is introduced: { "id", "title" }, and "group" to sort them. An id only has to be
## unique within its course, because everything is kept under the course's own id. "part" and "skill" as for the entries.
@export var topics : Array[Dictionary]
## The course's own book, or empty: { "folder": with a .json file for each chapter, "title", "says": a line under it, "front": more
## lines for its first page, "place": the name its last open page is kept under, if not the course's id }.
@export var book : Dictionary
## A .json file with the real-world form of the texts that use words of the story, or "": [{ "story", "real" }]. See words.gd.
@export_file("*.json") var words : String

## The course whose page was open last, so that the menu comes back to it after an encounter.
static var last_open : String = ""
## The kind that was picked on the course's page, for the scene that opens. See [method take_asked].
static var asked : String = ""


static func all() -> Array[Course]:
	var found : Array[Course] = []
	for file in ResourceLoader.list_directory(FOLDER):
		if file.ends_with(".tres"):
			var course := load(FOLDER.path_join(file)) as Course
			if course:
				found.append(course)
	found.sort_custom(func(a, b): return a.place < b.place)
	return found


## Null when there is none with this id.
static func called(wanted: String) -> Course:
	for course in all():
		if course.id == wanted:
			return course
	return null


## The kind to begin with, or "" to let the player pick. Only counts once.
static func take_asked() -> String:
	var kind := asked
	asked = ""
	return kind


## "C955 Applied Probability and Statistics", "General: Knots", or just the title.
func heading() -> String:
	if code:
		return "%s %s" % [code, full_name]
	return "%s: %s" % [full_name, title] if full_name else title


## {} when there is none with this id.
func part(wanted: String) -> Dictionary:
	for one in parts:
		if one.id == wanted:
			return one
	return {}


func part_heading(one: Dictionary) -> String:
	if one.has("heading"):
		return one.heading
	return "Module %d: %s" % [one.module, one.title] if one.has("module") else one.title.left(1).to_upper() + one.title.substr(1)


## What an encounter practises, by the id of a topic or an entry: "C955, one variable: box plots". "" when nothing is known.
func label(wanted: String) -> String:
	for one in topics + entries.filter(func(entry): return entry.has("id")):
		if one.id == wanted and one.has("skill"):
			return label_of(one)
	return ""


## The same for a topic or an entry itself.
func label_of(one: Dictionary) -> String:
	if not one.has("skill"):
		return label(one.get("kind", ""))
	var its := part(one.get("part", ""))
	if its.is_empty():
		return ""
	var whose := code if code else full_name
	if its.get("outside", false):
		return "%s: %s" % [its.title, one.skill]
	return "%s, %s: %s" % [whose, its.title, one.skill] if whose else "%s: %s" % [part_heading(its), one.skill]


## Everything of one scene that opens a kind of its own.
func kinds_in(scene: String) -> Array:
	return entries.filter(func(entry): return entry.get("opens", "") == scene and entry.has("kind"))


## All of them, or only those of one group.
func topic_ids(group: String = "") -> Array:
	return topics.filter(func(topic): return group == "" or topic.get("group", "") == group).map(func(topic): return topic.id)


func topic_title(wanted: String) -> String:
	for topic in topics:
		if topic.id == wanted:
			return topic.title
	return ""
