class_name SaveManager
extends RefCounted

# Persistent progress saved to user://save.json.
# Static vars survive scene changes; file I/O makes it survive restarts.

const SAVE_PATH := "user://save.json"

static var unlocked_level: int = 1
static var _loaded: bool = false


static func load_progress() -> void:
	_loaded = true
	unlocked_level = 1
	if not FileAccess.file_exists(SAVE_PATH):
		return
	var file := FileAccess.open(SAVE_PATH, FileAccess.READ)
	if file == null:
		push_warning("SaveManager: could not open save file for reading")
		return
	var text := file.get_as_text()
	file.close()
	var parsed = JSON.parse_string(text)
	if typeof(parsed) != TYPE_DICTIONARY:
		push_warning("SaveManager: save file is not valid JSON, resetting to defaults")
		return
	var level = parsed.get("unlocked_level")
	# Accept only positive whole numbers.
	if (typeof(level) == TYPE_INT or typeof(level) == TYPE_FLOAT) \
			and level == floorf(float(level)) and level >= 1:
		unlocked_level = int(level)


static func mark_unlocked(level: int) -> void:
	_ensure_loaded()
	# Only ever raise progress; never overwrite with a lower level.
	if level > unlocked_level:
		unlocked_level = level
		_write_save()


static func has_progress() -> bool:
	_ensure_loaded()
	return unlocked_level > 1


static func reset_progress() -> void:
	unlocked_level = 1
	_loaded = true
	_write_save()


static func _ensure_loaded() -> void:
	if not _loaded:
		load_progress()


static func _write_save() -> void:
	var file := FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if file == null:
		push_error("SaveManager: could not open save file for writing")
		return
	file.store_string(JSON.stringify({"unlocked_level": unlocked_level}))
	file.close()
