class_name AtmosMaker
## Makes the encounters of the Atmos course: the numbers, the words, what an answer leads to, and how it is worked out.
## Plain values only. AtmosState keeps the rules, and the stages show what outcome() says.
##
## A problem: { kind, scene, form, seed, words, facts: [[what, value]], choices, whys, right, line, says, slate, about }.
## "line" is { label, unit, answer, low, high, limits } when a number is asked for. An answer is the index of a choice or a number.
## Nothing depends on luck, and nothing here needs a story: the setting of the game is still open.

const KINDS := ["bearing", "height", "delay", "limits"]
const SCENE_OF := { "bearing": "sound", "height": "sound", "delay": "waves", "limits": "gate" }

## By scene. Hearing differs from person to person, so a mistake by ear costs less than one in a calculation.
const HARM := {
	"sound": { "right": 0, "near": 10, "miss": 20 },
	"waves": { "right": 0, "near": 20, "miss": 40 },
	"gate": { "right": 0, "near": 10, "miss": 40 },
}

## Metres per second, in air at about 20 °C.
const SOUND := 343.0
## Samples per millisecond at 48 kHz.
const PER_MS := 48.0
## Apple Music's limits for an Atmos master: integrated loudness in LKFS, true peak in dBTP.
const LOUDEST := -18.0
const HIGHEST := -1.0

## [name, azimuth to the left, elevation]. The clips in sound/ have the same keys.
const WAYS := {
	"front": ["In front", 0, 0],
	"left": ["To the left", 90, 0],
	"right": ["To the right", 270, 0],
	"back": ["Behind", 180, 0],
	"above": ["Straight above", 0, 90],
	"top_front_left": ["High, front left", 45, 45],
	"top_front_right": ["High, front right", 315, 45],
	"top_back_left": ["High, back left", 135, 45],
	"top_back_right": ["High, back right", 225, 45],
}


static func make(kind: String, seed_number: int) -> Dictionary:
	var rng := RandomNumberGenerator.new()
	rng.seed = hash(["atmos", kind, seed_number])
	var p := { "kind": kind, "scene": SCENE_OF[kind], "form": "", "seed": seed_number, "words": "", "facts": [], "choices": [], "whys": [],
			"right": -1, "line": {}, "says": [], "slate": [], "about": {} }
	match kind:
		"bearing": _sound(p, rng, ["front", "left", "right", "back"])
		"height":
			if rng.randf() < 0.5:
				_sound(p, rng, ["top_front_left", "top_front_right", "top_back_left", "top_back_right"])
			else:
				_sound(p, rng, ["above", "front", "back", ["left", "right"][rng.randi() % 2]])
		"delay": _delay(p, rng)
		"limits": _limits(p, rng)
	return p


static func has_number(p: Dictionary) -> bool:
	return not p.line.is_empty()


## Something that can't be done costs nothing. Returns an empty text when it can.
static func problem_with(p: Dictionary, text: String) -> String:
	var written := AtmosAnswer.read(text)
	if written.problem:
		return written.problem
	if written.value < p.line.low or written.value > p.line.high:
		return p.line.limits
	return ""


## What an answer leads to. "answer" is null when the time ran out: { answer, grade, timed_out, harm } and what the scene shows.
static func outcome(p: Dictionary, answer: Variant) -> Dictionary:
	var o := { "answer": answer, "timed_out": answer == null, "grade": "miss" }
	if answer != null:
		match p.scene:
			"sound":
				o.grade = "right" if answer == p.right else ("near" if same_side(p.about.ways[answer], p.about.ways[p.right]) else "miss")
			"waves":
				o.off = answer - p.line.answer
				o.grade = "right" if absf(o.off) <= p.about.within else ("near" if absf(o.off) <= p.about.close else "miss")
			"gate":
				var over : float = answer - p.line.answer
				o.passes = over >= -0.000001
				o.grade = "miss" if not o.passes else ("right" if over <= 0.050001 else "near")
	if p.scene == "gate" and answer == null:
		o.passes = false
	o.harm = HARM[p.scene][o.grade]
	return o


static func signed(value: float) -> String:
	return ("−" if value < 0.0 else "+" if value > 0.0 else "") + "%.1f" % absf(value)


## A level, which has no plus.
static func level(value: float) -> String:
	return ("−" if value < 0.0 else "") + "%.1f" % absf(value)


static func _step(p: Dictionary, says: String, slate: String) -> void:
	p.says.append(says)
	p.slate.append(slate)


