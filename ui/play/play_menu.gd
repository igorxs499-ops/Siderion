class_name SiderionPlayMenu
extends Control
## Os cartões sinalizam intenção. A criação das telas de destino fica em etapas futuras.

signal closed
signal new_journey_requested
signal load_journey_requested
signal campaign_selection_requested

const SELECT: AudioStream = preload("res://art/menu/select.wav")
const CONFIRM: AudioStream = preload("res://art/menu/confirm.wav")
const NONE: int = -2
const MOUSE: int = -1
const TAP_SLOP: float = 10.0

var selected: int = 0
var _focus: float = 0.0
var _cursor: float = 0.0
var _pointer: int = NONE
var _press_at: Vector2
var _drag_at: Vector2
var _last_motion: int
var _speed: float
var _dragging: bool
var _pressed_back: bool
var _closing: bool = false
var _time: float = 0.0
var _energy: float = 0.0
var _cards: Array[Button] = []

@onready var _preferences: SiderionSettings = get_node("/root/SettingsManager")
@onready var _safe: Control = $Safe
@onready var _panel: Panel = $Safe/Panel
@onready var _back: Button = $Safe/Back
@onready var _halo: ColorRect = $Safe/Panel/Halo
@onready var _cards_node: VBoxContainer = $Safe/Panel/Cards
@onready var _ambience: TextureRect = $Expedition
@onready var _lighting: ShaderMaterial = _halo.material as ShaderMaterial
@onready var _shader: ShaderMaterial = _ambience.material as ShaderMaterial
@onready var _sound: AudioStreamPlayer = $Sound


func _ready() -> void:
	for child: Node in _cards_node.get_children():
		var card: Button = child as Button
		card.pressed.connect(_activate.bind(_cards.size()))
		_cards.append(card)
	_back.pressed.connect(request_back)
	_cards_node.sort_children.connect(_layout_highlight)
	_preferences.changed.connect(_apply_preferences)
	resized.connect(_fit_safe_area)
	_ambience.resized.connect(_fit_landscape)
	_fit_safe_area()
	_fit_landscape()
	_apply_preferences(&"")
	_layout_highlight.call_deferred()


func _exit_tree() -> void:
	_sound.stop()


func _process(delta: float) -> void:
	if _closing:
		return
	var reduce: bool = bool(_preferences.read(&"reduce_motion"))
	if not reduce and bool(_preferences.read(&"background_motion")):
		_time += delta
	if _dragging:
		_focus = _cursor if not reduce else float(clampi(roundi(_cursor), 0, _cards.size() - 1))
	else:
		_focus = float(selected) if reduce else lerpf(_focus, float(selected), 1.0 - exp(-delta * 15.0))
		if absf(_focus - float(selected)) < 0.002:
			_focus = float(selected)
	_energy = move_toward(_energy, 0.0, delta * 2.3)
	_shader.set_shader_parameter("drift_time", _time)
	_shader.set_shader_parameter("steer", 0.0 if reduce else (_focus - 1.0) * 0.55)
	_lighting.set_shader_parameter("phase", _time * 0.76 + 2.7)
	_lighting.set_shader_parameter("energy", _energy)
	_layout_highlight()


func _fit_landscape() -> void:
	if _ambience.size.x <= 0.0 or _ambience.size.y <= 0.0:
		return
	var source: Vector2 = _ambience.texture.get_size()
	var ratio: float = (_ambience.size.x / _ambience.size.y) / (source.x / source.y)
	var crop: Vector2 = Vector2(minf(ratio, 1.0), minf(1.0 / ratio, 1.0))
	_shader.set_shader_parameter("crop_scale", crop)
	_shader.set_shader_parameter("crop_offset", (Vector2.ONE - crop) * Vector2(0.5, 0.85))


func _layout_highlight() -> void:
	if _cards.size() < 2:
		return
	var left: int = clampi(floori(_focus), 0, _cards.size() - 2)
	var amount: float = clampf(_focus - float(left), 0.0, 1.0)
	var first: Rect2 = _cards[left].get_rect()
	var second: Rect2 = _cards[left + 1].get_rect()
	var frame: Rect2 = Rect2(first.position.lerp(second.position, amount), first.size.lerp(second.size, amount))
	_halo.position = _cards_node.position + frame.position - Vector2(12.0, 12.0)
	_halo.size = frame.size + Vector2(24.0, 24.0)
	_lighting.set_shader_parameter("rect_size", _halo.size)
	for index: int in range(_cards.size()):
		var focus: float = 1.0 - smoothstep(0.0, 1.0, absf(float(index) - _focus))
		var face: Control = _cards[index].get_node("Face")
		face.modulate.a = lerpf(0.78, 1.0, focus)


