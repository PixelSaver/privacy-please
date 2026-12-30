extends Node

enum States {
	START,
}
var state: States = States.START
var is_paused := false

const SettingsResource := preload("res://standalones/settings.gd")

var menu_manager: PixelMenuManager
## User preferences shared across scenes.
var settings: SettingsResource = SettingsResource.new()


## Loads preferences before the later autoloads initialize.
func _ready() -> void:
	var error := settings.load_from_disk()
	if error != OK:
		push_warning("Could not load settings: " + error_string(error))


enum Scene {
	SPLASH,
	START,
	MAIN,
}

var current_scene: Scene = Scene.START
var scenes: Dictionary[Scene, String] = {
	Scene.SPLASH: "res://scenes/proto-cutscene/proto_cutscene_screen.tscn",
	# Scene.START: "res://scenes/start/start_screen.tscn",
	# Scene.MAIN: "res://scenes/main.tscn",
	# Scene.CUTSCENE: "res://scenes/cutscene/cutscene_screen.tscn",
	# Scene.CREDITS: "res://scenes/.ts",
}


func get_scene(scene: Scene) -> PackedScene:
	if scenes.has(scene):
		var packed := ResourceLoader.load(scenes.get(scene)) as PackedScene
		if packed != null:
			return packed
	print("Failed to get scene #(%s) <%s>" % [scene, Scene.keys()[scene]])
	return null


var current_scene_node: Node = null


## Go to scene adds the scene to the root's children, while
## [code]queue_free()[/code]'ing the current_scene
func go_to_scene(scene_id: Scene, autostart: bool = true) -> Node:
	var tree := get_tree()
	var outgoing = current_scene_node
	if not is_instance_valid(outgoing):
		outgoing = tree.current_scene

	current_scene = scene_id
	var incoming = get_scene(scene_id).instantiate()
	tree.root.add_child(incoming)
	tree.current_scene = incoming

	if is_instance_valid(outgoing) and not outgoing.is_queued_for_deletion():
		# end_anim() can itself request this transition.
		outgoing.queue_free()

	if autostart and incoming is PixelMenu:
		incoming.start_anim()
	return incoming
