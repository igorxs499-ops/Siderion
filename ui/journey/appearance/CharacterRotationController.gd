class_name SiderionCharacterRotationController
extends RefCounted

signal turned(direction: int)

const PIXELS_PER_DIRECTION: float = 31.0

var direction: int = 0
var _drag_distance: float = 0.0


func begin_drag() -> void:
	_drag_distance = 0.0


func drag_by(pixels: float) -> void:
	_drag_distance += pixels
	var steps: int = int(_drag_distance / PIXELS_PER_DIRECTION)
	if steps != 0:
		_drag_distance -= float(steps) * PIXELS_PER_DIRECTION
		step(steps)


func step(amount: int) -> void:
	var next: int = posmod(direction + amount, SiderionCharacterModelDefinition.DIRECTIONS)
	if next == direction:
		return
	direction = next
	turned.emit(direction)
