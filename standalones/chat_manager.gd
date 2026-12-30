extends Node

const MINUTES_PER_DAY := 1440
signal message_received(
	conversation_id: StringName,
	message: DialogueLine,
)
signal minute_changed(time: Vector3i)
signal day_started(day: int)
@export var db: ChatDatabase
## Length of in game hour in real world seconds
@export_range(1, 3600, 1) var length_of_hour := 60
## Game clock recorded in in game hours.
var game_clock := 0.0
## History of chat id's with string arrays
var history: Dictionary[StringName, Array] = {}
var schedule: Dictionary[int, Array] = {}
var last_minute := -1
## whether or not the chat manager is running game clock and days
var running := false
## whether or not chat manager is loading a new day
var advancing := false


func _ready() -> void:
	SignalBus.restart.connect(_on_reset)
	if OS.is_debug_build():
		self.message_received.connect(_debug_message)


func _debug_message(id: StringName, line: DialogueLine):
	Log.pr("[%s] [%s] %s: %s" % [line.get_tag_value("at"), id, line.character, line.text])


func _on_reset() -> void:
	game_clock = 0.0
	running = false
	last_minute = -1
	history.clear()
	schedule.clear()


func start() -> void:
	if db == null:
		Log.err("ChatManager has no database assigned")
		return
	_on_reset()

	for id in get_conversation_ids():
		history[id] = []

	await _advance_to(0)
	running = true


#region Useful API


func get_conversation_ids() -> Array[StringName]:
	return db.conversations.keys()


func get_dialogue(id: StringName) -> DialogueResource:
	if not db.conversations.has(id):
		Log.err("No dialogue found for conversation <%s>." % id)
		return null
	return db.conversations.get(id)


func get_history(id: StringName) -> Array[DialogueLine]:
	return history.get(id, []).duplicate() as Array[DialogueLine]


func _process(delta: float) -> void:
	if not running or advancing or Global.is_paused:
		return
	game_clock += delta / length_of_hour
	var minute := floori(game_clock * 60.)
	if minute <= last_minute:
		return

	advancing = true
	await _advance_to(minute)
	advancing = false


func get_time_vector() -> Vector3i:
	var total_minutes := floori(game_clock * 60.)
	var day := floori(total_minutes / 1440.)
	var hour := floori(total_minutes / 60.) % 24
	var minute := total_minutes % 60
	return Vector3i(day, hour, minute)


#endregion

#region Interal logic


func _load_day(day: int) -> void:
	schedule.clear()
	var cue := "day_%d" % (day + 1)
	for id in get_conversation_ids():
		var dialogue = get_dialogue(id)
		if dialogue == null:
			continue
		if not dialogue.cues.has(cue):
			continue
		await _load_conversation(id, dialogue, cue, day)
	day_started.emit(day)


func _load_conversation(
	id: StringName,
	dialogue: DialogueResource,
	cue: String,
	day: int,
) -> void:
	var line := await dialogue.get_next_dialogue_line(cue, [], DMConstants.MutationBehaviour.Skip)
	while line != null:
		_schedule_message(id, line, day)
		line = await dialogue.get_next_dialogue_line(
			line.next_id, [], DMConstants.MutationBehaviour.Skip
		)


func _schedule_message(id: StringName, line: DialogueLine, day: int) -> void:
	if not line.has_tag("at"):
		Log.warn("Missing timestamp in <%s>: %s" % [id, line.text])
		return
	var time := line.get_tag_value("at")
	var minute := parse_time(time)
	if minute < 0:
		Log.err('Invalid timestamp "%s" in <%s>' % [time, id])
		return

	var timestamp := day * MINUTES_PER_DAY + minute

	if not schedule.has(timestamp):
		schedule[timestamp] = []

	schedule[timestamp].append({"id": id, "line": line})


func parse_time(time_str: String) -> int:
	var parts := time_str.split(":")
	if parts.size() != 2:
		return -1
	if not parts[0].is_valid_int() or not parts[1].is_valid_int():
		return -1
	var hour := parts[0].to_int()
	var minute := parts[1].to_int()

	if hour < 0 or hour >= 24 or minute < 0 or minute >= 60:
		return -1
	return hour * 60 + minute


func _advance_to(target: int) -> void:
	while last_minute < target:
		last_minute += 1
		if last_minute % MINUTES_PER_DAY == 0:
			var day := floori(last_minute / 1440.)
			await _load_day(day)

		deliver_messages(last_minute)
		minute_changed.emit(get_time_vector())


## sends the notif for all messages in a given minute
func deliver_messages(minute: int) -> void:
	if not schedule.has(minute):
		return
	for entry in schedule[minute]:
		history[entry.id].append(entry.line)
		message_received.emit(entry.id, entry.line)
	schedule.erase(minute)

#endregion
