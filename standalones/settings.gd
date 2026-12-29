extends Resource
class_name Settings

const SAVE_PATH := "user://settings.cfg"
const AUDIO_SECTION := "audio"

## Audio bus volume overrides in decibels, keyed by bus name.
@export var audio_busses: Dictionary[StringName, float] = {}

## Updates an audio volume override in memory without writing to disk.
func store_audio_volume(bus_name: StringName, volume_db: float) -> void:
	audio_busses.set(bus_name, volume_db)

## Loads saved overrides. A missing file is normal on first launch.
func load_from_disk() -> Error:
	var config := ConfigFile.new()
	var error := config.load(SAVE_PATH)
	if error == ERR_FILE_NOT_FOUND:
		return OK
	if error != OK:
		return error

	audio_busses.clear()
	if config.has_section(AUDIO_SECTION):
		for bus_name in config.get_section_keys(AUDIO_SECTION):
			var value: Variant = config.get_value(AUDIO_SECTION, bus_name)
			if (value is float or value is int) and is_finite(float(value)):
				store_audio_volume(StringName(bus_name), float(value))
	return OK

## Writes settings to a temporary file before replacing the previous save.
func save_to_disk() -> Error:
	var config := ConfigFile.new()
	for bus_name in audio_busses:
		config.set_value(AUDIO_SECTION, String(bus_name), audio_busses[bus_name])

	var temp_path := SAVE_PATH + ".tmp"
	var error := config.save(temp_path)
	if error != OK:
		return error
	return DirAccess.rename_absolute(temp_path, SAVE_PATH)
