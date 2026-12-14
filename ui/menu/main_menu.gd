class_name SiderionMainMenu
extends Control

const SETTINGS_PATH: String = "res://ui/settings/SettingsMenu.tscn"
const CREDITS_PATH: String = "res://ui/credits/CreditsMenu.tscn"
const PLAY_PATH: String = "res://ui/play/PlayMenu.tscn"
const SELECT: AudioStream = preload("res://art/menu/select.wav")
const CONFIRM: AudioStream = preload("res://art/menu/confirm.wav")
const BACK: AudioStream = preload("res://art/menu/back.wav")
const PANEL: AudioStream = preload("res://art/menu/panel.wav")
const JOURNEY_PATH: String = "res://ui/journey/NewJourneyMenu.tscn"
const INTRO_PATH: String = "res://ui/intro/IntroCinematic.tscn"

var _credits_display: SiderionCreditsMenu
var _credits_fade: Tween
var _play_display: SiderionPlayMenu
var _play_fade: Tween
var _journey: SiderionNewJourneyMenu
var _intro: SiderionIntroCinematic
var _journey_draft: SiderionJourneyDraft = SiderionJourneyDraft.new()
var _settings_display: SiderionSettingsMenu
var _settings_fade: Tween
var _time: float = 0.0
var _parallax: float = 0.0
var _panel_name: StringName
var _panel_tween: Tween
var _launching: bool = false
var _saved_back_behavior: bool = true
var _last_select_ms: int = -1000
var _modal_pointer: int = -1

@onready var _preferences: SiderionSettings = get_node("/root/SettingsManager")
@onready var _background: TextureRect = $Sky
@onready var _material: ShaderMaterial = _background.material as ShaderMaterial
@onready var _safe: Control = $SafeArea
@onready var _brand: Control = $SafeArea/Brand
@onready var _car: SiderionCarousel = $SafeArea/Carousel
@onready var _version: Label = $SafeArea/Version
@onready var _modal: Control = $Modal
@onready var _sheet: PanelContainer = $SafeArea/Sheet
@onready var _title: Label = $SafeArea/Sheet/Content/Title
@onready var _copy: Label = $SafeArea/Sheet/Content/Copy
@onready var _accept: Button = $SafeArea/Sheet/Content/Actions/Accept
@onready var _back: Button = $SafeArea/Sheet/Content/Actions/Back
@onready var _music: AudioStreamPlayer = $Music
@onready var _sound: AudioStreamPlayer = $Sound


func _ready() -> void:
	_saved_back_behavior = get_tree().quit_on_go_back
	get_tree().quit_on_go_back = false
	_car.selection_changed.connect(_selection_changed)
	_car.activated.connect(_activate_option)
	_accept.pressed.connect(_accept_panel)
	_back.pressed.connect(_close_panel)
	_version.text = "v" + str(ProjectSettings.get_setting("application/config/version"))
	resized.connect(_apply_safe_area)
	_sheet.minimum_size_changed.connect(_fit_sheet)
	_apply_safe_area()
	var score: AudioStreamOggVorbis = _music.stream as AudioStreamOggVorbis
	score.loop = true
	_music.play()
	create_tween().tween_property(_music, "volume_db", -9.0, 0.9).from(-42.0)


func _exit_tree() -> void:
	_music.stop()
	_sound.stop()
	if not _launching:
		get_tree().quit_on_go_back = _saved_back_behavior


func _process(delta: float) -> void:
	if is_instance_valid(_settings_display) or is_instance_valid(_play_display) or is_instance_valid(_credits_display) or is_instance_valid(_journey):
		return
	if bool(_preferences.read(&"reduce_motion")) or not bool(_preferences.read(&"background_motion")):
		delta = 0.0
	_time += delta
	_parallax = lerpf(_parallax, _car.offset / 3.0, 1.0 - exp(-delta * 2.4))
	_material.set_shader_parameter("orbit_time", _time)
	_material.set_shader_parameter("steering", Vector2(0.40, 1.0) * _parallax)


