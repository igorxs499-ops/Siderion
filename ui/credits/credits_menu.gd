class_name SiderionCreditsMenu
extends Control

signal closed

const CREDIT_FONT: Font = preload("res://art/play/Copy-Italic.ttf")
const SEPARATOR: Texture2D = preload("res://art/credits/credit_separator.svg")
const AUTO_SPEED: float = 8.0
const INTRO_HOLD: float = 2.2
const TOUCH_HOLD: float = 1.65
const TOUCH_SLOP: float = 7.0
const NO_POINTER: int = -2
const MOUSE: int = -1

@export var entries: Array[SiderionCreditEntry] = []

var scroll_offset: float = 0.0
var _ambient_time: float = 0.0
var _pause_remaining: float = INTRO_HOLD
var _pointer: int = NO_POINTER
var _press_at: Vector2
var _previous: Vector2
var _back_pressed: bool = false
var _dragging: bool = false
var _closing: bool = false

@onready var _preferences: SiderionSettings = get_node("/root/SettingsManager")
@onready var _safe: Control = $Safe
@onready var _scroll: Control = $Safe/Scroll
@onready var _flow: VBoxContainer = $Safe/Scroll/Flow
@onready var _back: Button = $Safe/Back
@onready var _backdrop: TextureRect = $Landscape
@onready var _shader: ShaderMaterial = _backdrop.material as ShaderMaterial


func _ready() -> void:
	_back.pressed.connect(request_back)
	_preferences.changed.connect(_apply_preferences)
	resized.connect(_fit_safe_area)
	_backdrop.resized.connect(_fit_landscape)
	_scroll.resized.connect(_reflow)
	_flow.minimum_size_changed.connect(_reflow)
	_build_list()
	_fit_safe_area()
	_fit_landscape()
	_reflow()
	_apply_preferences(&"")


func _process(delta: float) -> void:
	if _closing:
		return
	var reduced: bool = bool(_preferences.read(&"reduce_motion"))
	if not reduced and bool(_preferences.read(&"background_motion")):
		_ambient_time += delta
		_shader.set_shader_parameter("drift_time", _ambient_time)
	if _pointer == NO_POINTER:
		_pause_remaining = maxf(0.0, _pause_remaining - delta)
		if not reduced and _pause_remaining == 0.0 and scroll_offset < _max_scroll():
			_scroll_by(AUTO_SPEED * delta)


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
				if event.pressed and _pointer == NO_POINTER:
					_pause_remaining = TOUCH_HOLD
					_scroll_by(-34.0 if event.button_index == MOUSE_BUTTON_WHEEL_UP else 34.0)
					get_viewport().set_input_as_handled()
	elif event is InputEventMouseMotion:
		_drag(MOUSE, event.position)


func _unhandled_key_input(event: InputEvent) -> void:
	if _closing or not event.is_pressed():
		return
	if event.is_action_pressed(&"ui_cancel"):
		request_back()
	elif _pointer == NO_POINTER and (event.is_action_pressed(&"ui_up", true) or event.is_action_pressed(&"ui_down", true)):
		_pause_remaining = TOUCH_HOLD
		_scroll_by(-30.0 if event.is_action_pressed(&"ui_up", true) else 30.0)
	else:
		return
	get_viewport().set_input_as_handled()


func _notification(what: int) -> void:
	if what == NOTIFICATION_APPLICATION_FOCUS_OUT and _pointer != NO_POINTER:
		_pointer = NO_POINTER
		_dragging = false
		_back_pressed = false
		_pause_remaining = TOUCH_HOLD


func _press(index: int, point: Vector2) -> void:
	if _pointer != NO_POINTER:
		return
	_back_pressed = _back.get_global_rect().has_point(point)
	if not _back_pressed and not _scroll.get_global_rect().has_point(point):
		return
	_pointer = index
	_press_at = point
	_previous = point
	_dragging = false
	get_viewport().set_input_as_handled()


