@tool
extends Line2D
class_name CornerRoundLine

const HALF_PI := PI * 0.5
## x=left, y=top, z=right, w=bottom
@export var corners: Vector4 = Vector4.ZERO:
	set(val):
		corners = val
		if not Engine.is_editor_hint(): return
		update_points()
@export var corner_radius: float = 0.:
	set(val):
		corner_radius = val
		if not Engine.is_editor_hint(): return
		update_points()
@export_range(1, 64, 1) var corner_detail: int = 1:
	set(val):
		corner_detail = maxi(1, val)
		if not Engine.is_editor_hint(): return
		update_points()

func _ready() -> void:
	pass

func update_points() -> void:
	var out := PackedVector2Array()
	var left := corners.x
	var top := corners.y
	var right := corners.z
	var bottom := corners.w

	var max_radius := minf(right - left, bottom - top) * 0.5
	if max_radius <= 0.0:
		points = out
		return

	var radius := clampf(corner_radius, 0.0, max_radius)
	if radius == 0.0:
		out = PackedVector2Array([
			Vector2(left, top),
			Vector2(right, top),
			Vector2(right, bottom),
			Vector2(left, bottom),
			])
	else:
		var centers := [
			Vector2(right - radius, top + radius),
			Vector2(right - radius, bottom - radius),
			Vector2(left + radius, bottom - radius),
			Vector2(left +  radius, top + radius),
			]
		var detail := maxi(1, corner_detail)
		for corner in range(4):
			var center: Vector2 = centers[corner]
			var start_angle := (corner - 1) * HALF_PI
			for step in range(detail + 1):
				var angle := start_angle + HALF_PI * float(step) / detail
				var point := center + Vector2.from_angle(angle) * radius
				if out.is_empty() or not out[-1].is_equal_approx(point):
					out.append(point)
		if out[-1].is_equal_approx(out[0]):
			out.resize(out.size()-1)
	closed = true
	points = out


