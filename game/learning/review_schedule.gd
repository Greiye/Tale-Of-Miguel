class_name ReviewSchedule
extends RefCounted
## Decides when each topic of a course comes back, in real calendar days. Which topics there are is up to the course.
## Ported from the spaced repetition block in Mike's study app (see THIRD_PARTY.md), with these changes: it follows topics
## instead of single exercises, it counts calendar days, a topic moves up at most once a day, and it never retires one.

## Days until the next review, per box. A right answer moves a kind up one box, a miss sends it to the first.
const GAPS := [0, 1, 3, 7, 16]
## Unaided right answers are needed on this many different days before a kind counts as known.
const DAYS_TO_KNOW := 3
## A right answer this soon after a miss doesn't count as a review.
const SETTLE_SECONDS := 600
const NEVER := -1000000

## New schedules start with this clock. Tests swap it.
static var usual_clock : GameClock = GameClock.new()

var clock : GameClock = usual_clock
## The topics this schedule keeps, in the order they are introduced.
var kinds : Array = []
## For each: { box, due, moved, days, miss, ok, missed_at }. "due", "moved" and "days" are day numbers.
var topics : Dictionary = {}
## The latest day this schedule has seen.
var last_day : int = NEVER


## Today's day number. If the computer clock was set back, everything stored moves back along with it.
func today() -> int:
	var day := clock.today()
	if day < last_day:
		var back := last_day - day
		for topic : Dictionary in topics.values():
			topic.due -= back
			topic.moved -= back
			topic.days = topic.days.map(func(d): return d - back)
	last_day = day
	return day


func is_met(topic: String) -> bool:
	return topics.has(topic)


## Puts a topic in the schedule the first time the player comes across it.
func meet(topic: String) -> void:
	if topic in kinds and not is_met(topic):
		topics[topic] = _new_card()


func _new_card() -> Dictionary:
	return { "box": 1, "due": today(), "moved": NEVER, "days": [], "miss": 0, "ok": 0, "missed_at": 0 }


## An unaided right answer. Returns "up" when the kind moved up, or "early" when it was only extra practice.
func right(topic: String) -> String:
	meet(topic)
	var card : Dictionary = topics[topic]
	var day := today()
	card.ok += 1
	card.missed_at = mini(card.missed_at, clock.now()) # in case the clock was set back
	if card.missed_at > 0 and clock.now() - card.missed_at < SETTLE_SECONDS:
		return "early"
	if not card.days.has(day):
		card.days.append(day)
		card.days = card.days.slice(-GAPS.size())
	if card.due > day or card.moved == day:
		return "early"
	card.box = mini(card.box + 1, GAPS.size())
	card.moved = day
	card.due = day + GAPS[card.box - 1]
	return "up"


## Right, but with help on the way. It doesn't move, and stays due.
func practice(topic: String) -> void:
	meet(topic)
	topics[topic].ok += 1


## A miss: back to the first box, due at once.
func miss(topic: String) -> void:
	meet(topic)
	var card : Dictionary = topics[topic]
	card.miss += 1
	card.box = 1
	card.due = today()
	card.days = []
	card.missed_at = clock.now()


## No miss, but the working was shown. A right answer straight afterwards doesn't count as one without help.
func was_shown(topic: String) -> void:
	meet(topic)
	topics[topic].missed_at = clock.now()


## Met, and nothing has to happen first.
func is_ready(topic: String) -> bool:
	return is_met(topic)


func is_known(topic: String) -> bool:
	return is_met(topic) and topics[topic].days.size() >= DAYS_TO_KNOW


## Kinds to go over today: lowest box first, then the longest overdue.
func due() -> Array:
	var day := today()
	var found := kinds.filter(func(topic): return is_ready(topic) and topics[topic].due <= day)
	found.sort_custom(func(a, b):
		var x : Dictionary = topics[a]
		var y : Dictionary = topics[b]
		if x.box != y.box:
			return x.box < y.box
		return x.due < y.due if x.due != y.due else kinds.find(a) < kinds.find(b))
	return found


## True when a right answer now would move this kind up.
func can_move(topic: String) -> bool:
	return is_ready(topic) and topics[topic].due <= today() and topics[topic].moved != today()


func days_until(topic: String) -> int:
	var day := today()
	var wait : int = topics[topic].due - day
	return maxi(wait, 1 if topics[topic].moved == day else 0)


## Days until the next kind can move up, or -1 when nothing is in the schedule.
func next_in() -> int:
	var waits := kinds.filter(is_ready).map(days_until)
	return -1 if waits.is_empty() else waits.min()


func to_dict() -> Dictionary:
	return { "last_day": last_day, "topics": topics.duplicate(true) }


## Reads a saved schedule. Anything unreadable is dropped or put within bounds.
func load_dict(saved: Variant) -> void:
	topics = {}
	last_day = NEVER
	if not saved is Dictionary or not saved.get("topics") is Dictionary:
		return
	last_day = _whole(saved.get("last_day"), NEVER)
	for topic in saved.topics:
		var card : Variant = saved.topics[topic]
		if topic in kinds and card is Dictionary:
			topics[topic] = _read_card(card)


func _read_card(card: Dictionary) -> Dictionary:
	return {
		"box": clampi(_whole(card.get("box"), 1), 1, GAPS.size()), "due": _whole(card.get("due"), 0),
		"moved": _whole(card.get("moved"), NEVER),
		"days": card.days.duplicate() if card.get("days") is Array else [],
		"miss": _whole(card.get("miss"), 0), "ok": _whole(card.get("ok"), 0),
		"missed_at": _whole(card.get("missed_at"), 0),
	}


static func _whole(value: Variant, otherwise: int) -> int:
	return int(value) if value is int or value is float else otherwise
