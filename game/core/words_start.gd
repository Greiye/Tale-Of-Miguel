extends Node
## Has the real-world words ready before anything is shown, also after the language was changed. See course_words.gd.


func _enter_tree() -> void:
	CourseWords.start()
	BlankWords.start()


func _notification(what: int) -> void:
	if what == NOTIFICATION_TRANSLATION_CHANGED:
		CourseWords.start()
