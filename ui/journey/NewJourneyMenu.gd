class_name SiderionNewJourneyMenu
extends Control

signal closed
signal launch(profile: Dictionary)

var campaign := "O Legado"
var _summary: Control
signal identity_confirmed(data: Dictionary[StringName, String])
signal difficulty_confirmed(id: StringName)
signal base_model_confirmed(id: StringName)

enum Stage { IDENTITY, DIFFICULTY, APPEARANCE, SUMMARY }

const SELECT: AudioStream = preload("res://art/menu/select.wav")
const COMPLETE: AudioStream = preload("res://art/menu/confirm.wav")
const DIFFICULTY_PATH: String = "res://ui/journey/DifficultyStep.tscn"
const APPEARANCE_PATH: String = "res://ui/journey/appearance/AppearanceStep.tscn"
const APPEARANCE_YELLOW: Color = Color("#ffd43b")
const STEPS: PackedStringArray = ["Identidade", "Dificuldade", "Seleção de Aparência", "Confirmação"]

var draft: SiderionJourneyDraft = SiderionJourneyDraft.new()
var _closing: bool
var _keyboard_height: float
var _drift: float
var _difficulty: SiderionDifficultyStep
var _appearance: SiderionAppearanceStep
var _stage: Stage = Stage.IDENTITY
var _step_fade: Tween
var _finger: int = -1
var _touched: Button
var _origin: Vector2

@onready var _settings: SiderionSettings = get_node("/root/SettingsManager")
@onready var _safe: Control = $Safe
@onready var _progress: HBoxContainer = $Safe/Progress
@onready var _identity: SiderionIdentityStep = $Safe/IdentityStep
@onready var _next: Button = $Safe/Next
@onready var _next_arrow: TextureRect = $Safe/Next/Arrow
@onready var _back: Button = $Safe/Back
@onready var _header: Control = $Safe/Heading
@onready var _material: ShaderMaterial = $LaunchHall.material as ShaderMaterial
@onready var _sound: AudioStreamPlayer = $Sound


func _enter_tree() -> void:
	theme = SiderionIdentityTheme.build()
	($Safe/IdentityStep as SiderionIdentityStep).draft = draft


func _ready() -> void:
	_build_progress()
	_back.pressed.connect(request_back)
	_next.pressed.connect(_confirm)
	_identity.validity_changed.connect(_update_next)
	_identity.selection_changed.connect(_play_selection)
	_settings.changed.connect(_preferences_changed)
	_update_next(draft.complete())
	_preferences_changed(&"")
	resized.connect(_fit_safe_area)
	_fit_safe_area()
	if not bool(_settings.read(&"reduce_motion")):
		create_tween().tween_property(_safe, "modulate:a", 1.0, 0.28).from(0.0)


func _build_progress() -> void:
	for previous: Node in _progress.get_children():
		_progress.remove_child(previous)
		previous.queue_free()
	for index: int in range(STEPS.size()):
		var active: bool = index == _stage
		var completed: bool = index < _stage
		var edge: Color = SiderionIdentityTheme.FAINT if _stage > Stage.IDENTITY and index > _stage else SiderionIdentityTheme.GOLD
		var group: Control = Control.new()
		group.size_flags_horizontal = SIZE_EXPAND_FILL
		group.size_flags_stretch_ratio = 1.27 if index == 2 else 1.0
		group.mouse_filter = MOUSE_FILTER_IGNORE
		_progress.add_child(group)

		var capsule: PanelContainer = PanelContainer.new()
		capsule.mouse_filter = MOUSE_FILTER_IGNORE
		group.add_child(capsule)
		capsule.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		capsule.offset_left = 12.0
		capsule.offset_top = 5.0
		capsule.offset_bottom = -5.0
		capsule.add_theme_stylebox_override("panel", SiderionIdentityTheme.box(
			Color("#302014e0") if active else Color("#05060859"),
			edge if active or completed else Color("#796b5526"), 17, 2))

		var title: Label = SiderionIdentityTheme.label(STEPS[index] + ("  ✓" if completed else ""), 13 if index == 2 and completed else 15,
			SiderionIdentityTheme.BOLD if active else SiderionIdentityTheme.ITALIC, SiderionIdentityTheme.IVORY)
		title.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		title.clip_text = true
		group.add_child(title)
		title.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		title.offset_left = 40.0
		title.offset_right = -5.0

		var disc: PanelContainer = PanelContainer.new()
		disc.mouse_filter = MOUSE_FILTER_IGNORE
		group.add_child(disc)
		disc.anchor_top = 0.5
		disc.anchor_bottom = 0.5
		disc.offset_top = -17.0
		disc.offset_bottom = 17.0
		disc.offset_right = 34.0
		var circle: StyleBoxFlat = SiderionIdentityTheme.box(
			Color("#261a13") if active else Color("#090b0e"), edge, 18, 0)
		circle.set_border_width_all(2)
		disc.add_theme_stylebox_override("panel", circle)
		var numeral: Label = SiderionIdentityTheme.label(str(index + 1), 23, SiderionIdentityTheme.BOOK)
		numeral.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		numeral.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		disc.add_child(numeral)
		if index < STEPS.size() - 1:
			var arrow_tint: Color = SiderionIdentityTheme.FAINT if _stage == Stage.DIFFICULTY and index == 2 else SiderionIdentityTheme.GOLD
			var arrow: Label = SiderionIdentityTheme.label("⟶", 21, SiderionIdentityTheme.BOOK, arrow_tint)
			arrow.custom_minimum_size.x = 24.0
			arrow.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
			arrow.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			_progress.add_child(arrow)


