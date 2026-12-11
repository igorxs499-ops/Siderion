class_name SiderionCarousel
extends Control
## O valor contínuo controla posição, escala e opacidade. O índice muda no encaixe.

signal selection_changed(index: int)
signal activated(index: int)

const ITEMS: PackedStringArray = ["CONTINUAR", "JOGAR", "CONFIGURAÇÕES", "CRÉDITOS", "SAIR"]
const MENU_FONT: Font = preload("res://art/menu/Navigation-BoldItalic.ttf")
const ORBIT: Texture2D = preload("res://art/menu/selector.svg")
const GAP: float = 52.0
const CENTER_Y: float = 94.0
const LABEL_X: float = 55.0
const NO_POINTER: int = -2
const MOUSE: int = -1

var active: bool = true
var offset: float = 1.0
var selected: int = 1
var _labels: Array[Label] = []
var _target: int = 1
var _pointer: int = NO_POINTER
var _origin: Vector2
var _previous: Vector2
var _dragging: bool = false
var _speed: float = 0.0
var _last_motion: int = 0


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	clip_contents = true
	for title: String in ITEMS:
		var label: Label = Label.new()
		label.text = title
		label.mouse_filter = Control.MOUSE_FILTER_IGNORE
		label.add_theme_font_override("font", MENU_FONT)
		label.add_theme_font_size_override("font_size", 32)
		label.add_theme_color_override("font_color", Color.WHITE)
		label.add_theme_color_override("font_outline_color", Color(0.02, 0.035, 0.06, 0.85))
		label.add_theme_constant_override("outline_size", 4)
		add_child(label)
		_labels.append(label)
	_layout_labels()


func _process(delta: float) -> void:
	if not _dragging:
		offset = lerpf(offset, float(_target), 1.0 - exp(-delta * 12.0))
		if absf(offset - float(_target)) < 0.002:
			offset = float(_target)
	_update_selected()
	_layout_labels()


func _input(event: InputEvent) -> void:
	if not active:
		return
	if event is InputEventScreenTouch:
		if event.pressed:
			_press(event.index, event.position)
		else:
			_release(event.index, event.position, event.canceled)
	elif event is InputEventScreenDrag:
		_drag(event.index, event.position)
	elif event is InputEventMouseButton:
		if event.button_index == MOUSE_BUTTON_LEFT:
			if event.pressed:
				_press(MOUSE, event.position)
			else:
				_release(MOUSE, event.position, false)
		elif event.pressed and (event.button_index == MOUSE_BUTTON_WHEEL_UP
			or event.button_index == MOUSE_BUTTON_WHEEL_DOWN):
			if _pointer == NO_POINTER:
				move(-1 if event.button_index == MOUSE_BUTTON_WHEEL_UP else 1)
				get_viewport().set_input_as_handled()
	elif event is InputEventMouseMotion:
		_drag(MOUSE, event.position)


func _unhandled_key_input(event: InputEvent) -> void:
	if not active or _pointer != NO_POINTER or not event.is_pressed():
		return
	if event.is_action_pressed(&"ui_up", true):
		move(-1)
	elif event.is_action_pressed(&"ui_down", true):
		move(1)
	elif event.is_action_pressed(&"ui_accept"):
		activated.emit(_target)
	else:
		return
	get_viewport().set_input_as_handled()


func _notification(what: int) -> void:
	if what == NOTIFICATION_APPLICATION_FOCUS_OUT and _pointer != NO_POINTER:
		_pointer = NO_POINTER
		_dragging = false
		_snap(roundi(offset))


func move(direction: int) -> void:
	_snap(_target + direction)


func _press(index: int, point: Vector2) -> void:
	var local: Vector2 = _local(point)
	if _pointer != NO_POINTER or not Rect2(Vector2.ZERO, size).has_point(local):
		return
	_pointer = index
	_origin = local
	_previous = local
	_dragging = false
	_speed = 0.0
	_last_motion = Time.get_ticks_usec()
	get_viewport().set_input_as_handled()


