class_name EncounterState
extends RefCounted
## Where an encounter stands, and the rules every one of them shares: the slowed clock, health, pausing, running back and saving.
## Knows nothing about cameras, buttons or what is asked. Each kind of encounter builds on it and settles its own answers.

const READY := "ready" ## Nothing has started yet.
const WORK := "work" ## Something is on its way, slowed down, while the player works.
const DONE := "done"

const HEALTH := 100.0
## Without a timer it drifts this slowly, and waits here, just short of the end.
const DRIFT_SECONDS := 1500.0
const DRIFT_END := 0.94

var phase : String = WORK
var problem : Dictionary = {}
## What came of the answer. "grade" is "right" when nothing is left to learn from it.
var outcome : Dictionary = {}
## The choice that is marked, or -1.
var chosen : int = -1
var health : float = HEALTH
## How much of the slowed part is over, from 0 to 1. Whatever is on its way is the clock.
var progress : float = 0.0
var timer_on : bool = true
var minutes : float = 5.0
var paused : bool = false
## This try comes after running back. The working was just shown, so it earns nothing, but a miss still costs.
var again : bool = false

## The timer last used in each encounter, as long as the game runs: [on, minutes].
static var _timers : Dictionary = {}


func begin() -> void:
	if phase == READY:
		phase = WORK


#region The clock
## Whether the clock runs in this phase.
func is_timed() -> bool:
	return phase == WORK


## Moves it on. Returns true at the moment the time is up without an answer.
func advance(seconds: float) -> bool:
	if paused or not is_timed():
		return false
	if not timer_on:
		progress = maxf(progress, minf(progress + seconds / DRIFT_SECONDS, DRIFT_END))
		return false
	progress = minf(progress + seconds / (minutes * 60.0), 1.0)
	if progress < 1.0:
		return false
	_time_up()
	return true


## Settles it without an answer.
func _time_up() -> void:
	pass


func seconds_left() -> float:
	return (1.0 - progress) * minutes * 60.0


## Changing the length changes how slowly it moves. Where it is, and all its numbers, stay the same.
func set_timer(on: bool, length: float) -> void:
	timer_on = on
	minutes = clampf(length, 1.0, 15.0)


func keep_timer(where: String) -> void:
	_timers[where] = [timer_on, minutes]


func usual_timer(where: String) -> void:
	if _timers.has(where):
		set_timer(_timers[where][0], _timers[where][1])
#endregion


#region Health
func hurt(harm: float) -> void:
	health = maxf(health - harm, 0.0)


func is_down() -> bool:
	return health <= 0.0


## Whether anybody can get hurt, so the bars are worth showing.
func has_stakes() -> bool:
	return true
#endregion


#region Running back
func is_right() -> bool:
	return outcome.get("grade", "") == "right"


## Something went wrong, and there is still somebody standing who could try it again.
func can_rewind() -> bool:
	return phase == DONE and not is_right() and not is_down()


## Back to the start of the same one, with the same numbers and the whole of the clock. Health stays as it is.
func rewind() -> void:
	if not can_rewind():
		return
	again = true
	_back_to_start()
	progress = 0.0
	outcome = {}
	paused = false


## Puts back whatever else belongs to a try. "outcome" still tells how it went.
func _back_to_start() -> void:
	phase = WORK
#endregion


#region Saving
## The names of everything that has to be in a save.
func _kept() -> Array:
	return []


func to_dict() -> Dictionary:
	var kept := {}
	for key in _kept():
		kept[key] = _copy(get(key))
	return kept


## Takes over what was saved. What an older save doesn't have stays as it is.
func fill(kept: Dictionary) -> void:
	for key in _kept():
		if kept.has(key):
			set(key, _copy(kept[key]))


static func _copy(value: Variant) -> Variant:
	return value.duplicate(true) if value is Dictionary or value is Array else value
#endregion
