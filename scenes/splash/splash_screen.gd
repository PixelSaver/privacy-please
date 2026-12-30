extends PixelMenu
class_name SplashScreen

var t: Tween


func start_anim() -> void:
	show()
	Log.todo("Implement cool intro anim")


func end_anim() -> void:
	hide()
	queue_free()
