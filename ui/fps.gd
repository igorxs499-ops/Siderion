extends Label

var _elapsed: float = 0.25


func _process(delta: float) -> void:
	_elapsed += delta
	if _elapsed >= 0.25:
		_elapsed = 0.0
		text = "%d FPS" % Engine.get_frames_per_second()