#region By ear
## Where a direction points: x to the right, y up, z backwards.
static func way(called: String) -> Vector3:
	var turn := deg_to_rad(WAYS[called][1])
	var up := deg_to_rad(WAYS[called][2])
	return Vector3(-sin(turn) * cos(up), sin(up), -cos(turn) * cos(up))


## Both ears get the same difference from directions that lie equally far to one side. Those are the ones people mix up.
static func same_side(a: String, b: String) -> bool:
	return absf(way(a).x - way(b).x) < 0.1


static func _sound(p: Dictionary, rng: RandomNumberGenerator, ways: Array) -> void:
	p.right = rng.randi() % ways.size()
	var it : String = ways[p.right]
	p.form = "tops" if "top_front_left" in ways else ("over" if "above" in ways else "flat")
	p.about = { "ways": ways }
	p.choices = ways.map(func(w): return WAYS[w][0])
	p.words = "Something is coming that you can't see, but you can hear it. You look straight ahead. Listen on headphones, and put the shield on the side it comes from."
	p.whys = ways.map(func(w): return "" if w == it else _why(w, it))
	_step(p, "First left or right: which ear is louder, and which hears it first? With no difference, it lies on the line that runs in front, above and behind.",
			"More in the left ear" if way(it).x < -0.1 else "More in the right ear" if way(it).x > 0.1 else "The same in both ears")
	if p.form == "flat":
		_step(p, "Then front or back. The outer ear shades what comes from behind, so there the high end is duller. In front it is clearer.",
				{ "front": "Clear high end → in front", "back": "Duller high end → behind" }.get(it, "Far to one side → no question here"))
	else:
		_step(p, "Then the height. The folds of the outer ear change the colour of the high end with the angle. Go by how the tone compares with a sound in front, not by loudness.",
				"Elevation %d°" % WAYS[it][2])
	_step(p, "In a mix, this is a panner position: an angle around you, the azimuth, and an angle up, the elevation.",
			"%s: azimuth %s, elevation %d°" % [WAYS[it][0], _azimuth(it), WAYS[it][2]])


static func _azimuth(called: String) -> String:
	var turn : int = WAYS[called][1]
	if turn in [0, 180]:
		return "%d°" % turn
	return "%d° left" % turn if turn < 180 else "%d° right" % (360 - turn)


static func _why(chosen: String, it: String) -> String:
	if same_side(chosen, it):
		return "Left and right were fine. Both of these sound equally far to one side, and only the tone tells them apart. It came from: %s." % WAYS[it][0].to_lower()
	return "It came from: %s. Compare the two ears first." % WAYS[it][0].to_lower()
#endregion


#region Two speakers, one moment
static func _delay(p: Dictionary, rng: RandomNumberGenerator) -> void:
	var near := rng.randi_range(16, 28)
	var apart := rng.randi_range(4, 20)
	var far := near + apart
	var on_left := rng.randf() < 0.5
	p.form = "ms" if rng.randf() < 0.65 else "samples"
	var ms := apart / 10.0 / SOUND * 1000.0
	var samples : bool = p.form == "samples"
	p.about = { "near": near / 10.0, "far": far / 10.0, "on_left": on_left, "ms": ms, "samples": samples,
			"within": 5.0 if samples else 0.1, "close": 24.0 if samples else 0.5 }
	var side := "left" if on_left else "right"
	p.words = "Both speakers fire at the same moment, but the %s one stands nearer. Two waves that arrive together stop what is coming. One after the other, they don't. Delay the nearer speaker so that both arrive as one." % side
	p.facts = [["Left speaker", "%.1f m" % ((near if on_left else far) / 10.0)], ["Right speaker", "%.1f m" % ((far if on_left else near) / 10.0)], ["Speed of sound", "343 m/s"]]
	if samples:
		p.facts.append(["Sample rate", "48 kHz"])
	p.line = { "label": "Delay for the %s speaker" % side, "unit": "samples" if samples else "ms", "answer": ms * PER_MS if samples else ms,
			"low": 0.0, "high": 2400.0 if samples else 50.0, "limits": "The delay goes from 0 to 2400 samples." if samples else "The delay goes from 0 to 50 ms." }
	_step(p, "Only the difference in distance matters. The rest of the way is the same for both.", "%.1f m − %.1f m = %.1f m" % [far / 10.0, near / 10.0, apart / 10.0])
	_step(p, "Time is distance divided by speed. Times 1000 makes milliseconds of seconds. That's about 2.9 ms for each metre.", "%.1f ÷ 343 × 1000 = %.2f ms" % [apart / 10.0, ms])
	if samples:
		_step(p, "At 48 kHz there are 48 samples in each millisecond.", "%.2f × 48 = %d samples" % [ms, roundi(ms * PER_MS)])
