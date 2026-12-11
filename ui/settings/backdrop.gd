extends TextureRect

var _time: float = 0.0
@onready var _settings: SiderionSettings = get_node("/root/SettingsManager")
@onready var _target: SubViewport = $OrbitalViewport
@onready var _sky: TextureRect = $OrbitalViewport/Horizon
@onready var _ship: TextureRect = $OrbitalViewport/Ship


func _ready() -> void:
	texture = _target.get_texture()
	resized.connect(_resize_plate)
	get_window().size_changed.connect(_resize_plate)
	_settings.changed.connect(_apply)
	_apply(&"")


func _process(delta: float) -> void:
	if bool(_settings.read(&"background_motion")) and not bool(_settings.read(&"reduce_motion")):
		_time += delta
		_place_ship()


func _apply(key: StringName) -> void:
	if key == &"render_scale" or key == &"":
		_resize_plate()
	var material_settings: ShaderMaterial = _sky.material as ShaderMaterial
	material_settings.set_shader_parameter("particles", float(_settings.read(&"particles")) / 100.0)
	material_settings.set_shader_parameter("atmosphere", float(_settings.read(&"atmosphere")))
	var subdued: bool = bool(_settings.read(&"reduce_lights"))
	material_settings.set_shader_parameter("glow", 0.12 if subdued else float(_settings.read(&"glow")))
	var animated: bool = bool(_settings.read(&"background_motion")) and not bool(_settings.read(&"reduce_motion"))
	_target.render_target_update_mode = SubViewport.UPDATE_ALWAYS if animated else SubViewport.UPDATE_ONCE
	_place_ship()


func _resize_plate() -> void:
	var factor: float = float(_settings.read(&"render_scale")) / 100.0
	var dimensions: Vector2 = Vector2(get_window().size)
	if dimensions.y <= 64.0:
		dimensions = size
	_target.size = Vector2i((dimensions * factor).max(Vector2(320.0, 180.0)))
	_place_ship()
	if _target.render_target_update_mode != SubViewport.UPDATE_ALWAYS:
		_target.render_target_update_mode = SubViewport.UPDATE_ONCE


func _place_ship() -> void:
	var dimensions: Vector2 = Vector2(_target.size)
	var phase: float = _time * TAU / 26.0 + 0.74
	var visible_arc: float = smoothstep(-0.12, 0.28, sin(phase))
	var point: Vector2 = Vector2(0.70 + cos(phase) * 0.25, 0.69 + sin(phase) * 0.18 - cos(phase) * 0.26)
	var sprite_size: Vector2 = Vector2(0.135, 0.05) * dimensions.x
	_ship.size = sprite_size
	_ship.position = point * dimensions - sprite_size * 0.5
	_ship.modulate.a = visible_arc * 0.92
	var material_settings: ShaderMaterial = _sky.material as ShaderMaterial
	material_settings.set_shader_parameter("phase", _time)