func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_GO_BACK_REQUEST and is_node_ready() and not _launching:
		_go_back()
	elif what == NOTIFICATION_APPLICATION_FOCUS_OUT:
		_cancel_touch()


func _unhandled_key_input(event: InputEvent) -> void:
	if not _launching and not is_instance_valid(_settings_display) and not is_instance_valid(_play_display) and not is_instance_valid(_credits_display) and event.is_action_pressed(&"ui_cancel") and not event.is_echo():
		_go_back()
		get_viewport().set_input_as_handled()


func _input(event: InputEvent) -> void:
	# A configuração global de toque do jogo permanece intacta. Só o painel nativo recebe mouse sintético.
	if _panel_name.is_empty() or _launching:
		return
	if event is InputEventScreenTouch:
		if event.pressed and _modal_pointer == -1:
			_modal_pointer = event.index
		if event.index != _modal_pointer:
			return
		var button: InputEventMouseButton = InputEventMouseButton.new()
		button.position = event.position
		button.global_position = event.position
		button.button_index = MOUSE_BUTTON_LEFT
		button.button_mask = MOUSE_BUTTON_MASK_LEFT if event.pressed else 0
		button.pressed = event.pressed
		button.canceled = event.canceled
		if not event.pressed:
			_modal_pointer = -1
		_deliver_touch.call_deferred(button)
		get_viewport().set_input_as_handled()
	elif event is InputEventScreenDrag and event.index == _modal_pointer:
		var motion: InputEventMouseMotion = InputEventMouseMotion.new()
		motion.position = event.position
		motion.global_position = event.position
		motion.relative = event.relative
		motion.button_mask = MOUSE_BUTTON_MASK_LEFT
		_deliver_touch.call_deferred(motion)
		get_viewport().set_input_as_handled()


func _deliver_touch(event: InputEventMouse) -> void:
	if is_inside_tree():
		get_viewport().push_input(event, true)


func _cancel_touch() -> void:
	if _modal_pointer >= 0:
		_modal_pointer = -1
		var release: InputEventMouseButton = InputEventMouseButton.new()
		release.position = Vector2(-20, -20)
		release.global_position = release.position
		release.button_index = MOUSE_BUTTON_LEFT
		release.canceled = true
		_deliver_touch.call_deferred(release)


func _apply_safe_area() -> void:
	var inset: Vector4 = Vector4.ZERO
	if OS.has_feature("android"):
		var native_size: Vector2 = Vector2(DisplayServer.window_get_size())
		var safe: Rect2i = DisplayServer.get_display_safe_area()
		if native_size.x > 0.0 and native_size.y > 0.0 and safe.has_area():
			var factor: Vector2 = size / native_size
			inset = Vector4(
				maxf(float(safe.position.x), 0.0) * factor.x,
				maxf(float(safe.position.y), 0.0) * factor.y,
				maxf(native_size.x - float(safe.end.x), 0.0) * factor.x,
				maxf(native_size.y - float(safe.end.y), 0.0) * factor.y
			)
	_safe.offset_left = inset.x
	_safe.offset_top = inset.y
	_safe.offset_right = -inset.z
	_safe.offset_bottom = -inset.w


func _selection_changed(_index: int) -> void:
	var now: int = Time.get_ticks_msec()
	if now - _last_select_ms > 115:
		_play(SELECT)
		_last_select_ms = now


func _activate_option(index: int) -> void:
	if _launching or not _panel_name.is_empty() or is_instance_valid(_play_display) or is_instance_valid(_settings_display) or is_instance_valid(_credits_display):
		return
	match index:
		SiderionCarousel.Option.PLAY:
			_open_play_menu()
		SiderionCarousel.Option.SETTINGS:
			_open_settings()
		SiderionCarousel.Option.CREDITS:
			_open_credits()


