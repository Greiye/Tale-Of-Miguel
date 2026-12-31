extends OptionButton
## "Words" in the options, of the main menu and of the market's pause menu. Takes effect and is kept at once.


func _ready() -> void:
	for value in SpellOptions.WORDS:
		add_item(SpellOptions.WORDS[value])
	_show()
	visibility_changed.connect(_show)
	item_selected.connect(func(i): SpellOptions.put("words", SpellOptions.WORDS.keys()[i]))


func _show() -> void:
	select(SpellOptions.WORDS.keys().find(SpellOptions.of("words")))
