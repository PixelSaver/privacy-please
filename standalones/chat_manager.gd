extends Node

@export var db: ChatDatabase
## Length of in game hour in real world seconds
@export_range(1, 3600, 1) var length_of_hour := 60
## Game clock recorded in in game hours.
var game_clock := 0.0


func _ready() -> void:
	SignalBus.restart.connect(_on_reset)


func _on_reset() -> void:
	game_clock = 0.0


func get_conversation_ids() -> Array[StringName]:
	return db.conversations.keys()


func get_dialogue(id: StringName) -> DialogueResource:
	var res = db.conversations.get(id)
	if not is_instance_valid(res):
		Log.err("Asking for id <%s> fails to find a matching dialogue.")
		return null
	return res


func _process(delta: float) -> void:
	if Global.game_paused:
		return
	game_clock += delta / length_of_hour


func get_time_vector() -> Vector3:
	var total_minutes := floori(game_clock * 60.)
	var day := floori(total_minutes / 1440.)
	var hour := floori(total_minutes / 60.) % 24
	var minute := total_minutes % 60
	return Vector3(day, hour, minute)
