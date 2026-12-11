class_name SiderionSettings
extends Node
## Preferências locais. O preset econômico renderiza o jogo no viewport base.

const PATH: String = "user://siderion-settings.cfg"
const FPS_VALUES: PackedInt32Array = [30, 60, 0]

var volume: float = 0.85
var economical: bool = false
var fps_index: int = 1


func _ready() -> void:
	var settings: ConfigFile = ConfigFile.new()
	if settings.load(PATH) == OK:
		volume = clampf(float(settings.get_value("audio", "volume", volume)), 0.0, 1.0)
		economical = bool(settings.get_value("display", "economical", economical))
		fps_index = clampi(int(settings.get_value("display", "fps_index", fps_index)), 0, FPS_VALUES.size() - 1)
	_apply()


func _apply() -> void:
	var master: int = AudioServer.get_bus_index(&"Master")
	AudioServer.set_bus_mute(master, is_zero_approx(volume))
	AudioServer.set_bus_volume_db(master, linear_to_db(maxf(volume, 0.001)))
	Engine.max_fps = FPS_VALUES[fps_index]
	get_tree().root.content_scale_mode = Window.CONTENT_SCALE_MODE_VIEWPORT if economical else Window.CONTENT_SCALE_MODE_CANVAS_ITEMS


func update_volume(amount: float) -> void:
	volume = amount
	_apply()


func update_quality(index: int) -> void:
	economical = index == 1
	_apply()


func update_fps(index: int) -> void:
	fps_index = index
	_apply()


func save() -> Error:
	var settings: ConfigFile = ConfigFile.new()
	settings.set_value("audio", "volume", volume)
	settings.set_value("display", "economical", economical)
	settings.set_value("display", "fps_index", fps_index)
	return settings.save(PATH)
