class_name SiderionIntroCinematic
extends Control

signal finished

const DURATION: float = 60.0
const SHOT_STARTS: PackedFloat32Array = [0.0, 8.0, 18.0, 30.0, 42.0, 54.0]
const CAPTION_STARTS: PackedFloat32Array = [2.35, 9.65, 19.75, 31.60, 43.55, 51.2]
const CAPTION_ENDS: PackedFloat32Array = [7.5, 17.5, 29.5, 41.5, 50.30, 53.85]
const LINES: PackedStringArray = [
	"Durante milhares de anos, a humanidade observou o céu em busca de respostas.",
	"Entre bilhões de estrelas, encontramos nosso lar. Mas nunca deixamos de imaginar o que existia além dele.",
	"O que antes parecia inalcançável tornou-se o próximo destino da humanidade.",
	"Cada estrela guarda uma história. Cada mundo esconde algo que ainda não compreendemos.",
	"E entre todas essas possibilidades, existe uma história que ainda não foi escrita.",
	"A sua.",
]
const NO_FINGER: int = -1

@export var narration: AudioStream

var elapsed: float = 0.0
var shot: int = 0
var paused: bool = false
var _ending: bool = false
var _suspended: bool = false
var _finger: int = NO_FINGER
var _pressed_button: Button
var _press_at: Vector2
var _moving: bool = true
var _glow: float = 1.0

@onready var _settings: SiderionSettings = get_node("/root/SettingsManager")
@onready var _stars: TextureRect = $Stars
@onready var _spark: TextureRect = $Spark
@onready var _earth: TextureRect = $Earth
@onready var _solar: SiderionIntroSolarSystem = $Solar
@onready var _spiral: TextureRect = $Spiral
@onready var _dawn: TextureRect = $Dawn
@onready var _veil: ColorRect = $Darkness
@onready var _ui: Control = $Interface/Safe
@onready var _caption: Label = $Interface/Safe/Caption
@onready var _logo: Control = $Interface/Safe/Logo
@onready var _motto: Label = $Interface/Safe/Motto
@onready var _pause: Button = $Interface/Safe/Buttons/Pause
@onready var _skip: Button = $Interface/Safe/Buttons/Skip
@onready var _score: AudioStreamPlayer = $Score
@onready var _voice: AudioStreamPlayer = $Narration


func _ready() -> void:
	_pause.pressed.connect(toggle_pause)
	_skip.pressed.connect(request_skip)
	_settings.changed.connect(_apply_preferences)
	resized.connect(_fit_safe_area)
	_fit_safe_area()
	_apply_preferences(&"")
	_apply_frame()
	_score.play()
	if narration != null:
		_voice.stream = narration
		_voice.play()


func _process(delta: float) -> void:
	if paused or _suspended or _ending:
		return
	elapsed = minf(elapsed + delta, DURATION)
	_apply_frame()
	if elapsed >= DURATION:
		_finish()


func _apply_frame() -> void:
	while shot < SHOT_STARTS.size() - 1 and elapsed >= SHOT_STARTS[shot + 1]:
		shot += 1
	var local: float = elapsed - SHOT_STARTS[shot]
	var reveal: float = smoothstep(0.0, 1.65, local)
	var sky_level: float = smoothstep(0.9, 5.8, elapsed)
	var drift: float = elapsed if _moving else 0.0
	_stars.modulate.a = sky_level * (0.50 if shot < 2 else 0.67)
	_stars.position = Vector2(-11.0 + 7.0 * sin(drift * 0.055), -9.0 + 5.0 * sin(drift * 0.075))
	_spark.modulate.a = smoothstep(0.4, 2.8, elapsed) * (1.0 - smoothstep(7.2, 9.65, elapsed)) * _glow
	_plate(_earth, 1, reveal)
	_solar.modulate.a = reveal if shot == 2 else (1.0 - reveal if shot == 3 else 0.0)
	_solar.visible = _solar.modulate.a > 0.0
	if _solar.visible:
		_solar.shot_time = clampf(elapsed - SHOT_STARTS[2], 0.0, 12.0)
		_solar.queue_redraw()
	_plate(_spiral, 3, reveal)
	_plate(_dawn, 4, reveal)
	_veil.modulate.a = smoothstep(54.0, 55.32, elapsed)
	_logo.modulate.a = smoothstep(54.65, 56.2, elapsed) * (1.0 - smoothstep(58.8, 60.0, elapsed))
	_motto.modulate.a = smoothstep(55.62, 56.82, elapsed) * (1.0 - smoothstep(58.8, 60.0, elapsed))
	_update_caption()


func _plate(layer: TextureRect, index: int, reveal: float) -> void:
	var opacity: float = 0.0
	if shot == index:
		opacity = reveal
	elif shot == index + 1:
		opacity = 1.0 - reveal if index == 1 else 1.0
	layer.visible = opacity > 0.0 and (shot <= index or reveal < 1.0)
	if not layer.visible:
		return
	layer.modulate.a = opacity
	var local: float = clampf(elapsed - SHOT_STARTS[index], 0.0, 12.0)
	var source: Vector2 = layer.texture.get_size()
	var ratio: float = (size.x / maxf(size.y, 1.0)) / (source.x / source.y)
	var zoom_pan: float = smoothstep(0.0, 12.0, local)
	var zoom: float = lerpf(0.89, 0.98, zoom_pan) if _moving else 0.98
	var crop: Vector2 = Vector2(minf(ratio, 1.0), minf(1.0 / ratio, 1.0)) * zoom
	var center: Vector2 = Vector2(0.5, 0.5).lerp(Vector2(0.5, 0.82), 1.0 - crop.y) if index == 4 else Vector2(0.5, 0.5)
	if _moving:
		center += Vector2(0.012, -0.008) * (zoom_pan - 0.5)
	var material: ShaderMaterial = layer.material as ShaderMaterial
	material.set_shader_parameter("crop", crop)
	material.set_shader_parameter("origin", center)
	material.set_shader_parameter("drift", local if _moving else 0.0)
	material.set_shader_parameter("glow", _glow)


