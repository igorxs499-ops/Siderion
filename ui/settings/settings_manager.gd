class_name SiderionSettings
extends Node

signal changed(key: StringName)
signal save_failed

const PATH: String = "user://settings.cfg"
const VERSION: int = 1
const FPS_VALUES: PackedInt32Array = [30, 60, 90, 120, 0]
const AUDIO: Dictionary[StringName, StringName] = {
	&"volume": &"Master", &"music": &"Music", &"sfx": &"SFX",
	&"ambience": &"Ambience", &"interface": &"Interface", &"dialogue": &"Dialogue",
}
const DEFAULTS: Dictionary[StringName, Variant] = {
	&"autosave": true, &"flight_light": true, &"fps": 60, &"fullscreen": false, &"haptics": true,
	&"preset": 2, &"render_scale": 100, &"particles": 65, &"atmosphere": true,
	&"glow": true, &"background_motion": true, &"fps_counter": false,
	&"volume": 85, &"music": 90, &"sfx": 100, &"ambience": 90, &"interface": 85,
	&"dialogue": 100, &"mute": false,
	&"joystick_size": 100, &"joystick_opacity": 100, &"sensitivity": 100, &"dead_zone": 15,
	&"dynamic_joystick": false, &"left_handed": false, &"control_inset_x": 32,
	&"control_inset_y": 30, &"haptic_strength": 55,
	&"text_size": 100, &"interface_scale": 100, &"contrast": false,
	&"reduce_motion": false, &"reduce_lights": false, &"indicators": true,
}
const RANGES: Dictionary[StringName, Vector2i] = {
	&"preset": Vector2i(0, 4), &"render_scale": Vector2i(50, 100),
	&"particles": Vector2i(0, 100), &"joystick_size": Vector2i(70, 130),
	&"joystick_opacity": Vector2i(25, 100), &"sensitivity": Vector2i(50, 150),
	&"dead_zone": Vector2i(0, 40), &"control_inset_x": Vector2i(10, 120),
	&"control_inset_y": Vector2i(10, 105), &"haptic_strength": Vector2i(0, 100),
	&"text_size": Vector2i(90, 140), &"interface_scale": Vector2i(90, 125),
}
const GRAPHICS_KEYS: Array[StringName] = [
	&"render_scale", &"particles", &"atmosphere", &"glow", &"background_motion",
]
const PRESETS: Array[Array] = [
	[50, 0, false, false, false], [75, 30, true, false, true],
	[100, 65, true, true, true], [100, 100, true, true, true],
]

var _values: Dictionary[StringName, Variant] = {}
var _save_timer: Timer
var _dirty: bool = false


func _ready() -> void:
	_save_timer = Timer.new()
	_save_timer.one_shot = true
	_save_timer.wait_time = 0.32
	add_child(_save_timer)
	_save_timer.timeout.connect(_flush_delayed)
	_load()
	_apply(&"")
	get_tree().node_added.connect(_route_boot_sound)



func _route_boot_sound(node: Node) -> void:
	if node is AudioStreamPlayer and node.get_parent().scene_file_path == "res://ui/loading/LoadingScreen.tscn":
		node.bus = &"Ambience" if node.name == &"Ambient" else &"SFX"


func read(key: StringName) -> Variant:
	return _values.get(key, DEFAULTS.get(key))


func update(key: StringName, proposed: Variant) -> void:
	if not DEFAULTS.has(key):
		return
	if key == &"preset":
		var index: int = int(_validated(key, proposed))
		if index < PRESETS.size():
			var preset: Array = PRESETS[index]
			for i: int in range(GRAPHICS_KEYS.size()):
				_put(GRAPHICS_KEYS[i], preset[i])
		_put(&"preset", index)
		return
	if _put(key, _validated(key, proposed)) and GRAPHICS_KEYS.has(key):
		_put(&"preset", 4)


func restore_defaults() -> void:
	_values = DEFAULTS.duplicate()
	_apply(&"")
	_queue_save()
	changed.emit(&"")