func _go_back() -> void:
	if is_instance_valid(_library) and _library.visible:
		_hide_library()
		return
	if is_instance_valid(_intro):
		_intro.request_skip()
	elif is_instance_valid(_journey):
		_journey.request_back()
	elif is_instance_valid(_credits_display):
		_credits_display.request_back()
	elif is_instance_valid(_play_display):
		_play_display.request_back()
	elif is_instance_valid(_settings_display):
		_settings_display.request_back()
	elif not _panel_name.is_empty():
		_close_panel()
	elif not _launching:
		_open_panel(&"exit", "Sair de SIDÉRION", "Deseja encerrar o jogo?", "Sair")


func _open_panel(id: StringName, heading: String, body: String, action: String = "") -> void:
	if _panel_tween != null:
		_panel_tween.kill()
	_panel_name = id
	_car.active = false
	_title.text = heading
	_copy.text = body
	_accept.visible = not action.is_empty()
	_accept.text = action
	_back.text = "Cancelar" if id == &"exit" else "Voltar"
	_sheet.show()
	_fit_sheet.call_deferred()
	_modal.show()
	_modal.modulate.a = 0.0
	_sheet.modulate.a = 0.0
	_panel_tween = create_tween().set_parallel(true).set_trans(Tween.TRANS_SINE)
	_panel_tween.tween_property(_modal, "modulate:a", 1.0, 0.25)
	_panel_tween.tween_property(_sheet, "modulate:a", 1.0, 0.28)
	_panel_tween.tween_property(_car, "modulate:a", 0.10, 0.19)
	_panel_tween.tween_property(_brand, "modulate:a", 0.50, 0.19)
	_back.grab_focus()
	_play(PANEL)


func _fit_sheet() -> void:
	_sheet.size.y = _sheet.get_combined_minimum_size().y


func _close_panel() -> void:
	if _panel_name.is_empty() or _launching:
		return
	_cancel_touch()
	_panel_name = &""
	get_viewport().gui_release_focus()
	_play(BACK)
	if _panel_tween != null:
		_panel_tween.kill()
	_panel_tween = create_tween().set_parallel(true).set_trans(Tween.TRANS_SINE)
	_panel_tween.tween_property(_modal, "modulate:a", 0.0, 0.19)
	_panel_tween.tween_property(_sheet, "modulate:a", 0.0, 0.19)
	_panel_tween.tween_property(_car, "modulate:a", 1.0, 0.25)
	_panel_tween.tween_property(_brand, "modulate:a", 1.0, 0.25)
	_panel_tween.chain().tween_callback(_restore_carousel)


func _restore_carousel() -> void:
	_modal.hide()
	_sheet.hide()
	_car.active = true


func _accept_panel() -> void:
	if _launching:
		return
	match _panel_name:
		&"exit":
			_quit_game()


func _open_credits() -> void:
	_credits_display = _instantiate_submenu(CREDITS_PATH) as SiderionCreditsMenu
	if _credits_display == null:
		return
	_car.active = false
	add_child(_credits_display)
	_credits_display.closed.connect(_close_credits)
	_play(PANEL)
	if bool(_preferences.read(&"reduce_motion")):
		_hide_menu_under_credits()
	else:
		_credits_fade = create_tween().set_trans(Tween.TRANS_SINE)
		_credits_fade.tween_property(_credits_display, "modulate:a", 1.0, 0.29).from(0.0)
		_credits_fade.tween_callback(_hide_menu_under_credits)


func _hide_menu_under_credits() -> void:
	_background.hide()
	_safe.hide()


func _close_credits() -> void:
	if _credits_fade != null:
		_credits_fade.kill()
	_background.show()
	_safe.show()
	_play(BACK)
	if not bool(_preferences.read(&"reduce_motion")):
		var fade: Tween = create_tween().set_trans(Tween.TRANS_SINE)
		fade.tween_property(_credits_display, "modulate:a", 0.0, 0.24)
		await fade.finished
	_credits_display.queue_free()
	_credits_display = null
	_car.active = true