#endregion


#region Loudness and true peak
static func _limits(p: Dictionary, rng: RandomNumberGenerator) -> void:
	# In tenths of a decibel over the limits, so nothing gets rounded.
	var loud : int
	var peak : int
	var dice := rng.randf()
	if dice < 0.45:
		p.form = "loud"
		loud = rng.randi_range(8, 60)
		peak = rng.randi_range(-20, mini(loud - 4, 12))
	elif dice < 0.85:
		p.form = "peak"
		peak = rng.randi_range(5, 25)
		loud = rng.randi_range(-40, peak - 4)
	else:
		p.form = "clear"
		loud = rng.randi_range(-30, 0)
		peak = rng.randi_range(-20, 0)
	var cut := maxi(maxi(loud, peak), 0) / 10.0
	p.about = { "loud": loud / 10.0, "peak": peak / 10.0 }
	p.words = "The gate lets a master through when both readings are at or below their limits. Turning the whole mix down by 1 dB lowers both by 1 dB. What is the smallest cut that gets this one through? If it already passes, write 0."
	p.facts = [["Integrated loudness", "%s LKFS" % level(LOUDEST + loud / 10.0)], ["Loudest allowed", "%s LKFS" % level(LOUDEST)],
			["True peak", "%s dBTP" % level(HIGHEST + peak / 10.0)], ["Highest allowed", "%s dBTP" % level(HIGHEST)]]
	p.line = { "label": "Turn it down by", "unit": "dB", "answer": cut, "low": 0.0, "high": 24.0, "limits": "Write the cut without a minus, from 0 to 24 dB." }
	_step(p, "How far is the loudness over its limit? Below zero means it has room to spare.", "%s − (%s) = %s dB" % [level(LOUDEST + loud / 10.0), level(LOUDEST), signed(loud / 10.0)])
	_step(p, "The same for the true peak.", "%s − (%s) = %s dB" % [level(HIGHEST + peak / 10.0), level(HIGHEST), signed(peak / 10.0)])
	_step(p, "One cut has to cure both, so the larger one decides." if cut > 0.0 else "Neither is over. At the limit still passes, so nothing has to change.", "Cut: %.1f dB" % cut)
#endregion


## A title and a line about how it went.
static func told(p: Dictionary, o: Dictionary) -> Array:
	if o.timed_out:
		return ["Too late", "It got here before there was an answer."]
	match p.scene:
		"sound":
			return { "right": ["You heard it", "The shield was on the right side."], "near": ["The right side, the wrong place", p.whys[o.answer]],
					"miss": ["It came from somewhere else", p.whys[o.answer]] }[o.grade]
		"waves":
			if o.grade == "right":
				return ["As one", "Both waves arrived together."]
			var unit : String = p.line.unit
			var off := "%d %s" % [roundi(absf(o.off)), unit] if p.about.samples else "%.1f %s" % [absf(o.off), unit]
			return ["Nearly together" if o.grade == "near" else "One after the other",
					"The nearer speaker came %s too %s.%s" % [off, "late" if o.off > 0.0 else "early", _slip(p, o.answer)]]
	if o.grade == "right":
		return ["Through the gate", "Both readings are within their limits, and nothing was given away."]
	if o.grade == "near":
		return ["Through, but too quiet", "It passes, but it is %.1f dB quieter than it had to be." % (o.answer - p.line.answer)]
	var left := []
	if p.about.loud - o.answer > 0.000001:
		left.append("the loudness is still %.1f dB over" % snappedf(p.about.loud - o.answer, 0.1))
	if p.about.peak - o.answer > 0.000001:
		left.append("the true peak is still %.1f dB over" % snappedf(p.about.peak - o.answer, 0.1))
	var line := " and ".join(left)
	return ["Turned away", line.left(1).to_upper() + line.substr(1) + "."]


## The usual mistakes with the delay, named when one of them was made.
static func _slip(p: Dictionary, answer: float) -> String:
	var ms := answer / PER_MS if p.about.samples else answer
	if absf(ms - p.about.far / SOUND * 1000.0) < 0.15 or absf(ms - p.about.near / SOUND * 1000.0) < 0.15:
		return " That was one speaker's whole travel time. Only the difference counts."
	if answer > 0.0 and absf(answer - p.about.ms / 1000.0) < 0.0006:
		return " That was in seconds."
	if p.about.samples and absf(answer - p.about.ms) < 0.5:
		return " That was in milliseconds, not in samples."
	return ""