func flush() -> Error:
	if not _dirty:
		return OK
	_save_timer.stop()
	var config: ConfigFile = ConfigFile.new()
	config.set_value("schema", "version", VERSION)
	for key: StringName in DEFAULTS:
		config.set_value("preferences", key, _values[key])
	var temporary: String = PATH + ".tmp"
	var error: Error = config.save(temporary)
	if error == OK:
		error = DirAccess.rename_absolute(temporary, PATH)
	if error == OK:
		_dirty = false
	else:
		save_failed.emit()
	return error


func pulse(duration_ms: int = 22) -> void:
	if OS.has_feature("android") and bool(read(&"haptics")):
		var intensity: float = float(read(&"haptic_strength")) / 100.0
		if intensity > 0.0:
			Input.vibrate_handheld(duration_ms, intensity)


func _put(key: StringName, value: Variant) -> bool:
	if _values.get(key) == value:
		return false
	_values[key] = value
	_apply(key)
	_queue_save()
	changed.emit(key)
	return true


func _load() -> void:
	_values = DEFAULTS.duplicate()
	var config: ConfigFile = ConfigFile.new()
	var status: Error = config.load(PATH)
	if status == OK and config.get_value("schema", "version", 0) == VERSION:
		for key: StringName in DEFAULTS:
			_values[key] = _validated(key, config.get_value("preferences", key, DEFAULTS[key]))
	elif status == ERR_FILE_NOT_FOUND:
		var legacy: ConfigFile = ConfigFile.new()
		if legacy.load("user://siderion-settings.cfg") == OK:
			var old_volume: Variant = legacy.get_value("audio", "volume", 0.85)
			if old_volume is float or old_volume is int:
				_values[&"volume"] = _validated(&"volume", roundi(float(old_volume) * 100.0))
			var old_fps: Variant = legacy.get_value("display", "fps_index", 1)
			var fps_options: PackedInt32Array = [30, 60, 0]
			if old_fps is int and old_fps >= 0 and old_fps < fps_options.size():
				_values[&"fps"] = fps_options[int(old_fps)]
			if legacy.get_value("display", "economical", false) == true:
				_values[&"render_scale"] = 75
				_values[&"preset"] = 4
			_queue_save()
	else:
		_queue_save()


func _validated(key: StringName, raw: Variant) -> Variant:
	var fallback: Variant = DEFAULTS[key]
	if fallback is bool:
		return raw if raw is bool else fallback
	if not raw is int and not raw is float:
		return fallback
	if not is_finite(float(raw)):
		return fallback
	if key == &"fps":
		return int(raw) if FPS_VALUES.has(int(raw)) else fallback
	var span: Vector2i = RANGES.get(key, Vector2i(0, 100))
	return roundi(clampf(float(raw), float(span.x), float(span.y)))


func _apply(key: StringName) -> void:
	if key == &"" or key == &"fps":
		Engine.max_fps = int(read(&"fps"))
	if (key == &"" or key == &"fullscreen") and not OS.has_feature("mobile") and DisplayServer.get_name() != "headless":
		get_tree().root.mode = Window.MODE_FULLSCREEN if bool(read(&"fullscreen")) else Window.MODE_WINDOWED
	if key == &"" or key == &"mute" or AUDIO.has(key):
		for setting: StringName in AUDIO:
			var bus: int = AudioServer.get_bus_index(AUDIO[setting])
			var level: float = float(read(setting)) / 100.0
			AudioServer.set_bus_volume_db(bus, linear_to_db(maxf(level, 0.001)))
			AudioServer.set_bus_mute(bus, is_zero_approx(level) or (setting == &"volume" and bool(read(&"mute"))))


func _queue_save() -> void:
	_dirty = true
	_save_timer.start()


func _flush_delayed() -> void:
	flush()


func _notification(what: int) -> void:
	if _dirty and (what == NOTIFICATION_APPLICATION_PAUSED or what == NOTIFICATION_APPLICATION_FOCUS_OUT or what == NOTIFICATION_WM_CLOSE_REQUEST):
		flush()
