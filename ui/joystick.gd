class_name StageJoystick
extends Control
## Captura um dedo e mantém o controle até ele sair da tela ou ser solto.

const SECTOR: float = TAU / 8.0
const MOUSE_INDEX: int = -2
const NO_POINTER: int = -1

@export_range(0.0, 0.9) var dead_zone: float = 0.15
var direction: Vector2 = Vector2.ZERO

var _pointer: int = NO_POINTER
var _offset: Vector2 = Vector2.ZERO


func _input(event: InputEvent) -> void:
	if event is InputEventScreenTouch:
		if event.pressed:
			_press(event.index, event.position)
		else:
			_release(event.index)
	elif event is InputEventScreenDrag and _pointer == event.index:
		_drag(event.position)
	elif event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		if event.pressed:
			_press(MOUSE_INDEX, event.position)
		else:
			_release(MOUSE_INDEX)
	elif event is InputEventMouseMotion and _pointer == MOUSE_INDEX:
		_drag(event.position)


func _notification(what: int) -> void:
	if what == NOTIFICATION_APPLICATION_FOCUS_OUT or what == NOTIFICATION_APPLICATION_PAUSED:
		_reset()


func _press(index: int, viewport_position: Vector2) -> void:
	var local_position: Vector2 = _local_point(viewport_position)
	if _pointer == NO_POINTER and Rect2(Vector2.ZERO, size).has_point(local_position):
		_pointer = index
		_drag(viewport_position)


func _drag(viewport_position: Vector2) -> void:
	var radius: float = _travel_radius()
	_offset = (_local_point(viewport_position) - size * 0.5).limit_length(radius)
	var magnitude: float = _offset.length() / radius
	direction = Vector2.ZERO
	if magnitude > dead_zone:
		var strength: float = inverse_lerp(dead_zone, 1.0, magnitude)
		var angle: float = snappedf(_offset.angle(), SECTOR)
		direction = Vector2.from_angle(angle) * strength
	queue_redraw()
	get_viewport().set_input_as_handled()


func _release(index: int) -> void:
	if _pointer == index:
		_reset()
		get_viewport().set_input_as_handled()


func _reset() -> void:
	_pointer = NO_POINTER
	direction = Vector2.ZERO
	_offset = Vector2.ZERO
	queue_redraw()


func _local_point(viewport_position: Vector2) -> Vector2:
	return get_global_transform_with_canvas().affine_inverse() * viewport_position


func _travel_radius() -> float:
	return minf(size.x, size.y) * 0.32


func _draw() -> void:
	var center: Vector2 = size * 0.5
	var outer: float = minf(size.x, size.y) * 0.45
	draw_circle(center, outer, Color("#0b161dd8"), true, -1.0, true)
	draw_arc(center, outer, 0.0, TAU, 44, Color("#86c7c2a6"), 2.0, true)
	for step: int in range(8):
		var axis: Vector2 = Vector2.from_angle(step * SECTOR)
		draw_line(center + axis * (outer - 8.0), center + axis * (outer - 3.0), Color("#93bbb8"), 2.0)
	draw_circle(center + _offset, outer * 0.34, Color("#417575"), true, -1.0, true)
	draw_arc(center + _offset, outer * 0.34, 0.0, TAU, 24, Color("#b9ece1"), 2.0, true)
