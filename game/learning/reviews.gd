class_name Reviews
## What the player knows in each course, kept between sessions for courses without a saved game of their own. Every course has
## its own part of the file, under its id, so two courses can both have a topic called "reading".

static var file : String = "user://reviews.cfg"
## By course id.
static var _open : Dictionary = {}
## By course id: the topics that were right and need no help step by step any more, see FadingHelp.
static var _faded : Dictionary = {}


static func of(course: Course) -> ReviewSchedule:
	if not _open.has(course.id):
		var schedule := ReviewSchedule.new()
		schedule.kinds = course.topic_ids()
		var kept := ConfigFile.new()
		if kept.load(file) == OK:
			schedule.load_dict({ "last_day": kept.get_value(course.id, "last_day", 0), "topics": kept.get_value(course.id, "topics", {}) })
		_open[course.id] = schedule
		_faded[course.id] = _read_faded(schedule, kept.get_value(course.id, "faded") if kept.has_section_key(course.id, "faded") else null)
	return _open[course.id]


static func faded(course: Course) -> Array:
	of(course)
	return _faded[course.id]


static func set_faded(course: Course, topics: Array) -> void:
	of(course)
	_faded[course.id] = topics
	_keep(course)


## Progress from before help could fade has no such list. There, a topic that moved up was right without help.
static func _read_faded(schedule: ReviewSchedule, kept: Variant) -> Array:
	return schedule.kinds.filter(func(topic): return topic in kept if kept is Array else schedule.is_met(topic) and schedule.topics[topic].box > 1)


## Right, without help.
static func right(course: Course, topic: String) -> void:
	if topic in course.topic_ids():
		of(course).right(topic)
		_keep(course)


## Right, but with help on the way. Nothing moves up, and what was due stays due.
static func practice(course: Course, topic: String) -> void:
	if topic in course.topic_ids():
		of(course).practice(topic)
		_keep(course)


static func miss(course: Course, topic: String) -> void:
	if topic in course.topic_ids():
		of(course).miss(topic)
		_keep(course)


## One line for the course's page: what to go over today, or when something comes back. "" as long as nothing was met.
static func line(course: Course) -> String:
	var schedule := of(course)
	if schedule.topics.is_empty():
		return ""
	var due := schedule.due()
	if due:
		return "To go over today: %s." % ", ".join(due.map(course.topic_title))
	var days := schedule.next_in()
	return "Nothing to go over today. Something comes back %s." % ("tomorrow" if days <= 1 else "in %d days" % days)


## Reads everything again the next time it's needed.
static func forget() -> void:
	_open.clear()
	_faded.clear()


## Written beside the old file first, so a crash can't leave half of one. A file that can't be read is put aside, not lost.
static func _keep(course: Course) -> void:
	var kept := ConfigFile.new()
	if FileAccess.file_exists(file) and kept.load(file) != OK:
		DirAccess.copy_absolute(file, file + ".damaged")
		kept = ConfigFile.new()
	var now := of(course).to_dict()
	for key in now:
		kept.set_value(course.id, key, now[key])
	kept.set_value(course.id, "faded", faded(course))
	if kept.save(file + ".new") == OK:
		DirAccess.rename_absolute(file + ".new", file)
