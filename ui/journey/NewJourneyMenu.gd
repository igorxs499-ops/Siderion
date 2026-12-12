class_name SiderionNewJourneyMenu
extends Control

signal closed
signal identity_confirmed(data: Dictionary[StringName, String])

const SELECT: AudioStream = preload("res://art/menu/select.wav")
const COMPLETE: AudioStream = preload("res://art/menu/confirm.wav")
const STEPS: PackedStringArray = ["Identidade", "Dificuldade", "Seleção de Aparência", "Confirmação"]

var draft: SiderionJourneyDraft = SiderionJourneyDraft.new()
var _closing: bool
var _keyboard_height: float
var _drift: float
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
	for index: int in range(STEPS.size()):
		var active: bool = index == 0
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
			SiderionIdentityTheme.GOLD if active else Color("#796b5526"), 17, 2))

		var title: Label = SiderionIdentityTheme.label(STEPS[index], 15,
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
			Color("#261a13") if active else Color("#090b0e"), SiderionIdentityTheme.GOLD, 18, 0)
		circle.set_border_width_all(2)
		disc.add_theme_stylebox_override("panel", circle)
		var numeral: Label = SiderionIdentityTheme.label(str(index + 1), 23, SiderionIdentityTheme.BOOK)
		numeral.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		numeral.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		disc.add_child(numeral)
		if index < STEPS.size() - 1:
			var arrow: Label = SiderionIdentityTheme.label("⟶", 21, SiderionIdentityTheme.BOOK, SiderionIdentityTheme.GOLD)
			arrow.custom_minimum_size.x = 24.0
			arrow.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
			arrow.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			_progress.add_child(arrow)


func _update_next(valid: bool) -> void:
	_next.disabled = not valid
	_next_arrow.modulate.a = 1.0 if valid else 0.48


func _play_selection() -> void:
	_sound.stream = SELECT
	_sound.play()


func _confirm() -> void:
	if _closing or not _identity.confirm():
		return
	_sound.stream = COMPLETE
	_sound.play()
	identity_confirmed.emit(draft.submitted_identity.duplicate())


func request_back() -> void:
	if _closing or _identity.dismiss_input():
		return
	_closing = true
	closed.emit()


func _process(delta: float) -> void:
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
