@tool
class_name Tweenable
extends Node

enum Mode {
	GLOBAL_POSITION,
	LOCAL_POSITION,
	OFFSET_TRANSFORM_POSITION,
	OFFSET_TRANSFORM_POSITION_RATIO,
}
@export_range(0.0, 1.0, .0001) var tween_value: float = 0.0:
	set(val):
		tween_value = clampf(val, 0.0, 1.0)
		apply(tween_value)

## Mode that the tweenable uses
@export var tween_mode: Mode = Mode.OFFSET_TRANSFORM_POSITION
@export var direction := Vector2.ZERO
@export var from_to := Vector2(0., 100.)
@export var use_local_transform := false
## Offset transform pivot for parent
@export var ot_pivot_ratio := Vector2(0.5, 0.5)
@export_tool_button("Regrab Editor Parent") var regrab_action = _regrab_editor_parent
@export_tool_button("Randomize distance") var randomize_action = _randomize_distance
@export var randomized_range := Vector2(0, 100)
var parent: Control
var original_local_position := Vector2.ZERO
var original_global_position := Vector2.ZERO


func _validate_property(property: Dictionary) -> void:
	match property.name:
		"ot_pivot_ratio":
			if _is_offset_transform():
				property.usage &= ~PROPERTY_USAGE_EDITOR


func _regrab_editor_parent() -> void:
	parent = get_parent() as Control
	if not is_instance_valid(parent):
		push_warning("Tweenable <%s> could not find it's parent, queue_free()ing" % self)
		queue_free()
	if _is_offset_transform():
		parent.offset_transform_enabled = true
		parent.offset_transform_pivot_ratio = ot_pivot_ratio
	original_local_position = parent.position


func _randomize_distance():
	from_to.y = randf_range(randomized_range.x, randomized_range.y)


func _is_offset_transform() -> bool:
	return (
		tween_mode == Mode.OFFSET_TRANSFORM_POSITION_RATIO
		or tween_mode == Mode.OFFSET_TRANSFORM_POSITION
	)


func _ready() -> void:
	_regrab_editor_parent()


func apply(t: float) -> void:
	if not parent or not is_instance_valid(parent):
		return
	var distance := lerpf(from_to.x, from_to.y, t)
	var offset = direction.normalized() * distance

	match tween_mode:
		Mode.GLOBAL_POSITION:
			parent.global_position = original_global_position + offset
		Mode.LOCAL_POSITION:
			if use_local_transform:
				offset = offset.rotated(parent.rotation)
			parent.position = original_local_position + offset
		Mode.OFFSET_TRANSFORM_POSITION:
			parent.offset_transform_position = offset
		Mode.OFFSET_TRANSFORM_POSITION_RATIO:
			parent.offset_transform_position_ratio = offset
