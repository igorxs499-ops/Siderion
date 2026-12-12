class_name SiderionCharacterRotationController
extends RefCounted

signal turned(direction: int)

const PIXELS_PER_DIRECTION: float = 31.0

var direction: int = 0

var _presented_step: int = 0
var _target_step: int = 0
var _drag_position: float = 0.0


func begin_drag() -> void:
	_target_step = _presented_step
	_drag_position = float(_presented_step)


func drag_by(pixels: float) -> void:
	_drag_position += pixels / PIXELS_PER_DIRECTION
	_target_step = roundi(_drag_position)


func advance_frame() -> void:
	if _presented_step == _target_step:
		return
	# Eventos de toque podem chegar juntos. Exiba cada pose intermediária em seu próprio quadro.
	_present(_presented_step + (1 if _target_step > _presented_step else -1))


func step(amount: int) -> void:
	_target_step = _presented_step + amount
	_drag_position = float(_target_step)
	_present(_target_step)


func _present(step_index: int) -> void:
	_presented_step = step_index
	var next: int = posmod(step_index, SiderionCharacterModelDefinition.DIRECTIONS)
	if next != direction:
		direction = next
		turned.emit(direction)
