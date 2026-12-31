class_name StoryState
extends RefCounted
## Where the player is in the story, what they chose, and how the encounters went. Knows nothing about what is shown.

## In order. "scene" is a cue in chapter_1.dialogue and a set of StoryStage, "meets" is an encounter of that kind.
const STEPS : Array[Dictionary] = [
	{ "scene": "kitchen", "when": "Monday, twenty to six in the morning" },
	{ "scene": "site", "when": "Monday, noon" },
	{ "scene": "studio", "when": "Tuesday, two in the morning" },
	{ "meets": "bearing" },
	{ "scene": "first_night", "when": "Tuesday, four in the morning" },
	{ "meets": "height" },
	{ "scene": "house", "when": "Saturday evening" },
	{ "scene": "room", "when": "Two weeks later, seven in the morning" },
	{ "meets": "delay" },
	{ "scene": "call", "when": "Thursday, a quarter past nine in the evening" },
	{ "scene": "hospital", "when": "Friday, one in the morning" },
	{ "meets": "limits" },
	{ "scene": "table", "when": "Friday, twenty to seven in the morning" },
]

static var file : String = "user://miguel_story.cfg"

var at : int = 0
## By the kind of the encounter: "right", "again" (right, but only after running it back), "near" or "miss".
var grades : Dictionary = {}
var choices : Dictionary = {}


static func load_kept() -> StoryState:
	var state := StoryState.new()
	var kept := ConfigFile.new()
	if kept.load(file) != OK:
		return state
	var place : Variant = kept.get_value("story", "at", 0)
	state.at = clampi(place, 0, STEPS.size()) if place is int else 0
	for part in ["grades", "choices"]:
		var saved : Variant = kept.get_value("story", part, {})
		if saved is Dictionary:
			for key in saved:
				if key is String and saved[key] is String:
					get_part(state, part)[key] = saved[key]
	return state


static func get_part(state: StoryState, part: String) -> Dictionary:
	return state.grades if part == "grades" else state.choices


func keep() -> void:
	var kept := ConfigFile.new()
	kept.set_value("story", "at", at)
	kept.set_value("story", "grades", grades)
	kept.set_value("story", "choices", choices)
	if kept.save(file) != OK:
		push_warning("The story couldn't be saved.")


func step() -> Dictionary:
	return {} if is_over() else STEPS[at]


func is_over() -> bool:
	return at >= STEPS.size()


func go_on() -> void:
	at = mini(at + 1, STEPS.size())
	keep()


func start_over() -> void:
	at = 0
	grades.clear()
	choices.clear()
	keep()


## Takes down how an encounter ended.
func settle(encounter: EncounterState) -> void:
	var grade : String = encounter.outcome.get("grade", "miss")
	grades[encounter.problem.kind] = "again" if grade == "right" and encounter.again else grade


#region For the dialogue
func went(kind: String) -> String:
	return grades.get(kind, "miss")


func remember(what: String, choice: String) -> void:
	choices[what] = choice


func chose(what: String) -> String:
	return choices.get(what, "")
#endregion
