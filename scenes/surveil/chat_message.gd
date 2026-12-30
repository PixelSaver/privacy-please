extends MarginContainer
## Message display, meant to display one bubble
class_name ChatMessage

@export var label: Label
var message: DialogueLine
var timestamp: String


func set_message(m: DialogueLine, t: String) -> void:
	message = m
	timestamp = t
	label.text = message.text