func _update_caption() -> void:
	var opacity: float = 0.0
	for index: int in range(LINES.size()):
		if elapsed >= CAPTION_STARTS[index] and elapsed < CAPTION_ENDS[index]:
			_caption.text = LINES[index]
			var transition: float = 0.27 if not _moving else 0.76
			opacity = smoothstep(CAPTION_STARTS[index], CAPTION_STARTS[index] + transition, elapsed)
			opacity *= 1.0 - smoothstep(CAPTION_ENDS[index] - transition, CAPTION_ENDS[index], elapsed)
			break
	_caption.modulate.a = opacity
	_caption.visible = opacity > 0.0


func _apply_preferences(_key: StringName) -> void:
	_moving = bool(_settings.read(&"background_motion")) and not bool(_settings.read(&"reduce_motion"))
	_glow = 0.35 if bool(_settings.read(&"reduce_lights")) else 1.0
	_solar.moving = _moving
	_solar.glow = _glow
	var text_scale: float = float(_settings.read(&"text_size")) / 100.0
	var contrast: bool = bool(_settings.read(&"contrast"))
	for label: Label in [_caption, _motto]:
		label.add_theme_font_size_override("font_size", roundi(28.0 * text_scale))
		label.add_theme_color_override("font_color", Color.WHITE if contrast else Color("#f3ece0"))
		label.add_theme_constant_override("outline_size", 10 if contrast else 5)
	var ui_scale: float = float(_settings.read(&"interface_scale")) / 100.0
	for button: Button in [_pause, _skip]:
		button.add_theme_font_size_override("font_size", roundi(17.0 * ui_scale))
		button.custom_minimum_size = Vector2(99.0, 44.0) * ui_scale
	_apply_frame()


func _fit_safe_area() -> void:
	if not OS.has_feature("android"):
		return
	var native: Vector2 = Vector2(DisplayServer.window_get_size())
	var safe: Rect2i = DisplayServer.get_display_safe_area()
	if native.x <= 0.0 or native.y <= 0.0 or not safe.has_area():
		return
	var ratio: Vector2 = size / native
	_ui.offset_left = maxf(float(safe.position.x), 0.0) * ratio.x
	_ui.offset_top = maxf(float(safe.position.y), 0.0) * ratio.y
	_ui.offset_right = -maxf(native.x - safe.end.x, 0.0) * ratio.x
	_ui.offset_bottom = -maxf(native.y - safe.end.y, 0.0) * ratio.y


func _input(event: InputEvent) -> void:
	if _ending:
		return
	if event is InputEventScreenTouch:
		if event.pressed and _finger == NO_FINGER:
			for button: Button in [_pause, _skip]:
				if button.get_global_rect().has_point(event.position):
					_finger = event.index
					_pressed_button = button
					_press_at = event.position
					get_viewport().set_input_as_handled()
					break
		elif not event.pressed and event.index == _finger:
			var button: Button = _pressed_button
			_finger = NO_FINGER
			_pressed_button = null
			get_viewport().set_input_as_handled()
			if button != null and not event.canceled and event.position.distance_to(_press_at) < 14.0 \
				and button.get_global_rect().has_point(event.position):
				button.pressed.emit()
	elif event is InputEventScreenDrag and event.index == _finger:
		if event.position.distance_to(_press_at) >= 14.0:
			_pressed_button = null
		get_viewport().set_input_as_handled()
	elif event is InputEventKey and event.pressed and not event.echo:
		match event.keycode:
			KEY_ESCAPE:
				request_skip()
			KEY_SPACE:
				toggle_pause()
			_:
				return
		get_viewport().set_input_as_handled()


func _notification(what: int) -> void:
	if not is_node_ready() or _ending:
		return
	if what == NOTIFICATION_APPLICATION_PAUSED or what == NOTIFICATION_APPLICATION_FOCUS_OUT:
		_finger = NO_FINGER
		_pressed_button = null
	if what == NOTIFICATION_APPLICATION_PAUSED:
		_suspended = true
		_sync_audio_pause()
	elif what == NOTIFICATION_APPLICATION_RESUMED:
		_suspended = false
		_sync_audio_pause()


func toggle_pause() -> void:
	if _ending:
		return
	paused = not paused
	_sync_audio_pause()
	_pause.text = "RETOMAR" if paused else "PAUSAR"


func _sync_audio_pause() -> void:
	var silence: bool = paused or _suspended
	_score.stream_paused = silence
	_voice.stream_paused = silence


func request_skip() -> void:
	if _ending:
		return
	_ending = true
	var transition: Tween = create_tween().set_parallel(true).set_trans(Tween.TRANS_SINE)
	transition.tween_property($Interface/Curtain, "modulate:a", 1.0, 0.36)
	transition.tween_property(_score, "volume_db", -48.0, 0.36)
	transition.tween_property(_voice, "volume_db", -48.0, 0.36)
	await transition.finished
	_finish()


func _finish() -> void:
	_ending = true
	_score.stop()
	_voice.stop()
	if not finished.get_connections().is_empty():
		finished.emit()
	elif get_tree().current_scene == self:
		get_tree().change_scene_to_file("res://ui/menu/MainMenu.tscn")