func _drag(index: int, point: Vector2) -> void:
	if _pointer != index:
		return
	var local: Vector2 = _local(point)
	var distance: Vector2 = local - _origin
	if not _dragging and distance.length() >= 10.0:
		_dragging = true
		_previous = _origin
	if _dragging:
		var now: int = Time.get_ticks_usec()
		var dt: float = clampf(float(now - _last_motion) / 1000000.0, 0.012, 0.065)
		var amount: float = (_previous.y - local.y) / GAP
		offset = clampf(offset + amount, -0.22, float(ITEMS.size() - 1) + 0.22)
		_speed = lerpf(_speed, clampf(amount / dt, -11.0, 11.0), 0.58)
		_last_motion = now
	_previous = local
	get_viewport().set_input_as_handled()


func _release(index: int, point: Vector2, canceled: bool) -> void:
	if _pointer != index:
		return
	_pointer = NO_POINTER
	var local: Vector2 = _local(point)
	if canceled or _dragging or local.distance_to(_origin) >= 10.0:
		var momentum: float = _speed if not canceled and Time.get_ticks_usec() - _last_motion < 120000 else 0.0
		_snap(roundi(offset + momentum * 0.16))
	elif Rect2(Vector2.ZERO, size).has_point(local):
		if local.x < 38.0 and local.y < 32.0:
			move(-1)
		elif local.x < 38.0 and local.y > size.y - 28.0:
			move(1)
		elif local.x >= LABEL_X - 11.0:
			var hit: int = roundi(offset + (local.y - CENTER_Y) / GAP)
			if hit >= 0 and hit < ITEMS.size():
				if hit == _target:
					activated.emit(hit)
				else:
					_snap(hit)
	_dragging = false
	get_viewport().set_input_as_handled()


func _snap(index: int) -> void:
	_target = clampi(index, 0, ITEMS.size() - 1)


func _update_selected() -> void:
	var candidate: int = clampi(roundi(offset), 0, ITEMS.size() - 1)
	if candidate != selected:
		selected = candidate
		selection_changed.emit(selected)


func _layout_labels() -> void:
	for index: int in range(_labels.size()):
		var label: Label = _labels[index]
		var distance: float = absf(float(index) - offset)
		var focus: float = smoothstep(1.0, 0.0, distance)
		var scale_value: float = lerpf(0.65, 1.08, focus)
		label.scale = Vector2.ONE * scale_value
		var opacity: float = lerpf(0.66, 1.0, focus) * (1.0 - minf(distance, 4.0) * 0.038)
		if index == 0: # Ainda não há sistema de salvamento.
			opacity *= 0.52
		label.modulate = Color(0.78 + 0.22 * focus, 0.83 + 0.16 * focus, 0.90 + 0.08 * focus, opacity)
		label.position = Vector2(LABEL_X, CENTER_Y + (float(index) - offset) * GAP
			- label.size.y * scale_value * 0.51)
	queue_redraw()


func _draw() -> void:
	var rail: Color = Color(0.62, 0.73, 0.83, 0.43)
	var arrow: Color = Color(0.82, 0.90, 0.94, 0.82)
	draw_line(Vector2(17, 27), Vector2(17, size.y - 25), rail, 1.0, true)
	draw_circle(Vector2(17, 27), 1.35, arrow)
	draw_circle(Vector2(17, size.y - 25), 1.35, arrow)
	draw_polyline(PackedVector2Array([Vector2(10, 15), Vector2(17, 9), Vector2(24, 15)]), arrow, 1.6, true)
	var bottom: float = size.y - 9.0
	draw_polyline(PackedVector2Array([Vector2(10, bottom - 6), Vector2(17, bottom),
		Vector2(24, bottom - 6)]), arrow, 1.6, true)
	draw_texture_rect(ORBIT, Rect2(Vector2(1.0, CENTER_Y - 37.0), Vector2(68.0, 74.0)), false)


func _local(point: Vector2) -> Vector2:
	return get_global_transform_with_canvas().affine_inverse() * point