func _input(event: InputEvent) -> void:
	if _closing:
		return
	if event is InputEventScreenTouch:
		if event.pressed:
			_press(event.index, event.position)
		else:
			_release(event.index, event.position, event.canceled)
	elif event is InputEventScreenDrag:
		_drag(event.index, event.position)
	elif event is InputEventMouseButton:
		match event.button_index:
			MOUSE_BUTTON_LEFT:
				if event.pressed:
					_press(MOUSE, event.position)
				else:
					_release(MOUSE, event.position, event.canceled)
			MOUSE_BUTTON_WHEEL_UP, MOUSE_BUTTON_WHEEL_DOWN:
				if event.pressed and _pointer == NONE:
					_select(selected - 1 if event.button_index == MOUSE_BUTTON_WHEEL_UP else selected + 1)
					get_viewport().set_input_as_handled()
	elif event is InputEventMouseMotion:
		_drag(MOUSE, event.position)


func _unhandled_key_input(event: InputEvent) -> void:
	if _closing or not event.is_pressed():
		return
	if event.is_action_pressed(&"ui_cancel"):
		request_back()
	elif _pointer == NONE and event.is_action_pressed(&"ui_up", true):
		_select(selected - 1)
	elif _pointer == NONE and event.is_action_pressed(&"ui_down", true):
		_select(selected + 1)
	elif _pointer == NONE and event.is_action_pressed(&"ui_accept"):
		_activate(selected)
	else:
		return
	get_viewport().set_input_as_handled()


func _notification(what: int) -> void:
	if what == NOTIFICATION_APPLICATION_FOCUS_OUT and _pointer != NONE:
		_pointer = NONE
		_dragging = false
		_pressed_back = false


func _press(index: int, point: Vector2) -> void:
	if _pointer != NONE:
		return
	_pressed_back = _back.get_global_rect().has_point(point)
	if not _pressed_back and not _panel.get_global_rect().has_point(point):
		return
	_pointer = index
	_press_at = point
	_drag_at = point
	_last_motion = Time.get_ticks_usec()
	_speed = 0.0
	_cursor = _focus
	_dragging = false
	get_viewport().set_input_as_handled()


func _drag(index: int, point: Vector2) -> void:
	if _pointer != index:
		return
	if not _dragging and point.distance_to(_press_at) >= TAP_SLOP:
		_dragging = true
		_drag_at = _press_at
	if _dragging and not _pressed_back:
		var now: int = Time.get_ticks_usec()
		var seconds: float = clampf(float(now - _last_motion) / 1000000.0, 0.012, 0.10)
		var distance: float = _cards[1].position.y - _cards[0].position.y
		var step: float = (_drag_at.y - point.y) / maxf(distance, 1.0)
		_cursor = clampf(_cursor + step, -0.18, float(_cards.size() - 1) + 0.18)
		_speed = lerpf(_speed, clampf(step / seconds, -8.0, 8.0), 0.54)
		_last_motion = now
	_drag_at = point
	get_viewport().set_input_as_handled()


func _release(index: int, point: Vector2, canceled: bool) -> void:
	if _pointer != index:
		return
	_pointer = NONE
	if not canceled and not _dragging and point.distance_to(_press_at) < TAP_SLOP:
		if _pressed_back and _back.get_global_rect().has_point(point):
			_back.pressed.emit()
		else:
			for card: Button in _cards:
				if card.get_global_rect().has_point(point):
					card.pressed.emit()
					break
	elif _dragging and not _pressed_back:
		var momentum: float = _speed if not canceled and Time.get_ticks_usec() - _last_motion < 120000 else 0.0
		_select(roundi(_cursor + momentum * 0.16))
	_dragging = false
	_pressed_back = false
	get_viewport().set_input_as_handled()


func _select(index: int, play_sound: bool = true) -> void:
	var next: int = clampi(index, 0, _cards.size() - 1)
	if selected == next:
		return
	selected = next
	if play_sound:
		_sound.stream = SELECT
		_sound.play()


func _activate(index: int) -> void:
	if _closing:
		return
	_select(index, false)
	_energy = 0.38 if not bool(_preferences.read(&"reduce_lights")) else 0.0
	_sound.stream = CONFIRM
	_sound.play()
	match index:
		0:
			new_journey_requested.emit()
		1:
			load_journey_requested.emit()
		2:
			campaign_selection_requested.emit()


func request_back() -> void:
	if not _closing:
		_closing = true
		closed.emit()


func _apply_preferences(_key: StringName) -> void:
	var toned: bool = bool(_preferences.read(&"reduce_lights"))
	_lighting.set_shader_parameter("luminosity", 0.56 if toned else 1.0)
	_shader.set_shader_parameter("lighting", 0.35 if toned else 1.0)


func _fit_safe_area() -> void:
	if not OS.has_feature("android"):
		return
	var native: Vector2 = Vector2(DisplayServer.window_get_size())
	var safe: Rect2i = DisplayServer.get_display_safe_area()
	if native.x <= 0 or native.y <= 0 or not safe.has_area():
		return
	var factor: Vector2 = size / native
	_safe.offset_left = maxf(float(safe.position.x), 0.0) * factor.x
	_safe.offset_top = maxf(float(safe.position.y), 0.0) * factor.y
	_safe.offset_right = -maxf(native.x - float(safe.end.x), 0.0) * factor.x
	_safe.offset_bottom = -maxf(native.y - float(safe.end.y), 0.0) * factor.y
