extends RefCounted
## Remembers the age group, levels, stars and animal. They are stored only on this device.

const DEFAULT_PATH := "user://progress.cfg"
const SECTION := "progress"


## Returns `fallback` when nothing sensible was saved.
static func load_number(key: String, fallback: int, path := DEFAULT_PATH) -> int:
	var file := ConfigFile.new()
	if file.load(path) != OK:
		return fallback
	var value: Variant = file.get_value(SECTION, key, fallback)
	return value if value is int and value >= 0 else fallback


## Forgets everything, like a new installation.
static func clear(path := DEFAULT_PATH) -> void:
	if FileAccess.file_exists(path):
		DirAccess.remove_absolute(path)


## Saves these values and keeps all others.
static func save(values: Dictionary, path := DEFAULT_PATH) -> void:
	var file := ConfigFile.new()
	file.load(path)  # A missing file is fine.
	for key: String in values:
		file.set_value(SECTION, key, values[key])
	var error := file.save(path)
	if error != OK:
		push_warning("Could not save progress: " + error_string(error))