func _update_next(valid: bool) -> void:
	if _stage == Stage.DIFFICULTY:
		valid = SiderionDifficultyDefinition.IDS.has(draft.difficulty_id)
	elif _stage == Stage.APPEARANCE:
		valid = draft.ready_for_launch()
	_next.disabled = not valid
	_next_arrow.modulate.a = 1.0 if valid else 0.48


func _play_selection() -> void:
	_sound.stream = SELECT
	_sound.play()


func _confirm() -> void:
	if _closing:
		return
	if _stage == Stage.SUMMARY:
		if draft.ready_for_launch():
			launch.emit(draft.flight_profile())
		return
	if _stage == Stage.APPEARANCE:
		if not draft.ready_for_launch():
			return
		if _summary:
			_safe.remove_child(_summary)
			_summary.queue_free()
		_summary = FlightPortrait.confirmation(draft.flight_profile(),campaign)
		_safe.add_child(_summary)
		_summary.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		_summary.anchor_left = 0.095
		_summary.anchor_right = 0.92
		_summary.offset_top = 132
		_summary.offset_bottom = -84
		_show_step(Stage.SUMMARY)
		_play_selection()
		return
	if _stage == Stage.DIFFICULTY:
		if not _difficulty.confirm():
			return
		difficulty_confirmed.emit(draft.submitted_difficulty_id)
		_open_appearance()
	else:
		if not _identity.confirm() or not _open_difficulty():
			return
		identity_confirmed.emit(draft.submitted_identity.duplicate())
	_sound.stream = COMPLETE
	_sound.play()


func _open_difficulty() -> bool:
	if _difficulty == null:
		var scene: PackedScene = load(DIFFICULTY_PATH) as PackedScene
		if scene == null or not scene.can_instantiate():
			return false
		_difficulty = scene.instantiate() as SiderionDifficultyStep
		_difficulty.draft = draft
		_difficulty.selection_changed.connect(_play_selection)
		_safe.add_child(_difficulty)
		_safe.move_child(_difficulty, _next.get_index())
		_difficulty.anchor_left = 0.095
		_difficulty.anchor_right = 0.947
		_difficulty.offset_top = 134.0
		_difficulty.offset_bottom = -59.0
	_show_step(Stage.DIFFICULTY)
	return true


func _open_appearance() -> void:
	if not SiderionCharacterModelDefinition.has_all_frames():
		return
	if _appearance == null:
		var scene: PackedScene = load(APPEARANCE_PATH) as PackedScene
		if scene == null or not scene.can_instantiate():
			return
		_appearance = scene.instantiate() as SiderionAppearanceStep
		_appearance.draft = draft
		_appearance.selection_changed.connect(_play_selection)
		_appearance.model_confirmed.connect(_confirm_base_model)
		_appearance.hair_opened.connect(_style_next)
		_appearance.hair_confirmed.connect(_play_selection)
		_safe.add_child(_appearance)
		_safe.move_child(_appearance, _next.get_index())
		_appearance.anchor_left = 0.098
		_appearance.anchor_right = 0.920
		_appearance.offset_top = 137.0
		_appearance.offset_bottom = -71.0
	_show_step(Stage.APPEARANCE)


func _confirm_base_model(id: StringName) -> void:
	_sound.stream = COMPLETE
	_sound.play()
	base_model_confirmed.emit(id)


func _show_step(stage: Stage) -> void:
	_stage = stage
	if _step_fade != null:
		_step_fade.kill()
	var panels: Array[Control] = [_identity, _difficulty, _appearance, _summary]
	for index: int in range(panels.size()):
		var panel: Control = panels[index]
		if panel != null:
			panel.visible = index == _stage
			panel.modulate.a = 1.0
	if _stage == Stage.IDENTITY:
		_identity.refresh_draft()
	elif _stage == Stage.APPEARANCE:
		_appearance.sync_from_draft()
	_build_progress()
	_style_next()
	_update_next(draft.complete())
	if not bool(_settings.read(&"reduce_motion")):
		_step_fade = create_tween().set_trans(Tween.TRANS_SINE)
		_step_fade.tween_property(panels[_stage], "modulate:a", 1.0, 0.20).from(0.0)


