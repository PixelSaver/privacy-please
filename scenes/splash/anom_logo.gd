extends PixelMenu
#class_name NAME

@export var a: LineAnimateComponent
@export var n: LineAnimateComponent
@export var o: LineAnimateComponent
@export var slash: LineAnimateComponent
@export var slash_occlusion: LineAnimateComponent
@export var shadow: Tweenable
@export var m: LineAnimateComponent
var t: Tween


func _ready() -> void:
	start_anim()


func _input(event: InputEvent) -> void:
	if event.is_action_pressed("1") and OS.is_debug_build():
		start_anim()


func start_anim() -> void:
	if t and t.is_running():
		t.kill()
	t = default_tween().set_trans(Tween.TRANS_QUART)
	t.tween_method(show_letters, 0.0, 1.0, 2.0)


func end_anim() -> void:
	pass


func show_letters(amount: float) -> void:
	var phase := clampf(amount, 0.0, 1.0) * 5.0

	a.animation_progress = clampf(phase, 0.0, 1.0)
	n.animation_progress = clampf(phase - 1.0, 0.0, 1.0)
	o.animation_progress = clampf(phase - 2.0, 0.0, 1.0)

	var slash_progress := clampf(phase - 3.0, 0.0, 1.0)
	slash.animation_progress = slash_progress
	slash_occlusion.animation_progress = slash_progress
	shadow.tween_value = slash_progress

	m.animation_progress = clampf(phase - 4.0, 0.0, 1.0)
