extends SceneTree

const BOOT: PackedScene = preload("res://ui/loading/LoadingScreen.tscn")

var _failed: bool = false


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	var opening: SiderionLoadingScreen = BOOT.instantiate()
	root.add_child(opening)
	current_scene = opening
	if not _check(await _wait_for_scene(&"MainMenu"), "abertura chega ao menu"):
		return
	await create_timer(0.75).timeout
	var menu: SiderionMainMenu = current_scene as SiderionMainMenu
	var preferences: SiderionSettings = root.get_node("SiderionPreferences")
	var carousel: SiderionCarousel = menu.get_node("SafeArea/Carousel")
	var sheet: Control = menu.get_node("SafeArea/Sheet")
	var center: Vector2 = carousel.global_position + Vector2(120, SiderionCarousel.CENTER_Y)
	if not _check(carousel.selected == 1, "JOGAR é a seleção inicial"):
		return

	_touch(2, center, true)
	_drag(2, center - Vector2(0, 45))
	await process_frame
	_drag(2, center - Vector2(0, 102))
	_touch(2, center - Vector2(0, 102), false)
	await create_timer(0.55).timeout
	if not _check(carousel.selected >= 3 and not sheet.visible, "arrasto tem inércia e não ativa opção"):
		return

	while carousel.selected > 2:
		_key(KEY_UP)
		await create_timer(0.38).timeout
	_tap(center)
	await create_timer(0.40).timeout
	if not _check(sheet.visible and menu.get_node("SafeArea/Sheet/Content/Title").text == "Configurações",
		"toque abre Configurações"):
		return

	var quality: Button = menu.get_node("SafeArea/Sheet/Content/Settings/Quality")
	var fps: Button = menu.get_node("SafeArea/Sheet/Content/Settings/Fps")
	var accept: Button = menu.get_node("SafeArea/Sheet/Content/Actions/Accept")
	var back: Button = menu.get_node("SafeArea/Sheet/Content/Actions/Back")
	_tap(quality.get_global_rect().get_center())
	await process_frame
	await process_frame
	_tap(fps.get_global_rect().get_center())
	await process_frame
	await process_frame
	var slider: HSlider = menu.get_node("SafeArea/Sheet/Content/Settings/Volume")
	var slider_point: Vector2 = slider.get_global_rect().position + slider.size * Vector2(0.35, 0.5)
	_tap(slider_point)
	await process_frame
	await process_frame
	if not _check(root.content_scale_mode == Window.CONTENT_SCALE_MODE_VIEWPORT and Engine.max_fps == 0
		and preferences.volume < 0.55, "toque aplica qualidade, limite de FPS e volume"):
		return
	_tap(back.get_global_rect().get_center())
	await create_timer(0.35).timeout
	var saved: ConfigFile = ConfigFile.new()
	if not _check(not sheet.visible and carousel.selected == 2
		and saved.load(preferences.PATH) == OK and saved.get_value("display", "economical"),
		"configurações são gravadas e o carrossel mantém a seleção"):
		return
	preferences.update_quality(0)
	preferences.update_fps(1)
	preferences.update_volume(0.85)
	preferences.save()

	_wheel(MOUSE_BUTTON_WHEEL_DOWN)
	await create_timer(0.42).timeout
	_key(KEY_ENTER)
	await create_timer(0.33).timeout
	if not _check(sheet.visible and menu.get_node("SafeArea/Sheet/Content/Title").text == "Créditos",
		"roda e teclado abrem Créditos"):
		return
	_key(KEY_ESCAPE)
	await create_timer(0.35).timeout
	_key(KEY_ESCAPE)
	await create_timer(0.35).timeout
	if not _check(sheet.visible and menu.get_node("SafeArea/Sheet/Content/Title").text == "Sair de SIDÉRION",
		"SAIR pede confirmação"):
		return
	_key(KEY_ESCAPE)
	await create_timer(0.35).timeout

	for step: int in range(3):
		_key(KEY_UP)
		await create_timer(0.36).timeout
	_key(KEY_ENTER)
	await create_timer(0.35).timeout
	if not _check(carousel.selected == 0 and not sheet.visible and current_scene == menu,
		"CONTINUAR desabilitado sem salvamento"):
		return
	_key(KEY_DOWN)
	await create_timer(0.36).timeout
	_tap(center)
	if not _check(await _wait_for_scene(&"EmptyGameplay"), "JOGAR abre diretamente o fundo cinza"):
		return
	await process_frame
	var camera: StageFollowCamera = current_scene.get_node("Camera") as StageFollowCamera
	var background: ColorRect = current_scene.get_node("Backdrop/Background") as ColorRect
	if not _check(not is_instance_valid(menu) and current_scene.get_child_count() == 2
		and background.color == Color(0.30, 0.30, 0.30) and camera.is_current()
		and camera.zoom.is_equal_approx(Vector2(1.25, 1.25)) and camera.position_smoothing_enabled
		and camera.position_smoothing_speed == 7.0 and camera.world_bounds == Rect2i(0, 0, 1920, 1152),
		"fundo vazio com zoom, suavização e limites da câmera anterior"):
		return
	print("Menu: abertura, gestos, preferências, submenus e transição direta ao fundo cinza passaram.")
	quit(0)


func _wait_for_scene(expected: StringName) -> bool:
	var deadline: int = Time.get_ticks_msec() + 15000
	while (current_scene == null or current_scene.name != expected) and Time.get_ticks_msec() < deadline:
		await process_frame
	return current_scene != null and current_scene.name == expected


func _key(code: Key) -> void:
	var event: InputEventKey = InputEventKey.new()
	event.keycode = code
	event.pressed = true
	root.push_input(event, true)


func _wheel(button: MouseButton) -> void:
	var event: InputEventMouseButton = InputEventMouseButton.new()
	event.button_index = button
	event.pressed = true
	root.push_input(event, true)


func _touch(index: int, point: Vector2, down: bool) -> void:
	var event: InputEventScreenTouch = InputEventScreenTouch.new()
	event.index = index
	event.position = point
	event.pressed = down
	root.push_input(event, true)


func _drag(index: int, point: Vector2) -> void:
	var event: InputEventScreenDrag = InputEventScreenDrag.new()
	event.index = index
	event.position = point
	root.push_input(event, true)


func _tap(point: Vector2) -> void:
	_touch(2, point, true)
	_touch(2, point, false)


func _check(passed: bool, description: String) -> bool:
	if not passed and not _failed:
		_failed = true
		push_error("Falha: " + description)
		quit(1)
	return passed
