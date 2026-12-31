class_name AtmosState
extends EncounterState
## The rules of one encounter of the Atmos course and where it stands. Knows nothing about cameras, buttons or sound.

var draft : String = ""
## The player compared it with a sound from a known place. That's fine, but then it counts as practice.
var helped : bool = false


func _init() -> void:
	phase = READY


static func start(kind: String, seed_number: int) -> AtmosState:
	var state := AtmosState.new()
	state.problem = AtmosMaker.make(kind, seed_number)
	return state


func _time_up() -> void:
	_settle(null)


func mark(choice: int) -> void:
	if phase == WORK and choice >= 0 and choice < problem.choices.size():
		chosen = choice


## Settles what is written or marked. Returns { problem } when there is nothing to judge yet, which costs nothing.
func settle() -> Dictionary:
	if phase != WORK:
		return {}
	if AtmosMaker.has_number(problem):
		var trouble := AtmosMaker.problem_with(problem, draft)
		if trouble:
			return { "problem": trouble }
		_settle(AtmosAnswer.read(draft).value)
	elif chosen < 0:
		return { "problem": "Mark one of them first." }
	else:
		_settle(chosen)
	return {}


func _settle(answer: Variant) -> void:
	outcome = AtmosMaker.outcome(problem, answer)
	hurt(outcome.harm)
	phase = DONE
	_tell_reviews()


## After running back nothing counts, because the answer was just shown.
func _tell_reviews() -> void:
	if again:
		return
	var course := Course.called("atmos")
	if outcome.grade != "right":
		Reviews.miss(course, problem.kind)
	elif helped:
		Reviews.practice(course, problem.kind)
	else:
		Reviews.right(course, problem.kind)


func _back_to_start() -> void:
	super()
	draft = ""
	chosen = -1
	helped = false


func _kept() -> Array:
	return ["phase", "problem", "draft", "chosen", "helped", "outcome", "health", "progress", "timer_on", "minutes", "again"]
