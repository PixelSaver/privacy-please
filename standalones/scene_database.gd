extends Node

const DEFAULT_SCENE = Scene.START
enum Scene {
	START,
	TWEENABLE_SHOWCASE,
}

var scenes: Dictionary[Scene, String] = {
	#Scene.START: "res://scenes/examples/start_screen.tscn",
	#Scene.TWEENABLE_SHOWCASE: "res://scenes/examples/tweenable_showcase.tscn",
}
func get_scene(scene:Scene) -> PackedScene:
	if not scenes.has(scene):
		print("Failed to get scene #(%s)")
		return null
	var inst = ResourceLoader.load(scenes.get(scene)) as PackedScene
	if inst == null:
		print("Failed to get scene #(%s)")
		return null
	return inst
	
