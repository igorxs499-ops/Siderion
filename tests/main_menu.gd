extends SceneTree

const BOOT: PackedScene = preload("res://ui/loading/LoadingScreen.tscn")

var _failed: bool = false


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	root.size = Vector2i(960, 540)
	var opening: SiderionLoadingScreen = BOOT.instantiate()
	root.add_child(opening)
	current_scene = opening
	if not _check(not opening.has_node("Canvas/Viewport/Courier"), "abertura sem a camada da nave"):
		return
	if not _check(await _wait_for_scene(&"MainMenu"), "abertura chega ao menu"):
		return
	await create_timer(0.75).timeout
	var menu: SiderionMainMenu = current_scene as SiderionMainMenu
	if not _check(not menu.has_node("Courier"), "menu principal sem a camada da nave"):
		return
	var first_intro: SiderionIntroCinematic = menu.get_node_or_null("IntroCinematic") as SiderionIntroCinematic
	if is_instance_valid(first_intro):
		var first_skip: Button = first_intro.get_node("Interface/Safe/Buttons/Skip")
		_tap(first_skip.get_global_rect().get_center())
		await create_timer(0.75).timeout
		if not _check(not is_instance_valid(first_intro) and FileAccess.file_exists(SiderionMainMenu.INTRO_SEEN_PATH),
			"pular a introdução inicial libera o menu e registra a primeira exibição"):
			return
	var carousel: SiderionCarousel = menu.get_node("SafeArea/Carousel")
	var sheet: Control = menu.get_node("SafeArea/Sheet")
	var center: Vector2 = carousel.global_position + Vector2(120, SiderionCarousel.CENTER_Y)
	var titles: PackedStringArray = []
	for label: Label in carousel.get_children():
		titles.append(label.text)
	if not _check(titles == PackedStringArray(["JOGAR", "CONFIGURAÇÕES", "CRÉDITOS"])
		and carousel.selected == SiderionCarousel.Option.PLAY, "menu contém três opções e inicia em JOGAR"):
		return

	_touch(2, center, true)
	_drag(2, center - Vector2(0, 45))
	await process_frame
	_drag(2, center - Vector2(0, 102))
	_touch(2, center - Vector2(0, 102), false)
	await create_timer(0.55).timeout
	if not _check(carousel.selected == SiderionCarousel.Option.CREDITS and carousel.active and not sheet.visible,
		"arrasto chega à última opção sem ativá-la"):
		return

	_key(KEY_UP)
	await create_timer(0.38).timeout
	_tap(center)
	await create_timer(0.40).timeout
	var settings: SiderionSettingsMenu = menu.get_node_or_null("SettingsMenu") as SiderionSettingsMenu
	if not _check(is_instance_valid(settings), "toque abre o menu independente de configurações"):
		return
	_key(KEY_ESCAPE)
	await create_timer(0.40).timeout
	if not _check(not is_instance_valid(settings) and carousel.selected == SiderionCarousel.Option.SETTINGS,
		"voltar das configurações preserva a seleção do carrossel"):
		return

	_wheel(MOUSE_BUTTON_WHEEL_DOWN)
	await create_timer(0.42).timeout
	_key(KEY_ENTER)
	await create_timer(0.33).timeout
	var credits: SiderionCreditsMenu = menu.get_node_or_null("CreditsMenu") as SiderionCreditsMenu
	if not _check(is_instance_valid(credits) and credits.entries.size() == 5,
		"roda e teclado abrem a cena oficial de Créditos"):
		return
	for entry: SiderionCreditEntry in credits.entries:
		if not _check(entry.attribution == "IGORSTA", "crédito mantém as atribuições solicitadas"):
			return
	var credit_scroll: Control = credits.get_node("Safe/Scroll")
	var point: Vector2 = credit_scroll.get_global_rect().get_center()
	var title: Label = credits.get_node("Safe/Header/Title")
	var title_position: Vector2 = title.global_position
	_touch(2, point, true)
	await create_timer(2.20).timeout
	if not _check(credits.scroll_offset == 0.0, "rolagem automática fica pausada enquanto toca"):
		return
	_drag(2, point - Vector2(0, 80))
	_touch(2, point - Vector2(0, 80), false)
	if not _check(credits.scroll_offset >= 78.0 and title.global_position == title_position,
		"rolagem manual move os nomes e mantém o título fixo"):
		return
	var at_release: float = credits.scroll_offset
	await create_timer(1.91).timeout
	if not _check(credits.scroll_offset > at_release, "rolagem automática retoma após soltar"):
		return
	var credits_back: Button = credits.get_node("Safe/Back")
	_tap(credits_back.get_global_rect().get_center())
	await create_timer(0.35).timeout
	if not _check(not is_instance_valid(credits) and carousel.selected == SiderionCarousel.Option.CREDITS,
		"VOLTAR dos Créditos preserva a seleção do menu"):
		return
	_wheel(MOUSE_BUTTON_WHEEL_DOWN)
	await create_timer(0.30).timeout
	if not _check(carousel.selected == SiderionCarousel.Option.CREDITS, "roda respeita o fim do carrossel"):
		return
	_key(KEY_ESCAPE)
	await create_timer(0.35).timeout
	if not _check(sheet.visible and menu.get_node("SafeArea/Sheet/Content/Title").text == "Sair de SIDÉRION",
		"Escape no menu abre a confirmação de encerramento"):
		return
	_key(KEY_ESCAPE)
	await create_timer(0.35).timeout

	for step: int in range(3):
		_key(KEY_UP)
		await create_timer(0.36).timeout
	if not _check(carousel.selected == SiderionCarousel.Option.PLAY and not sheet.visible,
		"seta respeita o início do carrossel"):
		return
	_tap(center)
	await create_timer(0.40).timeout
	var play_menu: SiderionPlayMenu = menu.get_node_or_null("PlayMenu") as SiderionPlayMenu
	if not _check(is_instance_valid(play_menu) and play_menu.selected == 0,
		"JOGAR abre a tela oficial e destaca Nova Jornada"):
		return
	var routes: Array[StringName] = []
	play_menu.new_journey_requested.connect(func() -> void: routes.append(&"nova"))
	play_menu.load_journey_requested.connect(func() -> void: routes.append(&"carregar"))
	play_menu.campaign_selection_requested.connect(func() -> void: routes.append(&"campanha"))
	var cards: VBoxContainer = play_menu.get_node("Safe/Panel/Cards")
	var direction: Vector2 = (cards.get_child(1) as Button).get_global_rect().get_center()
	_touch(2, direction, true)
	_drag(2, direction - Vector2(0, 44))
	await process_frame
	_drag(2, direction - Vector2(0, 116))
	_touch(2, direction - Vector2(0, 116), false)
	await create_timer(0.36).timeout
	if not _check(play_menu.selected >= 1 and routes.is_empty(), "deslize seleciona sem ativação"):
		return
	_tap((cards.get_child(0) as Button).get_global_rect().get_center())
	var intro: SiderionIntroCinematic = menu.get_node_or_null("IntroCinematic") as SiderionIntroCinematic
	if not _check(is_instance_valid(intro) and not play_menu.visible and routes == [&"nova"],
		"Nova Jornada abre a introdução sob demanda"):
		return
	await process_frame
	await process_frame
	intro.notification(Node.NOTIFICATION_APPLICATION_FOCUS_OUT)
	var before_suspend: float = intro.elapsed
	intro.notification(Node.NOTIFICATION_APPLICATION_PAUSED)
	await create_timer(0.15).timeout
	if not _check(intro.elapsed == before_suspend, "intro congela com o aplicativo em segundo plano"):
		return
	intro.notification(Node.NOTIFICATION_APPLICATION_RESUMED)
	await create_timer(0.15).timeout
	if not _check(intro.elapsed > before_suspend and not intro.paused, "perda de foco não impede a retomada"):
		return
	var pause: Button = intro.get_node("Interface/Safe/Buttons/Pause")
	var score: AudioStreamPlayer = intro.get_node("Score")
	var narration: AudioStreamPlayer = intro.get_node("Narration")
	_tap(pause.get_global_rect().get_center())
	if not _check(intro.paused and score.stream_paused and score.bus == &"Music"
		and narration.bus == &"Dialogue", "introdução pausa a trilha e mantém o barramento de Diálogos"):
		return
	intro.notification(Node.NOTIFICATION_APPLICATION_PAUSED)
	intro.notification(Node.NOTIFICATION_APPLICATION_RESUMED)
	if not _check(intro.paused, "retomar o aplicativo preserva a pausa escolhida pelo jogador"):
		return
	var skip: Button = intro.get_node("Interface/Safe/Buttons/Skip")
	_tap(skip.get_global_rect().get_center())
	await create_timer(0.75).timeout
	if not _check(not is_instance_valid(intro) and play_menu.visible and play_menu.selected == 0,
		"PULAR retorna ao menu Jogar com a seleção preservada"):
		return
	for i: int in range(1, cards.get_child_count()):
		_tap((cards.get_child(i) as Button).get_global_rect().get_center())
	if not _check(routes == [&"nova", &"carregar", &"campanha"] and current_scene == menu,
		"toque emite os três sinais para as próximas etapas sem trocar a cena"):
		return
	_key(KEY_UP)
	if not _check(play_menu.selected == 1, "seta navega na tela JOGAR"):
		return
	_wheel(MOUSE_BUTTON_WHEEL_DOWN)
	if not _check(play_menu.selected == 2, "roda navega na tela JOGAR"):
		return
	var back: Button = play_menu.get_node("Safe/Back")
	_tap(back.get_global_rect().get_center())
	await create_timer(0.38).timeout
	if not _check(not is_instance_valid(play_menu) and current_scene == menu
		and carousel.selected == SiderionCarousel.Option.PLAY, "VOLTAR preserva a seleção anterior"):
		return
	(menu.get_node("Music") as AudioStreamPlayer).stop()
	(menu.get_node("Sound") as AudioStreamPlayer).stop()
	menu.queue_free()
	await create_timer(0.11).timeout
	print("Menu: abertura, gestos, Configurações, JOGAR, Créditos e retorno passaram.")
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
