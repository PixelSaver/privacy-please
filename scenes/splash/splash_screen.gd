extends PixelMenu
class_name SplashScreen

@export var anom_logo: PixelMenu
var t: Tween


func start_anim() -> void:
	show()
	anom_logo.start_anim()
	Log.todo("Implement cool intro anim")


func end_anim() -> void:
	hide()
	queue_free()
