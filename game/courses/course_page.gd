class_name CoursePage
extends VBoxContainer
## What a course has to play, under a heading for each part of the class, with a line about what every entry practises. It fills one
## to three columns, as many as the window has room for. What doesn't fit can be scrolled, and the focus brings it into view.

const COLUMN := 500.0
const WIDEST := 580.0
## What the title above and the button below need.
const ROUND_IT := 270.0

## In the order they are listed, and the way back last.
var buttons : Array[Button] = []
var _sections : Array[VBoxContainer] = []
var _columns := HBoxContainer.new()
var _scroll := ScrollContainer.new()


## "make" makes the button for an entry.
func set_up(course: Course, make: Callable, back: Button) -> void:
	add_theme_constant_override("separation", 12)
	_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	_scroll.follow_focus = true
	add_child(_scroll)
	_columns.add_theme_constant_override("separation", 30)
	_columns.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var room := MarginContainer.new() # for the light around the chosen button
	room.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	room.add_theme_constant_override("margin_left", 8)
	room.add_child(_columns)
	_scroll.add_child(room)
	for part in course.parts + [{}]: # and what belongs to no part
		var its := course.entries.filter(func(entry): return course.part(entry.get("part", "")) == part)
		if its.is_empty():
			continue
		var section := VBoxContainer.new()
		section.add_theme_constant_override("separation", 1)
		_sections.append(section)
		if part:
			section.add_child(Gothic.label(course.part_heading(part), 25, Gothic.WARN if part.get("outside", false) else Gothic.GOLD, true))
		for entry in its:
			var button : Button = make.call(entry)
			buttons.append(button)
			section.add_child(button)
			if entry.get("practises", ""):
				var line := Gothic.label(entry.practises, 19, Gothic.SOFT)
				line.custom_minimum_size.y = 26
				line.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
				section.add_child(line)
				button.focus_entered.connect(func(): _scroll.ensure_control_visible.call_deferred(line))
	for section in _sections: # until it is known how many columns there is room for
		_columns.add_child(section)
	back.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	buttons.append(back)
	add_child(back)


## Shares the sections out for a window of this size. Returns how wide the page is.
func fit(window: Vector2) -> float:
	var room := window.x - 110.0
	var count := clampi(floori(room / COLUMN), 1, mini(3, _sections.size()))
	var wide := minf(WIDEST, (room - 30.0 * (count - 1)) / count)
	var focused := get_viewport().gui_get_focus_owner() if is_inside_tree() else null
	for section in _sections:
		if section.get_parent():
			section.get_parent().remove_child(section)
	for old in _columns.get_children(): # the empty columns
		_columns.remove_child(old)
		old.queue_free()
	var heights := _sections.map(func(section): return section.get_child_count() * 40.0 + 20.0)
	var share : float = heights.reduce(func(sum, one): return sum + one, 0.0) / count
	var column : VBoxContainer
	var full := 0.0
	for i in _sections.size():
		if column == null or (full + heights[i] / 2.0 > share and _columns.get_child_count() < count):
			column = VBoxContainer.new()
			column.custom_minimum_size.x = wide
			column.add_theme_constant_override("separation", 5)
			_columns.add_child(column)
			full = 0.0
		column.add_child(_sections[i])
		full += heights[i]
	var used := wide * _columns.get_child_count() + 30.0 * (_columns.get_child_count() - 1) + 24.0
	_scroll.custom_minimum_size = Vector2(used, 0)
	_set_height.call_deferred(window.y - ROUND_IT)
	if focused and is_ancestor_of(focused):
		focused.grab_focus.call_deferred()
	return used


func _set_height(most: float) -> void:
	for i in 3: # lines of text only know how tall they are once they have their width
		if not is_inside_tree():
			return
		_scroll.custom_minimum_size.y = minf(_columns.get_combined_minimum_size().y, most)
		await get_tree().process_frame
	if not is_inside_tree():
		return
	var focused := get_viewport().gui_get_focus_owner()
	_scroll.scroll_vertical = 0
	if focused and _columns.is_ancestor_of(focused):
		_scroll.ensure_control_visible(focused)
