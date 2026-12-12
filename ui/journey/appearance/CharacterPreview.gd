class_name SiderionCharacterPreview
extends Control

const PLATFORM: Texture2D = preload("res://art/appearance/platform.svg")
const PLATFORM_LIGHTS: Texture2D = preload("res://art/appearance/platform_lights.svg")
const CONTACT: Texture2D = preload("res://art/appearance/contact.svg")
const TURN: Texture2D = preload("res://art/appearance/turn.svg")
const NONE: int = -2
const MOUSE: int = -1

var rotation_controller: SiderionCharacterRotationController = SiderionCharacterRotationController.new()
var model_id: StringName

var _models: Dictionary[StringName, SiderionCharacterModelDefinition] = {}
var _platform: TextureRect
var _lights: TextureRect
var _contact: TextureRect
var _body: TextureRect
var _hair: SiderionHairRenderer
var _left: Button
var _right: Button
var _pointer: int = NONE
var _last: Vector2
var _origin: Vector2
var _arrow_started: Button
var _glow_clock: float

@onready var _settings: SiderionSettings = get_node("/root/SettingsManager")


func _ready() -> void:
	_platform = _image("Platform", PLATFORM)
	_lights = _image("GoldLights", PLATFORM_LIGHTS)
	_contact = _image("ContactShadow", CONTACT)
	var rear: TextureRect = _image("HairRear", null)
	_body = _image("BaseSprite", null)
	var front: TextureRect = _image("HairFront", null)
	for layer: TextureRect in [rear, _body, front]:
		layer.texture_filter = TEXTURE_FILTER_NEAREST
	_hair = SiderionHairRenderer.new(_body, rear, front)
	for id: StringName in SiderionCharacterModelDefinition.IDS:
		_models[id] = SiderionCharacterModelDefinition.new(id)
	_left = _arrow("TurnLeft", -1)
	_right = _arrow("TurnRight", 1)
	rotation_controller.turned.connect(_show_direction)
	resized.connect(_layout)
	_layout()


func _image(node_name: String, texture: Texture2D) -> TextureRect:
	var item: TextureRect = SiderionIdentityTheme.image(texture, Vector2.ZERO)
	item.name = node_name
	item.texture_filter = TEXTURE_FILTER_LINEAR
	add_child(item)
	return item


func _arrow(node_name: String, direction: int) -> Button:
	var action: Button = Button.new()
	action.name = node_name
	action.flat = true
	action.accessibility_name = "Girar 45° à esquerda" if direction < 0 else "Girar 45° à direita"
	var icon: TextureRect = SiderionIdentityTheme.image(TURN, Vector2.ZERO)
	icon.flip_h = direction > 0
	action.add_child(icon)
	icon.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	action.pressed.connect(rotation_controller.step.bind(direction))
	add_child(action)
	return action


func show_model(id: StringName) -> void:
	if not _models.has(id):
		return
	model_id = id
	_show_direction(rotation_controller.direction)


func show_hair(style: StringName, tint: Color, edited: bool) -> void:
	_hair.configure(model_id, style, tint, edited)
	_show_direction(rotation_controller.direction)


func turn_end_x() -> float:
	return position.x + _right.position.x + _right.size.x


func _show_direction(direction: int) -> void:
	if _models.has(model_id) and _models[model_id].frames.size() == SiderionCharacterModelDefinition.DIRECTIONS:
		_hair.show_direction(_models[model_id].frames[direction], direction)


func _layout() -> void:
	var center: float = size.x * 0.50
	var foot_y: float = size.y * 0.89
	var scale_factor: float = minf(size.y * 0.86 / SiderionCharacterModelDefinition.FLOOR_Y,
		size.x * 0.41 / SiderionCharacterModelDefinition.SIZE.x)
	_body.size = SiderionCharacterModelDefinition.SIZE * scale_factor
	_body.position = Vector2(center - _body.size.x * 0.50, foot_y - SiderionCharacterModelDefinition.FLOOR_Y * scale_factor)
	var base_width: float = minf(size.x * 0.90, 282.0)
	_platform.size = Vector2(base_width, base_width * (72.0 / 304.0))
	_platform.position = Vector2(center - base_width * 0.50, foot_y - _platform.size.y * 0.45)
	_lights.size = _platform.size
	_lights.position = _platform.position
	_contact.size = Vector2(_body.size.x * 0.88, 13.0)
	_contact.position = Vector2(center - _contact.size.x * 0.50, foot_y - 6.0)
	var arrow_spread: float = base_width * 0.36
	_left.size = Vector2(39.0, 37.0)
	_right.size = _left.size
	_left.position = Vector2(center - arrow_spread - _left.size.x * 0.50, size.y * 0.48)
	_right.position = Vector2(center + arrow_spread - _right.size.x * 0.50, _left.position.y)
	_hair.relayout()


func _process(delta: float) -> void:
	if not is_visible_in_tree():
		return
	rotation_controller.advance_frame()
	if not bool(_settings.read(&"reduce_motion")) and bool(_settings.read(&"background_motion")):
		_glow_clock += delta
	var muted: float = 0.44 if bool(_settings.read(&"reduce_lights")) else 0.76
	_lights.modulate.a = muted + sin(_glow_clock * 0.85) * 0.075


func _input(event: InputEvent) -> void:
	if not is_visible_in_tree():
		return
	if event is InputEventScreenTouch:
		if event.pressed:
			_begin(event.index, event.position, true)
		elif event.index == _pointer:
			_end(event.position, event.canceled)
	elif event is InputEventScreenDrag and event.index == _pointer:
		_motion(event.position)
	elif event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		if event.pressed:
			_begin(MOUSE, event.position, false)
		elif _pointer == MOUSE:
			_end(event.position, false)
	elif event is InputEventMouseMotion and _pointer == MOUSE:
		_motion(event.position)


func _begin(index: int, point: Vector2, touch: bool) -> void:
	if _pointer != NONE:
		return
	var arrow: Button = null
	for button: Button in [_left, _right]:
		if button.get_global_rect().has_point(point):
			arrow = button
			break
	if arrow != null and not touch:
		return
	if arrow == null and not _body.get_global_rect().grow(12.0).has_point(point):
		return
	_pointer = index
	_origin = point
	_last = point
	_arrow_started = arrow
	rotation_controller.begin_drag()
	get_viewport().set_input_as_handled()


func _motion(point: Vector2) -> void:
	if _arrow_started == null:
		rotation_controller.drag_by(point.x - _last.x)
	_last = point
	get_viewport().set_input_as_handled()


func _end(point: Vector2, canceled: bool) -> void:
	var arrow: Button = _arrow_started
	_pointer = NONE
	_arrow_started = null
	if canceled:
		rotation_controller.begin_drag()
	elif arrow == null:
		rotation_controller.drag_by(point.x - _last.x)
	elif arrow.get_global_rect().has_point(point) and point.distance_to(_origin) < 11.0:
		arrow.pressed.emit()
	get_viewport().set_input_as_handled()


func _notification(what: int) -> void:
	if what == NOTIFICATION_APPLICATION_FOCUS_OUT or what == NOTIFICATION_VISIBILITY_CHANGED:
		_pointer = NONE
		_arrow_started = null
		rotation_controller.begin_drag()
