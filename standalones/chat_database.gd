@tool
extends Resource
class_name ChatDatabase

@export_dir var directory: String
@export var conversations: Dictionary[StringName, DialogueResource] = {}

@export_tool_button("Refresh Conversations", "Reload") var refresh_button := refresh


func refresh() -> void:
	if not Engine.is_editor_hint():
		return
	if directory.is_empty():
		return

	var entries: Dictionary[StringName, DialogueResource] = {}
	var files := ResourceLoader.list_directory(directory)
	files.sort()

	for file in files:
		if file.get_extension() != "dialogue":
			continue
		var path := directory.path_join(file)
		var dialogue = ResourceLoader.load(path) as DialogueResource
		if dialogue == null:
			Log.err("Failed to load conversation at path: %s" % path)
			return

		var id := StringName(file.get_basename())
		entries[id] = dialogue

	conversations = entries
	emit_changed()
	notify_property_list_changed()
	if not resource_path.is_empty():
		var err := ResourceSaver.save(self)
		if err != OK:
			Log.err("Failed to save database: %s" % error_string(err))

	Log.pr("Registered %d conversations." % conversations.size())
