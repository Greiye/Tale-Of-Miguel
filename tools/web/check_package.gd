extends SceneTree
## Opens every scene, script and resource in a finished package, so that something left out by mistake is noticed here and
## not by the player. build_web.ps1 looks through what this prints for errors.

var opened : int = 0


func _initialize() -> void:
	_open("res://game/")
	# Cogito also comes with things for its own demo, which are left out on purpose.
	_open("res://addons/cogito/", ".gd")
	_open("res://addons/cogito/EasyMenus/")
	_open("res://addons/cogito/InventoryPD/UiScenes/")
	print("OPENED %d" % opened)
	quit()


func _open(folder: String, only: String = "") -> void:
	for entry in ResourceLoader.list_directory(folder):
		if entry.ends_with("/"):
			_open(folder + entry, only)
		elif entry.ends_with(only) and ResourceLoader.exists(folder + entry):
			opened += 1
			if load(folder + entry) == null:
				printerr("SCRIPT ERROR: can't open ", folder + entry)
