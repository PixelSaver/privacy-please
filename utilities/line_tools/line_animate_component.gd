@tool
extends Node
class_name LineAnimateComponent

const STYLE_PROPERTIES := [
	&"width",
	&"width_curve",
	&"default_color",
	&"gradient",
	&"texture",
	&"texture_mode",
	&"joint_mode",
	&"begin_cap_mode",
	&"end_cap_mode",
	&"sharp_limit",
	&"round_precision",
	&"antialiased",
	&"material",
]
@export_range(0., 1.) var animation_progress: float = 0.0:
	set(val):
		var potential = clampf(val, 0.0, 1.0)
		if is_equal_approx(animation_progress, potential):
			return
		animation_progress = potential
		update_line(animation_progress)
@export_tool_button("Force bake line") var bake_line_action = bake_line
var line: Line2D
var animated_line: Line2D
var full_points: PackedVector2Array
var segment_lengths := PackedFloat64Array()
var full_closed := false
var total_length := 0.0


func _ready() -> void:
	line = get_parent() as Line2D
	if line == null:
		Log.warn("LineAnimateComponent failed to find line, parent")
		if not Engine.is_editor_hint():
			queue_free()
		return
	if not line.is_node_ready():
		await line.ready
	bake_line()


func bake_line() -> void:
	full_points = line.points
	full_closed = line.closed
	total_length = 0.0
	segment_lengths.clear()
	var count := full_points.size()
	if count >= 2:
		var segment_count := count if full_closed else count - 1
		for i in range(segment_count):
			var length := full_points[i].distance_to(segment_end(i))
			segment_lengths.append(length)
			total_length += length

	ensure_preview()
	copy_line_style()
	update_line(animation_progress)


func copy_line_style() -> void:
	for property in STYLE_PROPERTIES:
		animated_line.set(property, line.get(property))
	# if Engine.is_editor_hint():
	# 	animated_line.self_modulate = Color("#3DBDE090")


func ensure_preview() -> void:
	if is_instance_valid(animated_line):
		return

	animated_line = Line2D.new()
	line.add_child(animated_line, false, Node.INTERNAL_MODE_BACK)

	if not Engine.is_editor_hint():
		line.self_modulate.a = 0.0


func _exit_tree() -> void:
	if is_instance_valid(animated_line):
		animated_line.queue_free()
	if is_instance_valid(line):
		line.self_modulate.a = 1.0


func segment_end(i: int) -> Vector2:
	return full_points[(i + 1) % full_points.size()]


func update_line(t: float) -> void:
	if not is_instance_valid(animated_line):
		return
	var complete := t >= 1.0
	animated_line.visible = not complete
	line.self_modulate.a = 1.0 if complete else 0.0
	if complete:
		return
	animated_line.closed = false

	if t <= 0.0 or total_length <= 0.0:
		animated_line.clear_points()
		return

	var visible_points := PackedVector2Array()
	visible_points.append(full_points[0])
	var remaining := t * total_length

	for i in range(segment_lengths.size()):
		var length := segment_lengths[i]
		if length <= 0.0:
			continue
		var endpoint := segment_end(i)
		if remaining <= length:
			visible_points.append(full_points[i].lerp(endpoint, remaining / length))
			break
		visible_points.append(endpoint)
		remaining -= length
	animated_line.points = visible_points
