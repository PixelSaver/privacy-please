extends Control
class_name ChatDisplay

@export var message_parent: Control
@export var message_bubble: PackedScene


func _ready() -> void:
	ChatManager.message_received.connect(_on_message)


func _on_message(id: StringName, _m: DialogueLine) -> void:
	display_history(ChatManager.get_history(id))


func display_history(history: Array) -> void:
	for message: DialogueLine in history:
		var inst := message_bubble.instantiate() as ChatMessage
		if not is_instance_valid(inst):
			Log.err("Message bubble instantiation failed")
			continue

		inst.set_message(message, "0:0")
