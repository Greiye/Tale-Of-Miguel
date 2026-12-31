class_name FadingHelp
## Help that goes away as the player learns, topic by topic and in every course. A new topic is helped along step by step. Once it
## was right, the help waits until everything is done, and what is right then counts for the reviews (see Reviews).

## A miss brings the step-by-step help back, until the topic is right again. With false it stays away for good.
const BACK_AFTER_MISS := true


static func is_new(course: Course, topic: String) -> bool:
	return topic in course.topic_ids() and not topic in Reviews.faded(course)


## The topics that still get help step by step.
static func new_ones(course: Course) -> Array:
	return course.topic_ids().filter(func(topic): return is_new(course, topic))


## Takes what an answer showed, { topic: right or not }, with or without help. Leave out what doesn't count, such as an answer after
## running back. Returns { faded: [topic], back: [topic] }, for telling the player.
static func take(course: Course, judged: Dictionary) -> Dictionary:
	var told := { "faded": [], "back": [] }
	for topic in course.topic_ids():
		if not judged.has(topic):
			continue
		if judged[topic] and is_new(course, topic):
			told.faded.append(topic)
		elif not judged[topic] and BACK_AFTER_MISS and not is_new(course, topic):
			told.back.append(topic)
	if told.faded or told.back:
		Reviews.set_faded(course, Reviews.faded(course).filter(func(topic): return not topic in told.back) + told.faded)
	return told
