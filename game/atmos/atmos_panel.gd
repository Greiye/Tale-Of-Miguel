class_name AtmosPanel
extends EncounterPanel
## The written side of the Atmos encounters: the words, the readings, and the choices or the line to fill in.

const TITLES := { "sound": "Something is coming", "waves": "It's coming this way", "gate": "The master is on its way" }
const SETTLE := { "sound": "Put the shield there", "waves": "Fire", "gate": "Send it through" }
const ABOUT := {
	"sound": ["The unseen sound", "Something flies at you that you can't see. All you have is the sound of it, and a shield you can put in one place.",
			"Put on headphones, the right way round. Try the sounds below first, for as long as you like."],
	"waves": ["The late wave", "Two speakers stand at different distances. Their waves only stop what is coming when they arrive at the same moment.",
			"Work out how long the nearer one has to wait. Have paper or a calculator ready."],
	"gate": ["The loudness gate", "Every master has to fit under two bars: one for its loudness and one for its true peak. Too high, and it brings the gate down.",
			"Turn it down just enough. The limits are the ones Apple Music sets for Dolby Atmos."],
}

var choices : Array[Button] = []


func clear() -> void:
	super()
	choices.clear()


func show_ready() -> void:
	var p : Dictionary = scene.state.problem
	var column := _sheet(ABOUT[p.scene][0], 940)
	_add_class_label(column)
	column.add_child(Paper.label(ABOUT[p.scene][1], 27))
	column.add_child(Paper.label(ABOUT[p.scene][2], 27))
	if p.scene == "sound":
		var grid := GridContainer.new()
		grid.columns = 4
		column.add_child(grid)
		for called in p.about.ways:
			var button := Paper.button(AtmosMaker.WAYS[called][0], scene.hear.bind(called))
			button.add_theme_font_size_override("font_size", 22)
			button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			grid.add_child(button)
	_add_timer(column)
	_add_row(column, [["Go", scene.begin], ["Not now", scene.leave]], true)


func _class_label() -> String:
	return Course.called("atmos").label(scene.state.problem.kind)


func show_pause() -> void:
	_pause_page("Everything stands still, and so does the clock.", "Leave")


## This course has only one set of words so far.
func _add_more(_column: VBoxContainer) -> void:
	pass


func show_work() -> void:
	var state : AtmosState = scene.state
	var p := state.problem
	var column := _side_column()
	var head := HBoxContainer.new()
	column.add_child(head)
	head.add_child(_wide(Paper.label(TITLES[p.scene], 30, Paper.INK, true)))
	clock = _plain("", 34, true)
	head.add_child(clock)
	column.add_child(Paper.label("Slowed down, so you have time to work it out." if state.timer_on else "Slowed down, and it waits for you.", 20, Paper.FADED))
	column.add_child(Paper.label(p.words, 23))
	if p.facts:
		_add_facts(column, "Readings" if p.scene == "gate" else "Measured", p.facts)
	if AtmosMaker.has_number(p):
		_add_field(column, p.line.label, p.line.unit, state.draft, "a number")
		_add_keys(column)
		fields[0].grab_focus.call_deferred()
	else:
		_add_row(column, [["Hear it again", scene.hear_it], ["Compare: in front", scene.compare]])
		column.add_child(Paper.label("Comparing is fine. It then counts as practice.", 20, Paper.FADED))
		var grid := GridContainer.new()
		grid.columns = 2
		grid.add_theme_constant_override("h_separation", 10)
		grid.add_theme_constant_override("v_separation", 10)
		column.add_child(grid)
		for i in p.choices.size():
			grid.add_child(_choice(i, "%d   %s" % [i + 1, p.choices[i]]))
		var note := Paper.label("", 21, Paper.RUST)
		note.hide()
		column.add_child(note)
		notes.append(note)
	_add_row(column, [[SETTLE[p.scene], scene.settle], ["Pause", scene.pause]])
	show_mark()
	if choices:
		choices[maxi(state.chosen, 0)].grab_focus.call_deferred()


func _choice(i: int, words: String) -> Button:
	var button := Paper.button(words, scene.mark.bind(i))
	button.toggle_mode = true
	button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	button.add_theme_font_size_override("font_size", 23)
	for look in ["pressed", "hover_pressed"]:
		button.add_theme_stylebox_override(look, Paper.box(Color("c4d9ee"), Paper.INK, 5, 14))
	choices.append(button)
	return button


func show_mark() -> void:
	for i in choices.size():
		choices[i].set_pressed_no_signal(i == scene.state.chosen)
	if scene.state.chosen >= 0:
		for note in notes:
			note.hide()


func show_result(_coin_text: String, buttons: Array) -> void:
	var state : AtmosState = scene.state
	var p := state.problem
	var o := state.outcome
	var told := AtmosMaker.told(p, o)
	var column := _side_column()
	column.add_child(Paper.label(told[0], 36, Paper.MOSS if o.grade == "right" else Paper.RUST, true))
	_add_class_label(column)
	if o.answer != null:
		column.add_child(Paper.label("Your answer: %s" % ("%s %s" % [str(o.answer).trim_suffix(".0"), p.line.unit] if AtmosMaker.has_number(p) else p.choices[o.answer]), 25, Paper.INK, true))
	column.add_child(Paper.label(told[1], 26))
	if p.scene == "sound":
		_add_row(column, [["Hear it again", scene.hear_it]] + ([["Hear your answer", scene.hear.bind(p.about.ways[o.answer])]] if o.answer != null and o.grade != "right" else []))
	if o.grade == "right":
		column.add_child(HSeparator.new())
		column.add_child(Paper.label(p.says[-1], 22))
		column.add_child(Paper.label(p.slate[-1], 23, Paper.MOSS, true))
	column.add_child(HSeparator.new())
	var after := "You take nothing."
	if o.harm > 0:
		after = "You take %d. You can't get up again." % o.harm if state.is_down() else "You take %d, and have %d of 100 left." % [o.harm, roundi(state.health)]
	elif state.again:
		after = "You take nothing. It isn't counted, because you had just seen how."
	elif state.helped:
		after = "You take nothing. You compared, so it counts as practice."
	column.add_child(Paper.label(after, 25))
	_add_row(column, buttons, true)