func _open_play_menu() -> void:
	_play_display = _instantiate_submenu(PLAY_PATH) as SiderionPlayMenu
	if _play_display == null:
		return
	_car.active = false
	add_child(_play_display)
	_play_display.closed.connect(_close_play_menu)
	_play_display.new_journey_requested.connect(_open_journey_intro)
	_play_display.load_journey_requested.connect(_show_library.bind(false))
	_play_display.campaign_selection_requested.connect(_show_library.bind(true))
	_play(CONFIRM)
	if bool(_preferences.read(&"reduce_motion")):
		_hide_menu_under_play()
	else:
		_play_fade = create_tween().set_trans(Tween.TRANS_SINE)
		_play_fade.tween_property(_play_display, "modulate:a", 1.0, 0.27).from(0.0)
		_play_fade.tween_callback(_hide_menu_under_play)


func _hide_menu_under_play() -> void:
	_background.hide()
	_safe.hide()


func _open_journey_intro() -> void:
	if is_instance_valid(_intro) or is_instance_valid(_journey):
		return
	var scene: PackedScene = load(INTRO_PATH) as PackedScene
	if scene == null or not scene.can_instantiate():
		_open_journey()
		return
	_intro = scene.instantiate() as SiderionIntroCinematic
	_intro.finished.connect(_start_journey_after_intro, CONNECT_ONE_SHOT)
	_play_display.hide()
	_play_display.set_process_input(false)
	_play_display.set_process_unhandled_key_input(false)
	_music.stream_paused = true
	add_child(_intro)


func _start_journey_after_intro() -> void:
	_intro.queue_free()
	_intro = null
	_music.stream_paused = false
	_open_journey()
	if not is_instance_valid(_journey):
		_play_display.show()
		_play_display.set_process_input(true)
		_play_display.set_process_unhandled_key_input(true)


func _open_journey() -> void:
	if is_instance_valid(_journey):
		return
	var scene: PackedScene = load(JOURNEY_PATH) as PackedScene
	if scene == null or not scene.can_instantiate():
		push_error("Não foi possível abrir a tela Nova Jornada.")
		return
	_journey = scene.instantiate() as SiderionNewJourneyMenu
	_journey.draft = _journey_draft
	_journey.campaign = _campaign
	_journey.launch.connect(_start_flight)
	_journey.closed.connect(_close_journey)
	_play_display.hide()
	_play_display.set_process_input(false)
	_play_display.set_process_unhandled_key_input(false)
	_play(PANEL)
	add_child(_journey)


func _close_journey() -> void:
	_play_display.show()
	_play(BACK)
	if not bool(_preferences.read(&"reduce_motion")):
		var fade: Tween = create_tween().set_trans(Tween.TRANS_SINE)
		fade.tween_property(_journey, "modulate:a", 0.0, 0.23)
		await fade.finished
	_journey.queue_free()
	_journey = null
	_play_display.set_process_input(true)
	_play_display.set_process_unhandled_key_input(true)


func _close_play_menu() -> void:
	if _play_fade != null:
		_play_fade.kill()
	_background.show()
	_safe.show()
	_play(BACK)
	if not bool(_preferences.read(&"reduce_motion")):
		var fade: Tween = create_tween().set_trans(Tween.TRANS_SINE)
		fade.tween_property(_play_display, "modulate:a", 0.0, 0.24)
		await fade.finished
	_play_display.queue_free()
	_play_display = null
	_car.active = true


func _open_settings() -> void:
	if is_instance_valid(_settings_display):
		return
	_settings_display = _instantiate_submenu(SETTINGS_PATH) as SiderionSettingsMenu
	if _settings_display == null:
		return
	_car.active = false
	add_child(_settings_display)
	_settings_display.closed.connect(_close_settings)
	_play(PANEL)
	if not bool(_preferences.read(&"reduce_motion")):
		_settings_fade = create_tween().set_trans(Tween.TRANS_SINE)
		_settings_fade.tween_property(_settings_display, "modulate:a", 1.0, 0.23).from(0.0)
		_settings_fade.tween_callback(_hide_menu_under_settings)
	else:
		_hide_menu_under_settings()


func _hide_menu_under_settings() -> void:
	# A composição do menu fica por baixo somente durante o fade.
	if is_instance_valid(_settings_display) and not _settings_display.is_queued_for_deletion():
		_background.hide()
		_safe.hide()