func _style_next() -> void:
	var appearance: bool = _stage == Stage.APPEARANCE
	_next.anchor_left = 0.691 if appearance else 0.623
	_next.anchor_right = 0.900 if appearance else 0.880
	var hair_open: bool = appearance and _appearance.hair_is_open()
	_next.offset_top = -61.0 if hair_open else (-120.0 if appearance else -115.0)
	_next.offset_bottom = -24.0 if hair_open else (-79.0 if appearance else -66.0)
	_next_arrow.self_modulate = APPEARANCE_YELLOW if appearance else Color.WHITE
	_next.text = "PRÓXIMO"
	if _stage == Stage.SUMMARY:
		_next.text = "CONFIRMAR"
		_next.offset_top = -71
		_next.offset_bottom = -19
	if appearance:
		_next.add_theme_stylebox_override("disabled", SiderionIdentityTheme.box(
			Color("#211c0dd3"), Color(APPEARANCE_YELLOW, 0.55), 13, 10))
		_next.add_theme_color_override("font_disabled_color", Color(APPEARANCE_YELLOW, 0.65))
	else:
		_next.remove_theme_stylebox_override("disabled")
		_next.remove_theme_color_override("font_disabled_color")


func request_back() -> void:
	if _closing:
		return
	if _stage == Stage.APPEARANCE and _appearance.dismiss_hair_keyboard():
		return
	if _stage != Stage.IDENTITY:
		_show_step((_stage - 1) as Stage)
		_play_selection()
		return
	if _identity.dismiss_input():
		return
	_closing = true
	closed.emit()


func _process(delta: float) -> void:
	if _stage == Stage.APPEARANCE:
		_update_next(true)
	if not bool(_settings.read(&"reduce_motion")) and bool(_settings.read(&"background_motion")):
		_drift += delta
		_material.set_shader_parameter("drift", _drift)
	if OS.has_feature("android"):
		var height: float = float(DisplayServer.virtual_keyboard_get_height())
		if height != _keyboard_height:
			_keyboard_height = height
			_fit_safe_area()


func _preferences_changed(_key: StringName) -> void:
	_material.set_shader_parameter("glow", 0.36 if bool(_settings.read(&"reduce_lights")) else 1.0)


func _fit_safe_area() -> void:
	var keyboard: bool = _keyboard_height > 0.0
	if OS.has_feature("android"):
		var safe: Rect2i = DisplayServer.get_display_safe_area()
		var native: Vector2 = Vector2(DisplayServer.window_get_size())
		if safe.has_area() and native.x > 0.0 and native.y > 0.0:
			var factor: Vector2 = size / native
			_safe.offset_left = maxf(float(safe.position.x), 0.0) * factor.x
			_safe.offset_top = maxf(float(safe.position.y), 0.0) * factor.y
			_safe.offset_right = -maxf(native.x - safe.end.x, 0.0) * factor.x
			_safe.offset_bottom = -maxf(native.y - safe.end.y, _keyboard_height) * factor.y
	_header.visible = not keyboard
	_progress.visible = not keyboard
	_back.visible = not keyboard
	_next.visible = not keyboard
	_identity.offset_top = 10.0 if keyboard else 137.0
	_identity.offset_bottom = -10.0 if keyboard else -76.0
	_identity.keyboard_visibility_changed(keyboard)
	if _appearance != null:
		_appearance.offset_top = 8.0 if keyboard else 137.0
		_appearance.offset_bottom = -8.0 if keyboard else -71.0
		_appearance.hair_keyboard_visible(keyboard)


func _unhandled_key_input(event: InputEvent) -> void:
	if event.is_action_pressed(&"ui_cancel") and not event.is_echo():
		request_back()
		get_viewport().set_input_as_handled()


func _input(event: InputEvent) -> void:
	if _closing or not event is InputEventScreenTouch:
		return
	if event.pressed and _finger == -1:
		for button: Button in [_back, _next]:
			if button.visible and not button.disabled and button.get_global_rect().has_point(event.position):
				_finger = event.index
				_origin = event.position
				_touched = button
				get_viewport().set_input_as_handled()
				return
	elif not event.pressed and event.index == _finger:
		_finger = -1
		if not event.canceled and _touched.visible and not _touched.disabled \
			and _touched.get_global_rect().has_point(event.position) and _origin.distance_to(event.position) < 14.0:
			_touched.pressed.emit()
		_touched = null
		get_viewport().set_input_as_handled()


func _notification(what: int) -> void:
	if what == NOTIFICATION_APPLICATION_FOCUS_OUT:
		_finger = -1
		_touched = null
