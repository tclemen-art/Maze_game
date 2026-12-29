extends RefCounted
## Remembers the level and the collected stars. They are stored only on this device.

const DEFAULT_PATH := "user://progress.cfg"


static func load_level(path := DEFAULT_PATH) -> int:
	return maxi(_load_number("level", 1, path), 1)


static func load_stars(path := DEFAULT_PATH) -> int:
	return maxi(_load_number("stars", 0, path), 0)


static func save(level: int, stars: int, path := DEFAULT_PATH) -> void:
	var file := ConfigFile.new()
	file.set_value("progress", "level", level)
	file.set_value("progress", "stars", stars)
	var error := file.save(path)
	if error != OK:
		push_warning("Could not save progress: " + error_string(error))


static func _load_number(key: String, fallback: int, path: String) -> int:
	var file := ConfigFile.new()
	if file.load(path) != OK:
		return fallback
	var value: Variant = file.get_value("progress", key, fallback)
	return value if value is int else fallback
