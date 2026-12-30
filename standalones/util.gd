extends Node
class_name Util


## Exponential decay function intended to replace
## the lerp function.
## Usage:
## [codeblock]
## # useful range is about [1,25], slow to fast
## var decay = 16
## func _process(dt: float) -> void:
##     a = exp_decay(a, b, decay, dt)
## [/codeblock]
## Source: Freya Holmer
static func exp_decay(a, b, decay, dt) -> float:
	return b + (a - b) * exp(-decay * dt)


## PixelSaver's preferred tween settings; faster than typing it out every time :D
## [br]It's a quintic, ease out, parallel tween.
static func return_default_tween(node_to_bind_to: Node) -> Tween:
	var t = node_to_bind_to.create_tween().set_trans(Tween.TRANS_QUINT)
	t.set_ease(Tween.EASE_OUT).set_parallel(true)
	return t
