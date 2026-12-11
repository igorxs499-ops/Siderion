class_name StageJoystick
extends Control
## Captura um dedo e mantém o controle até ele sair da tela ou ser solto.

const SECTOR: float = TAU / 8.0
const MOUSE_INDEX: int = -2
const NO_POINTER: int = -1

@export_range(0.0, 0.9) var dead_zone: float = 0.15
@export var preview_mode: bool = false
var direction: Vector2 = Vector2.ZERO

var _pointer: int = NO_POINTER
var _offset: Vector2 = Vector2.ZERO
var _active_center: Vector2
var _sensitivity: float = 1.0
var _dynamic: bool = false
var _settings: SiderionSettings


func _ready() -> void:
	_settings = get_node_or_null("/root/SettingsManager") as SiderionSettings
	if _settings != null:
		_settings.changed.connect(_settings_changed)
		_apply_preferences()


func _settings_changed(key: StringName) -> void:
	if key == &"" or String(key).begins_with("joystick_") or String(key).begins_with("control_inset_") 		or key in [&"left_handed", &"dynamic_joystick", &"sensitivity", &"dead_zone"]:
		_apply_preferences()


func _apply_preferences() -> void:
	var factor: float = 0.65 if preview_mode else 1.0
	var width: float = 152.0 * float(_settings.read(&"joystick_size")) / 100.0 * factor
	var inset_x: float = float(_settings.read(&"control_inset_x")) * factor
	var inset_y: float = float(_settings.read(&"control_inset_y")) * factor
	var right: bool = bool(_settings.read(&"left_handed"))
	anchor_left = 1.0 if right else 0.0
	anchor_right = anchor_left
	anchor_top = 1.0
	anchor_bottom = 1.0
	offset_left = -inset_x - width if right else inset_x
	offset_right = -inset_x if right else inset_x + width
	offset_top = -inset_y - width
	offset_bottom = -inset_y
	self_modulate.a = float(_settings.read(&"joystick_opacity")) / 100.0
	dead_zone = float(_settings.read(&"dead_zone")) / 100.0
	_sensitivity = float(_settings.read(&"sensitivity")) / 100.0
	_dynamic = bool(_settings.read(&"dynamic_joystick"))
	_reset()


func contains_point(viewport_position: Vector2) -> bool:
	if not is_visible_in_tree() or not Rect2(Vector2.ZERO, size).has_point(_local_point(viewport_position)):
		return false
	if preview_mode:
		var ancestor: Node = get_parent()
		while ancestor != null:
			if ancestor is ScrollContainer:
				return ancestor.get_global_rect().has_point(viewport_position)
			ancestor = ancestor.get_parent()
	return true


func _input(event: InputEvent) -> void:
	if not is_visible_in_tree():
		return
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
	if _pointer == NO_POINTER and contains_point(viewport_position):
		_pointer = index
		_active_center = local_position.clamp(size * 0.31, size * 0.69) if _dynamic else size * 0.5
		if _settings != null and preview_mode:
			_settings.pulse(24)
		_drag(viewport_position)


func _drag(viewport_position: Vector2) -> void:
	var radius: float = _travel_radius()
	_offset = ((_local_point(viewport_position) - _active_center) * _sensitivity).limit_length(radius)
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
	var center: Vector2 = _active_center if _pointer != NO_POINTER else size * 0.5
	var outer: float = minf(size.x, size.y) * 0.45
	draw_circle(center, outer, Color("#0b161dd8"), true, -1.0, true)
	draw_arc(center, outer, 0.0, TAU, 44, Color("#86c7c2a6"), 2.0, true)
	for step: int in range(8):
		var axis: Vector2 = Vector2.from_angle(step * SECTOR)
		draw_line(center + axis * (outer - 8.0), center + axis * (outer - 3.0), Color("#93bbb8"), 2.0)
	draw_circle(center + _offset, outer * 0.34, Color("#417575"), true, -1.0, true)
	draw_arc(center + _offset, outer * 0.34, 0.0, TAU, 24, Color("#b9ece1"), 2.0, true)