func _instantiate_submenu(path: String) -> Node:
	var scene: PackedScene = load(path) as PackedScene
	if scene == null or not scene.can_instantiate():
		push_error("Não foi possível abrir o submenu " + path)
		return null
	return scene.instantiate()


func _close_settings() -> void:
	if _settings_fade != null:
		_settings_fade.kill()
	_background.show()
	_safe.show()
	_play(BACK)
	if not bool(_preferences.read(&"reduce_motion")):
		var fade: Tween = create_tween().set_trans(Tween.TRANS_SINE)
		fade.tween_property(_settings_display, "modulate:a", 0.0, 0.23)
		await fade.finished
	_settings_display.queue_free()
	_settings_display = null
	_car.active = true


func _quit_game() -> void:
	_launching = true
	_play(CONFIRM)
	var fade: Tween = create_tween().set_parallel(true)
	fade.tween_property(_music, "volume_db", -45.0, 0.20)
	fade.tween_property(self, "modulate:a", 0.0, 0.20)
	await fade.finished
	_music.stop()
	_sound.stop()
	await get_tree().create_timer(0.12).timeout
	_preferences.flush()
	get_tree().quit()


func _play(stream: AudioStream) -> void:
	_sound.stream = stream
	_sound.play()


var _library: FlightUI
var _campaign := "O Legado"

func _show_library(campaigns: bool) -> void:
	if not is_instance_valid(_library):
		_library = FlightUI.new()
		add_child(_library)
	_play_display.set_process_input(false)
	_play_display.set_process_unhandled_key_input(false)
	if campaigns:
		_library.page("Selecionar campanha",_hide_library)
		_library.line("A escolha vale para a próxima jornada. Suas partidas salvas continuam disponíveis.")
		_library.option("O Legado   ·   História",_choose.bind("O Legado"),_campaign == "O Legado")
		_library.line("Da seleção na Terra ao comando de uma expedição interestelar.")
		_library.option("Horizonte livre   ·   Exploração",_choose.bind("Horizonte livre"),_campaign == "Horizonte livre")
		_library.line("Comece na nave, em órbita terrestre, com acesso ao mapa galáctico.")
	else:
		_library.page("Carregar jornada",_hide_library)
		var slots := ExpeditionArchive.slots()
		if slots.is_empty():
			_library.line("Nenhuma jornada salva neste dispositivo. Selecione Nova Jornada para começar.")
		for id: int in slots:
			var data := ExpeditionArchive.recover(id)
			if data.is_empty():
				_library.line("Jornada %d indisponível. Arquivo preservado." % id)
				continue
			_library.option("%s    ·    %s    /    %s\n%s     •     %d min" % [data.profile.name,data.mode,data.log.get(data.world,"Terra"),data.stamp,int(data.time / 60.0)],_resume.bind(id))

func _hide_library() -> void:
	_library.hide()
	_play_display.set_process_input(true)
	_play_display.set_process_unhandled_key_input(true)

func _choose(mode: String) -> void:
	_campaign = mode
	_hide_library()

func _resume(slot: int) -> void:
	var data := ExpeditionArchive.recover(slot)
	if not data.is_empty():
		_enter_flight(data)

func _start_flight(profile: Dictionary) -> void:
	var script := load("res://expedition/mission.gd") as GDScript
	if script == null or not script.can_instantiate():
		return
	var state: Dictionary = script.call("begin",profile,_campaign)
	if ExpeditionArchive.save(state):
		_enter_flight(state)
	else:
		(_journey.get_node("Safe/Next") as Button).text = "Erro ao salvar"

func _enter_flight(state: Dictionary) -> void:
	if _launching:
		return
	var scene := load("res://expedition/Expedition.tscn") as PackedScene
	if not scene:
		return
	_launching = true
	var flight := scene.instantiate()
	flight.set("data",state)
	get_tree().root.add_child(flight)
	get_tree().current_scene = flight
	queue_free()