func _drag(index: int, point: Vector2) -> void:
	if index != _pointer:
		return
	if not _dragging and point.distance_to(_press_at) >= TOUCH_SLOP:
		_dragging = true
		_previous = _press_at
	if _dragging and not _back_pressed:
		_scroll_by(_previous.y - point.y)
	_previous = point
	get_viewport().set_input_as_handled()


func _release(index: int, point: Vector2, canceled: bool) -> void:
	if index != _pointer:
		return
	_pointer = NO_POINTER
	_pause_remaining = TOUCH_HOLD
	if not canceled and _back_pressed and not _dragging and point.distance_to(_press_at) < TOUCH_SLOP \
		and _back.get_global_rect().has_point(point):
		_back.pressed.emit()
	_back_pressed = false
	_dragging = false
	get_viewport().set_input_as_handled()


func _build_list() -> void:
	var animated: bool = not bool(_preferences.read(&"reduce_motion"))
	for index: int in range(entries.size()):
		var entry: SiderionCreditEntry = entries[index]
		if entry == null or entry.role.is_empty():
			continue
		var group: VBoxContainer = VBoxContainer.new()
		group.add_theme_constant_override("separation", 1)
		group.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_flow.add_child(group)
		_add_label(group, entry.role, 23 if index == 0 else 19,
			Color("#f2e9de"), 31.0 if index == 0 else 24.0)
		_add_label(group, entry.attribution, 19 if index == 0 else 18, Color("#efdfca"), 23.0)
		if index < entries.size() - 1:
			var divider: TextureRect = TextureRect.new()
			divider.texture = SEPARATOR
			divider.mouse_filter = Control.MOUSE_FILTER_IGNORE
			divider.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
			divider.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
			divider.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
			divider.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
			divider.custom_minimum_size = Vector2(254.0 if index == 0 else 218.0, 21.0 if index == 0 else 18.0)
			group.add_child(divider)
		if animated:
			group.modulate.a = 0.0
			create_tween().tween_property(group, "modulate:a", 1.0, 0.53).set_delay(float(index) * 0.075)


func _add_label(group: VBoxContainer, caption: String, font_size: int, tint: Color, height: float) -> void:
	var label: Label = Label.new()
	label.text = caption
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	label.custom_minimum_size.y = height
	label.add_theme_font_override("font", CREDIT_FONT)
	label.add_theme_font_size_override("font_size", font_size)
	label.add_theme_color_override("font_color", tint)
	label.add_theme_color_override("font_outline_color", Color("#04080ce3"))
	label.add_theme_constant_override("outline_size", 3)
	group.add_child(label)


func _max_scroll() -> float:
	if _flow.get_child_count() <= 1:
		return maxf(0.0, _flow.get_combined_minimum_size().y - _scroll.size.y)
	var content: float = _flow.get_combined_minimum_size().y
	return maxf(0.0, content - minf(140.0, _scroll.size.y * 0.51))


func _scroll_by(distance: float) -> void:
	scroll_offset = clampf(scroll_offset + distance, 0.0, _max_scroll())
	_flow.position.y = -scroll_offset


func _reflow() -> void:
	_flow.size.x = _scroll.size.x
	_scroll_by(0.0)


func _apply_preferences(_key: StringName) -> void:
	_shader.set_shader_parameter("lighting", 0.35 if bool(_preferences.read(&"reduce_lights")) else 1.0)


func _fit_landscape() -> void:
	if _backdrop.size.x <= 0.0 or _backdrop.size.y <= 0.0:
		return
	var source: Vector2 = _backdrop.texture.get_size()
	var ratio: float = (_backdrop.size.x / _backdrop.size.y) / (source.x / source.y)
	var crop: Vector2 = Vector2(minf(ratio, 1.0), minf(1.0 / ratio, 1.0))
	_shader.set_shader_parameter("crop_scale", crop)
	_shader.set_shader_parameter("crop_offset", (Vector2.ONE - crop) * Vector2(0.5, 0.85))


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
	_safe.offset_right = -maxf(native.x - safe.end.x, 0.0) * factor.x
	_safe.offset_bottom = -maxf(native.y - safe.end.y, 0.0) * factor.y


func request_back() -> void:
	if not _closing:
		_closing = true
		closed.emit()
