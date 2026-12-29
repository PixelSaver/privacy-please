extends Node

enum States {
	START,
}
var state : States = States.START

const SettingsResource := preload("res://standalones/settings.gd")

var menu_manager: PixelMenuManager
## User preferences shared across scenes.
var settings: SettingsResource = SettingsResource.new()

## Loads preferences before the later autoloads initialize.
func _ready() -> void:
	var error := settings.load_from_disk()
	if error != OK:
		push_warning("Could not load settings: " + error_string(error))
