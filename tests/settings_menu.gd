extends SceneTree

const SCENE: PackedScene = preload("res://ui/settings/SettingsMenu.tscn")

var _preferences: SiderionSettings
var _screen: SiderionSettingsMenu
var _list: VBoxContainer


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	root.size = Vector2i(960, 540)
	_preferences = root.get_node("SettingsManager") as SiderionSettings
	_preferences.restore_defaults()
	_screen = SCENE.instantiate() as SiderionSettingsMenu
	root.add_child(_screen)
	_list = _screen.get_node("Safe/Right/Contents/Scroll/List")
	await create_timer(0.12).timeout

	var fps_row: SiderionSettingRow = _list.get_node("fps")
	var arrow: Button = fps_row.shape.get_child(fps_row.shape.get_child_count() - 1)
	_tap(arrow.get_global_rect().get_center())
	await process_frame
	await process_frame
	if not _check(Engine.max_fps == 90 and fps_row.value_text.text == "90 FPS", "seletor aplica o limite de FPS"):
		return

	await _category(1)
	var preset: SiderionSettingRow = _list.get_node("preset")
	(preset.shape.get_child(2) as Button).pressed.emit()
	var viewport: SubViewport = _screen.get_node("Backdrop/OrbitalViewport")
	if not _check(_preferences.read(&"preset") == 1 and _preferences.read(&"render_scale") == 75
		and _preferences.read(&"particles") == 30, "preset modifica parâmetros individuais"):
		return
	var before: Vector2i = viewport.size
	(_list.get_node("render_scale") as SiderionSettingRow).slider.value = 50.0
	if not _check(viewport.size.x < before.x and _preferences.read(&"preset") == 4,
		"escala reduz a resolução do SubViewport e ativa Personalizada"):
		return

	var scroll: ScrollContainer = _screen.get_node("Safe/Right/Contents/Scroll")
	var swipe_origin: Vector2 = scroll.get_global_rect().position + Vector2(110.0, 208.0)
	_touch(swipe_origin, true)
	_drag(swipe_origin - Vector2(0.0, 65.0))
	await process_frame
	_drag(swipe_origin - Vector2(0.0, 125.0))
	_touch(swipe_origin - Vector2(0.0, 125.0), false)
	await create_timer(0.25).timeout
	if not _check(scroll.scroll_vertical > 125 and _screen.category == 1, "arrasto rola com inércia"):
		return

	await _category(2)
	(_list.get_node("music") as SiderionSettingRow).slider.value = 40.0
	(_list.get_node("ambience") as SiderionSettingRow).slider.value = 20.0
	(_list.get_node("dialogue") as SiderionSettingRow).slider.value = 70.0
	var music: int = AudioServer.get_bus_index(&"Music")
	var ambience: int = AudioServer.get_bus_index(&"Ambience")
	var dialogue: int = AudioServer.get_bus_index(&"Dialogue")
	var master: int = AudioServer.get_bus_index(&"Master")
	_preferences.update(&"mute", true)
	if not _check(AudioServer.is_bus_mute(master)
		and absf(AudioServer.get_bus_volume_db(music) - linear_to_db(0.4)) < 0.1
		and absf(AudioServer.get_bus_volume_db(ambience) - linear_to_db(0.2)) < 0.1
		and absf(AudioServer.get_bus_volume_db(dialogue) - linear_to_db(0.7)) < 0.1,
		"volumes independentes e silêncio aplicado ao barramento Master"):
		return
	_preferences.update(&"mute", false)

	await _category(3)
	var joystick: StageJoystick = _list.get_node("Preview/Joystick") as StageJoystick
	if joystick == null:
		joystick = _list.get_child(0).get_child(2) as StageJoystick
	var center: Vector2 = joystick.get_global_rect().get_center()
	_touch(center, true)
	_drag(center + Vector2(40, 0))
	if not _check(joystick.direction.x > 0.5, "prévia recebe arrasto real no joystick"):
		return
	_touch(center + Vector2(40, 0), false)
	_preferences.update(&"left_handed", true)
	_preferences.update(&"joystick_opacity", 50)
	if not _check(joystick.anchor_left == 1.0 and is_equal_approx(joystick.self_modulate.a, 0.50)
		and joystick.direction == Vector2.ZERO, "prévia espelha, altera opacidade e solta o movimento"):
		return

	await _category(4)
	_preferences.update(&"text_size", 120)
	_preferences.update(&"reduce_motion", true)
	_preferences.update(&"contrast", true)
	var row: SiderionSettingRow = _list.get_node("text_size")
	if not _check(row.caption.get_theme_font_size("font_size") == 25, "acessibilidade altera o tamanho do texto"):
		return
	await create_timer(0.45).timeout
	var config: ConfigFile = ConfigFile.new()
	if not _check(config.load(SiderionSettings.PATH) == OK and config.get_value("schema", "version") == 1
		and config.get_value("preferences", "text_size") == 120, "gravação automática versionada"):
		return

	var restore: Button = _screen.get_node("Safe/Right/Contents/Footer/Restore")
	restore.pressed.emit()
	if not _check(_preferences.read(&"text_size") == 120 and _screen.get_node("Confirm").visible,
		"restaurar exige confirmação"):
		return
	(_screen.get_node("Confirm/Card/Content/Actions/Restore") as Button).pressed.emit()
	if not _check(_preferences.read(&"text_size") == 100 and Engine.max_fps == 60,
		"restauração volta aos padrões"):
		return

	var sky: TextureRect = viewport.get_node("Horizon")
	var material: ShaderMaterial = sky.material as ShaderMaterial
	var phase: float = float(material.get_shader_parameter("phase"))
	await create_timer(0.12).timeout
	if not _check(viewport.get_child_count() == 1 and float(material.get_shader_parameter("phase")) > phase,
		"fundo orbital mantém a animação sem a camada da nave"):
		return
	_preferences.update(&"reduce_motion", true)
	phase = float(material.get_shader_parameter("phase"))
	await create_timer(0.12).timeout
	if not _check(is_equal_approx(float(material.get_shader_parameter("phase")), phase),
		"redução de movimento pausa o fundo orbital"):
		return
	_screen.queue_free()
	await create_timer(0.12).timeout
	print("Configurações: toque, inércia, vídeo, áudio, joystick, acessibilidade, persistência e órbita passaram.")
	quit(0)


func _category(index: int) -> void:
	var items: VBoxContainer = _screen.get_node("Safe/Left/Categories")
	(items.get_child(index) as Button).pressed.emit()
	await create_timer(0.28).timeout


func _tap(point: Vector2) -> void:
	_touch(point, true)
	_touch(point, false)


func _touch(point: Vector2, down: bool) -> void:
	var event: InputEventScreenTouch = InputEventScreenTouch.new()
	event.index = 2
	event.position = point
	event.pressed = down
	root.push_input(event, true)


func _drag(point: Vector2) -> void:
	var event: InputEventScreenDrag = InputEventScreenDrag.new()
	event.index = 2
	event.position = point
	root.push_input(event, true)


func _check(passed: bool, description: String) -> bool:
	if not passed:
		push_error("Falha: " + description)
		quit(1)
	return passed
