extends RefCounted
## Remembers which level the child has reached. It is stored only on this device.

const DEFAULT_PATH := "user://progress.cfg"


static func load_level(path := DEFAULT_PATH) -> int:
	var file := ConfigFile.new()
	if file.load(path) != OK:
		return 1
	var level: Variant = file.get_value("progress", "level", 1)
	return maxi(level, 1) if level is int else 1


static func save_level(level: int, path := DEFAULT_PATH) -> void:
	var file := ConfigFile.new()
	file.set_value("progress", "level", level)
	var error := file.save(path)
	if error != OK:
		push_warning("Could not save progress: " + error_string(error))
