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
	if not _check(opening.load_on_main_thread and opening.real_progress == 0.0
		and ResourceLoader.load_threaded_get_status(opening.target_scene) == ResourceLoader.THREAD_LOAD_INVALID_RESOURCE,
		"a abertura inicia sem esperar uma tarefa do carregador em segundo plano"):
		return
	if not _check(await _wait_for_scene(&"MainMenu"), "abertura chega ao menu"):
		return
	await create_timer(0.75).timeout
	var menu: SiderionMainMenu = current_scene as SiderionMainMenu
	if not _check(not menu.has_node("Courier"), "menu principal sem a camada da nave"):
		return
	if not _check(not menu.has_node("IntroCinematic"), "iniciar o aplicativo não abre a introdução"):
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
	if not _check(is_instance_valid(play_menu) and play_menu.selected == 0 and not menu.has_node("IntroCinematic"),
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
	var intro: SiderionIntroCinematic = menu.get_node_or_null("IntroCinematic")
	if not _check(is_instance_valid(intro) and not play_menu.visible and routes == [&"nova"]
		and not menu.has_node("NewJourneyMenu"), "Nova Jornada abre a introdução antes da Identidade"):
		return
	await create_timer(0.33).timeout
	var voice: AudioStreamPlayer = intro.get_node("Narration")
	if not _check(voice.playing and intro.elapsed > 0.0, "cinemática avança com a narração"):
		return
	_tap((intro.get_node("Interface/Safe/Buttons/Skip") as Button).get_global_rect().get_center())
	await create_timer(0.48).timeout
	var journey: SiderionNewJourneyMenu = menu.get_node_or_null("NewJourneyMenu")
	if not _check(is_instance_valid(journey) and not is_instance_valid(intro), "Pular abre Identidade e encerra a introdução"):
		return
	await create_timer(0.35).timeout
	if not await _exercise_identity(journey) or not await _exercise_difficulty(journey):
		return
	_tap((journey.get_node("Safe/Back") as Button).get_global_rect().get_center())
	await create_timer(0.50).timeout
	if not _check(not is_instance_valid(journey) and play_menu.visible and play_menu.selected == 0,
		"VOLTAR de Identidade retorna ao menu Jogar"):
		return
	_tap((cards.get_child(0) as Button).get_global_rect().get_center())
	intro = menu.get_node("IntroCinematic") as SiderionIntroCinematic
	intro.elapsed = SiderionIntroCinematic.DURATION - 0.015
	await create_timer(0.30).timeout
	journey = menu.get_node_or_null("NewJourneyMenu") as SiderionNewJourneyMenu
	if not _check(is_instance_valid(journey) and not is_instance_valid(intro), "fim da timeline também abre Identidade"):
		return
	if not _check(journey.draft.given_name == "Ana-María" and journey.draft.country_name() == "São Tomé e Príncipe"
		and journey.draft.submitted_identity[&"gender"] == "Feminino", "rascunho permanece na memória ao reabrir"):
		return
	_key(KEY_ESCAPE)
	await create_timer(0.45).timeout
	for i: int in range(1, cards.get_child_count()):
		_tap((cards.get_child(i) as Button).get_global_rect().get_center())
		await process_frame
		if not _check(menu._library.visible, "abre painel da campanha ou salvamento"):
			return
		_key(KEY_ESCAPE)
		await process_frame
	if not _check(routes == [&"nova", &"nova", &"carregar", &"campanha"] and current_scene == menu,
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
	print("Menu: abertura, gestos, Configurações, JOGAR, Créditos, Identidade, Dificuldade, Aparência, introdução e retorno passaram.")
	quit(0)


func _exercise_identity(journey: SiderionNewJourneyMenu) -> bool:
	var step: SiderionIdentityStep = journey.get_node("Safe/IdentityStep")
	var next: Button = journey.get_node("Safe/Next")
	var progress: HBoxContainer = journey.get_node("Safe/Progress")
	var name: LineEdit = step.find_child("Nome", true, false)
	var surname: LineEdit = step.find_child("Sobrenome", true, false)
	var values: Array[Label] = step.get("_values")
	if not _check(progress.get_child_count() == 7 and next.disabled and name.text.is_empty()
		and surname.text.is_empty() and values[0].text == "—" and values[2].text == "—", "rascunho começa vazio e Próximo indisponível"):
		return false
	_tap(name.get_global_rect().get_center())
	if not _check(name.has_focus() and name.virtual_keyboard_enabled and surname.max_length == 24,
		"toque foca o campo e ambos os nomes limitam 24 caracteres"):
		return false
	var safe: Control = journey.get_node("Safe")
	var form: ScrollContainer = step.get("_form")
	safe.offset_bottom = -260.0
	journey.set("_keyboard_height", 260.0)
	journey.call("_fit_safe_area")
	await process_frame
	await process_frame
	if not _check(not next.visible and form.get_global_rect().grow(1.0).encloses(name.get_global_rect())
		and name.has_focus(), "área simulada do teclado mantém o campo focado visível"):
		return false
	safe.offset_bottom = 0.0
	journey.set("_keyboard_height", 0.0)
	journey.call("_fit_safe_area")
	await process_frame
	await process_frame
	_edit(name, "123")
	if not _check(name.text.is_empty() and next.disabled, "dígitos bloqueados"):
		return false
	_edit(name, "A".repeat(30))
	if not _check(name.text.length() == 24, "limite de 24 caracteres"):
		return false
	_edit(name, "Ana-María")
	_edit(surname, "  D’Ávila  ")
	surname.grab_focus()
	name.grab_focus()
	if not _check(surname.text == "D’Ávila" and values[0].text == "Ana-María D’Ávila",
		"acentos, hífen, apóstrofo e limpeza dos espaços atualizam o documento"):
		return false

	var button: Button = step.find_child("Nationality", true, false)
	_tap(button.get_global_rect().get_center())
	await process_frame
	await process_frame
	var popup: PanelContainer = step.get_node("Selector")
	var options: Array[Button] = step.get("_options")
	var result: ScrollContainer = popup.find_child("Options", true, false)
	if not _check(popup.visible and options.size() == 249 and options[0].icon != null,
		"seletor local contém todas as entradas com bandeiras"):
		return false
	var point: Vector2 = result.get_global_rect().get_center()
	_touch(3, point, true)
	_drag(3, point - Vector2(0, 80))
	_touch(3, point - Vector2(0, 80), false)
	await create_timer(0.20).timeout
	if not _check(result.scroll_vertical > 50 and journey.draft.country_index == -1,
		"rolagem por toque sem seleção acidental"):
		return false
	var search: LineEdit = popup.find_child("Search", true, false)
	_edit(search, "sao tome")
	await process_frame
	await process_frame
	var pick: Button
	for option: Button in options:
		if option.visible:
			pick = option
			break
	if not _check(is_instance_valid(pick) and pick.text == "São Tomé e Príncipe", "busca desconsidera acentos"):
		return false
	_tap(pick.get_global_rect().get_center())
	await process_frame
	if not _check(values[1].text == "São Tomé e Príncipe" and next.disabled, "nacionalidade entra na ficha"):
		return false

	var gender: Button = step.find_child("Gender", true, false)
	_tap(gender.get_global_rect().get_center())
	await process_frame
	await process_frame
	options = step.get("_options")
	if not _check(options.size() == 2 and options[0].text == "Masculino" and options[1].text == "Feminino",
		"as duas opções de gênero estão disponíveis"):
		return false
	_tap(options[1].get_global_rect().get_center())
	await process_frame
	if not _check(not next.disabled and values[2].text == "Feminino", "Próximo habilita com os quatro campos"):
		return false
	_tap(next.get_global_rect().get_center())
	await process_frame
	return _check(journey.visible and journey.draft.submitted_identity.get(&"country_code") == "ST"
		and journey.get_node("Safe/DifficultyStep").visible, "Próximo confirma Identidade e abre Dificuldade")


func _exercise_difficulty(journey: SiderionNewJourneyMenu) -> bool:
	var step: SiderionDifficultyStep = journey.get_node("Safe/DifficultyStep")
	var identity: SiderionIdentityStep = journey.get_node("Safe/IdentityStep")
	var original: Dictionary[StringName, String] = journey.draft.submitted_identity.duplicate()
	var title: Label = step.find_child("DifficultyTitle", true, false)
	var description: Label = step.find_child("DifficultyDescription", true, false)
	var image: TextureRect = step.find_child("Illustration", true, false)
	var previous: TextureRect = step.find_child("PreviousIllustration", true, false)
	var traits: ScrollContainer = step.find_child("Traits", true, false)
	var back: Button = journey.get_node("Safe/Back")
	var next: Button = journey.get_node("Safe/Next")
	var sky: TextureRect = journey.get_node("LaunchHall")
	await create_timer(0.28).timeout
	if not _check(step.selected.id == &"astronaut" and not identity.visible and title.text == "Astronauta",
		"Astronauta vem selecionado por padrão"):
		return false
	var ids: Array[StringName] = SiderionDifficultyDefinition.IDS
	for id: StringName in ids:
		var card: Button = step.find_child(String(id), true, false)
		var before: Texture2D = image.texture
		_tap(card.get_global_rect().get_center())
		var count: int = 0
		for option: StringName in ids:
			count += int((step.find_child(String(option), true, false) as Button).button_pressed)
		if not _check(step.selected.id == id and count == 1 and title.text == step.selected.title
			and description.text == step.selected.description and image.texture.resource_path.ends_with(String(id) + ".webp")
			and traits.get_child(0).get_child_count() == step.selected.traits.size()
			and previous.texture == before, "troca exclusiva atualiza texto, características e arte"):
			return false
		await create_timer(0.30).timeout
		if not _check(previous.texture == null and is_equal_approx(image.modulate.a, 1.0),
			"transição termina e solta a camada anterior"):
			return false
	var scrollbar: VScrollBar = traits.get_v_scroll_bar()
	if scrollbar.max_value > scrollbar.page:
		var point: Vector2 = traits.get_global_rect().get_center()
		_touch(3, point, true)
		_drag(3, point - Vector2(0, 100))
		_touch(3, point - Vector2(0, 100), false)
		if not _check(traits.scroll_vertical > 0 and step.selected.id == &"beyond_limit",
			"rolagem por toque revela as características restantes"):
			return false
	_tap(next.get_global_rect().get_center())
	if not _check(journey.draft.submitted_difficulty_id == &"beyond_limit"
		and journey.draft.submitted_identity == original, "Próximo valida Dificuldade e preserva Identidade"):
		return false
	if not _check(SiderionCharacterModelDefinition.has_all_frames(), "os dois modelos incluem todos os ângulos"):
		return false
	if not await _exercise_appearance(journey, original):
		return false
	_tap(back.get_global_rect().get_center())
	if not _check(identity.visible and not step.visible and journey.get_node("LaunchHall") == sky,
		"Voltar restaura Identidade e preserva o mesmo cenário"):
		return false
	_tap(next.get_global_rect().get_center())
	if not _check(step.visible and journey.draft.submitted_identity == original
		and step.selected.id == &"beyond_limit", "reabrir a etapa conserva identidade e dificuldade"):
		return false
	_key(KEY_ESCAPE)
	await create_timer(0.28).timeout
	return _check(identity.visible and not step.visible, "Escape também volta para Identidade")


func _exercise_appearance(journey: SiderionNewJourneyMenu, identity: Dictionary[StringName, String]) -> bool:
	var appearance: SiderionAppearanceStep = journey.get_node("Safe/AppearanceStep")
	var preview: SiderionCharacterPreview = appearance.get_node("CharacterPreview")
	var left: Button = preview.get_node("TurnLeft")
	var right: Button = preview.get_node("TurnRight")
	var body: TextureRect = preview.get_node("BaseSprite")
	var next: Button = journey.get_node("Safe/Next")
	var male: Button = appearance.get_node("male")
	var female: Button = appearance.get_node("female")
	var ready: Button = appearance.get_node("Ready")
	await create_timer(0.24).timeout
	var frame_rect: Rect2 = body.get_global_rect()
	var fixed_next_color: Color = (next.get_theme_stylebox("disabled") as StyleBoxFlat).border_color
	if not _check(appearance.visible and preview.model_id == &"female" and next.disabled and fixed_next_color.r > fixed_next_color.b,
		"Aparência abre com o gênero de Identidade e Próximo amarelo desabilitado"):
		return false
	for model_id: StringName in [&"female", &"male"]:
		_tap((female if model_id == &"female" else male).get_global_rect().get_center())
		await create_timer(0.29).timeout
		var lit_button: Button = female if model_id == &"female" else male
		var unlit_button: Button = male if model_id == &"female" else female
		var color: Color = SiderionAppearanceStep.PINK if model_id == &"female" else SiderionAppearanceStep.BLUE
		if not _check((lit_button.get_theme_stylebox("normal") as StyleBoxFlat).border_color.is_equal_approx(color)
			and (ready.get_theme_stylebox("normal") as StyleBoxFlat).border_color.is_equal_approx(color)
			and journey.draft.submitted_identity[&"gender"] == ("Feminino" if model_id == &"female" else "Masculino")
			and (unlit_button.get_theme_stylebox("normal") as StyleBoxFlat).shadow_color.a == 0.0,
			"iluminação exclusiva do modelo e de Pronto"):
			return false
		var textures: Array[Texture2D] = []
		for angle_index: int in range(8):
			var current_image: Image = body.texture.get_image()
			var area: Rect2i = current_image.get_used_rect()
			if not _check(not textures.has(body.texture) and current_image.get_size() == Vector2i(272, 720)
				and area.end.y == int(SiderionCharacterModelDefinition.FLOOR_Y) and body.get_global_rect() == frame_rect,
				"oito quadros distintos com escala e base fixas"):
				return false
			textures.append(body.texture)
			_tap(right.get_global_rect().get_center())
		if not _check(preview.rotation_controller.direction == 0, "as setas completam a volta"):
			return false
		_tap(left.get_global_rect().get_center())
		if not _check(preview.rotation_controller.direction == 7, "seta à esquerda atravessa de 0° para 315°"):
			return false
		_tap(right.get_global_rect().get_center())
	var p: Vector2 = body.get_global_rect().get_center()
	var shown: Array[int] = []
	preview.rotation_controller.turned.connect(func(index: int) -> void: shown.append(index))
	_touch(3, p, true)
	_drag(3, p - Vector2(70, 0))
	_touch(3, p - Vector2(70, 0), false)
	for frame: int in range(4):
		await process_frame
	if not _check(preview.rotation_controller.direction == 6 and shown == [7, 6],
		"arrasto negativo apresenta as poses intermediárias"):
		return false
	_tap(female.get_global_rect().get_center())
	if not _check(preview.rotation_controller.direction == 6 and preview.model_id == &"female",
		"trocar o modelo conserva o ângulo"):
		return false
	shown.clear()
	_touch(3, p, true)
	_drag(3, p + Vector2(70, 0))
	_touch(3, p + Vector2(70, 0), false)
	for frame: int in range(4):
		await process_frame
	if not _check(preview.rotation_controller.direction == 0 and shown == [7, 0],
		"arrasto positivo passa de 315° a 0° com as duas poses"):
		return false
	_tap(ready.get_global_rect().get_center())
	if not _check(journey.draft.confirmed_base_model == &"female" and journey.draft.submitted_identity == identity
		and next.disabled and fixed_next_color == (next.get_theme_stylebox("disabled") as StyleBoxFlat).border_color,
		"Pronto registra o modelo, preserva o rascunho e não abre Confirmação"):
		return false
	if not await _exercise_hair(journey, appearance, preview):
		return false
	_tap((journey.get_node("Safe/Back") as Button).get_global_rect().get_center())
	await create_timer(0.23).timeout
	if not _check(not appearance.visible and journey.get_node("Safe/DifficultyStep").visible,
		"Voltar de Aparência retorna à Dificuldade"):
		return false
	_tap(next.get_global_rect().get_center())
	await create_timer(0.24).timeout
	if not _check(appearance.visible and appearance.hair_is_open()
		and journey.draft.hair_choice(&"male")[&"hex"] == "#F3ECD5"
		and journey.draft.hair_choice(&"male")[&"confirmed"] and not next.disabled,
		"a aparência é restaurada ao retornar da Dificuldade"):
		return false
	_tap(female.get_global_rect().get_center())
	_tap((journey.get_node("Safe/Back") as Button).get_global_rect().get_center())
	return true


func _exercise_hair(journey: SiderionNewJourneyMenu, appearance: SiderionAppearanceStep,
	preview: SiderionCharacterPreview) -> bool:
	var panel: SiderionHairSelectionPanel = appearance.get_node("HairSelectionPanel")
	var scroll: ScrollContainer = panel.find_child("Catalog", true, false)
	var grid: GridContainer = panel.find_child("HairGrid", true, false)
	var done: Button = panel.find_child("ConfirmHair", true, false)
	var hex: LineEdit = panel.find_child("Hex", true, false)
	await create_timer(0.29).timeout
	if not _check(panel.visible and grid.get_child_count() == 50 and grid.columns == 3
		and not grid.has_node("male_01") and hex.text == "#000000"
		and panel.get_global_rect().encloses(done.get_global_rect())
		and (done.get_theme_stylebox("normal") as StyleBoxFlat).border_color.r > 0.85,
		"catálogo feminino com 50 itens, cor preta, encaixe e Pronto rosa"):
		return false
	for style: SiderionHairDefinition in SiderionHairCatalog.choices(&"female"):
		var card: Button = grid.get_node(String(style.id))
		if not _check(card.disabled == not style.is_available() and (card.get_child(0) as TextureRect).texture.atlas != null,
			"miniatura feminina e disponibilidade conferidas"):
			return false
	var swatch: SiderionHairColorController = SiderionHairColorController.new()
	for expected: String in ["#000000", "#623D23", "#DAB778", "#A74428", "#FFFFFF", "#F3ECD5", "#5F9DDD"]:
		if not _check(swatch.set_hex(expected) and "#" + swatch.color.to_html(false).to_upper() == expected,
			"controlador converte tons naturais, claros e personalizados"):
			return false
	if not _check(not swatch.set_hex("#XYZ123") and swatch.set_channel(0, "300") and swatch.color.r8 == 255,
		"controlador rejeita hexadecimal inválido e limita o canal RGB"):
		return false
	var direction: int = preview.rotation_controller.direction
	var start: Vector2 = scroll.get_global_rect().get_center()
	_touch(4, start, true)
	_drag(4, start - Vector2(0, 85))
	_touch(4, start - Vector2(0, 85), false)
	if not _check(scroll.scroll_vertical > 0 and preview.rotation_controller.direction == direction,
		"gesto na grade rola o catálogo sem girar o corpo"):
		return false
	_edit(hex, "#D7B17A")
	_tap(done.get_global_rect().get_center())
	if not _check(journey.draft.hair_choice(&"female")[&"hex"] == "#D7B17A" and journey.draft.hair_choice(&"female")[&"confirmed"],
		"Pronto confirma a cor do cabelo original feminino"):
		return false
	_tap((appearance.get_node("male") as Button).get_global_rect().get_center())
	await create_timer(0.29).timeout
	if not _check(grid.get_child_count() == 50 and not grid.has_node("female_01") and hex.text == "#000000"
		and (done.get_theme_stylebox("normal") as StyleBoxFlat).border_color.b > 0.9,
		"trocar o gênero troca o catálogo e sincroniza Pronto azul"):
		return false
	for style: SiderionHairDefinition in SiderionHairCatalog.choices(&"male"):
		var card: Button = grid.get_node(String(style.id))
		if not _check(card.disabled == not style.is_available() and (card.get_child(0) as TextureRect).texture.atlas != null,
			"miniatura masculina e disponibilidade conferidas"):
			return false
	var buzz: Button = grid.get_node("male_01")
	_tap(buzz.get_global_rect().get_center())
	var body: TextureRect = preview.get_node("BaseSprite")
	var front: TextureRect = preview.get_node("HairFront")
	var right: Button = preview.get_node("TurnRight")
	var bodies: Array[Texture2D] = []
	var overlays: Array[Texture2D] = []
	for i: int in range(8):
		if not _check(front.texture != null and body.texture != null
			and not bodies.has(body.texture) and not overlays.has(front.texture)
			and (front.texture as AtlasTexture).atlas.resource_path.ends_with("/male_buzz.webp")
			and (body.texture as AtlasTexture).atlas.resource_path.ends_with("/male_buzz_base.webp")
			and front.texture.get_image().get_used_rect().has_area()
			and body.get_global_rect().encloses(front.get_global_rect()),
			"Buzz Cut usa oito camadas distintas e ancoradas na cabeça"):
			return false
		overlays.append(front.texture)
		bodies.append(body.texture)
		_tap(right.get_global_rect().get_center())
	_edit(hex, "#F3ECD5")
	var shader_material: ShaderMaterial = front.material as ShaderMaterial
	if not _check(journey.draft.hair_choice(&"male")[&"rgb"] == Color("#F3ECD5")
		and shader_material.get_shader_parameter("hair_color") == Color("#F3ECD5")
		and String((panel.find_child("R", true, false) as LineEdit).text) == "243",
		"hexadecimal sincroniza RGB, o rascunho e o shader"):
		return false
	var center: Vector2 = body.get_global_rect().get_center()
	for sign_x: float in [1.0, -1.0]:
		var end: Vector2 = center + Vector2(sign_x * 248.0, 0.0)
		_touch(5, center, true)
		_drag(5, end)
		_touch(5, end, false)
		for _frame: int in range(12):
			await process_frame
			if not _check(bodies.find(body.texture) == overlays.find(front.texture)
				and shader_material.get_shader_parameter("hair_color") == Color("#F3ECD5"),
				"arrasto rápido mantém o Buzz Cut na pose e na cor do personagem"):
				return false
	var bald: Button = grid.get_node("male_50")
	scroll.ensure_control_visible(bald)
	await process_frame
	_tap(bald.get_global_rect().get_center())
	for i: int in range(8):
		if not _check(front.texture == null and not hex.editable
			and (body.texture as AtlasTexture).atlas.resource_path.ends_with("/male_scalp.webp")
			and (body.texture as AtlasTexture).region == (bodies[i] as AtlasTexture).region,
			"Careca usa os oito quadros sem camada de cabelo"):
			return false
		_tap(right.get_global_rect().get_center())
	scroll.ensure_control_visible(buzz)
	await process_frame
	_tap(buzz.get_global_rect().get_center())
	_tap(done.get_global_rect().get_center())
	return _check(journey.draft.hair_choice(&"male")[&"confirmed"]
		and journey.draft.hair_choice(&"male")[&"style_id"] == &"male_01"
		and journey.draft.hair_choice(&"female")[&"hex"] == "#D7B17A",
		"penteado e cor são confirmados por gênero")



func _edit(field: LineEdit, value: String) -> void:
	field.text = value
	field.text_changed.emit(field.text)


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
