class_name SiderionSettingsMenu
extends Control

signal closed

const Catalog: Script = preload("res://ui/settings/settings_catalog.gd")
const ROW: Script = preload("res://ui/settings/setting_row.gd")
const JOYSTICK: Script = preload("res://ui/joystick.gd")
const CATEGORY_NAMES: PackedStringArray = ["GERAL", "GRÁFICOS", "ÁUDIO", "CONTROLES", "ACESSIBILIDADE"]
const CATEGORY_ICONS: PackedStringArray = ["general", "graphics", "audio", "controls", "access"]

var category: int = 0
var _buttons: Array[Button] = []
var _captions: Array[Label] = []
var _rows: Array[SiderionSettingRow] = []
var _joystick: StageJoystick
var _preview_readout: Label
var _phase: float = 0.0
var _pointer: int = -1
var _press_position: Vector2
var _last_position: Vector2
var _last_motion: int
var _dragged: bool
var _touching_scroll: bool
var _touching_slider: bool
var _scroll_value: float
var _velocity: float
var _category_tween: Tween
var _highlight_tween: Tween
var _closing: bool = false

@onready var _settings: SiderionSettings = get_node("/root/SettingsManager")
@onready var _safe: Control = $Safe
@onready var _back: Button = $Safe/Header/Back
@onready var _title: Label = $Safe/Header/Title
@onready var _nav: Panel = $Safe/Left
@onready var _right: Panel = $Safe/Right
@onready var _categories: VBoxContainer = $Safe/Left/Categories
@onready var _halo: ColorRect = $Safe/Left/Halo
@onready var _heading: Label = $Safe/Right/Contents/Heading
@onready var _scroll: ScrollContainer = $Safe/Right/Contents/Scroll
@onready var _list: VBoxContainer = $Safe/Right/Contents/Scroll/List
@onready var _note: Label = $Safe/Right/Contents/Footer/Note
@onready var _restore: Button = $Safe/Right/Contents/Footer/Restore
@onready var _fps_view: Label = $Safe/Fps
@onready var _confirm: Control = $Confirm
@onready var _cancel: Button = $Confirm/Card/Content/Actions/Cancel
@onready var _confirm_restore: Button = $Confirm/Card/Content/Actions/Restore
@onready var _sound: AudioStreamPlayer = $Sound
@onready var _ambience: AudioStreamPlayer = $Ambience


func _ready() -> void:
	_settings.changed.connect(_settings_changed)
	_settings.save_failed.connect(_save_failed)
	_back.pressed.connect(request_back)
	_restore.pressed.connect(_show_restore)
	_cancel.pressed.connect(_hide_restore)
	_confirm_restore.pressed.connect(_restore_defaults)
	for i: int in range(CATEGORY_NAMES.size()):
		var item: Button = Button.new()
		item.flat = true
		item.accessibility_name = CATEGORY_NAMES[i]
		item.size_flags_vertical = Control.SIZE_EXPAND_FILL
		item.pressed.connect(_select_category.bind(i))
		_categories.add_child(item)
		_buttons.append(item)
		var icon: TextureRect = TextureRect.new()
		icon.texture = load("res://art/settings/%s.svg" % CATEGORY_ICONS[i]) as Texture2D
		icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
		item.add_child(icon)
		icon.anchor_top = 0.5
		icon.anchor_bottom = 0.5
		icon.offset_left = 13.0
		icon.offset_right = 42.0
		icon.offset_top = -14.5
		icon.offset_bottom = 14.5
		var caption: Label = Label.new()
		caption.text = CATEGORY_NAMES[i]
		caption.mouse_filter = Control.MOUSE_FILTER_IGNORE
		caption.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		caption.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
		item.add_child(caption)
		caption.anchor_right = 1.0
		caption.anchor_bottom = 1.0
		caption.offset_left = 67.0
		caption.offset_right = -3.0
		_captions.append(caption)
		if i < CATEGORY_NAMES.size() - 1:
			var rule: HSeparator = HSeparator.new()
			rule.mouse_filter = Control.MOUSE_FILTER_IGNORE
			rule.modulate.a = 0.47
			item.add_child(rule)
			rule.anchor_right = 1.0
			rule.anchor_top = 1.0
			rule.anchor_bottom = 1.0
			rule.offset_left = 16.0
			rule.offset_right = -9.0
	_categories.sort_children.connect(_align_halo)
	resized.connect(_fit_safe_area)
	_fit_safe_area()
	_select_category(0, false)
	_settings_changed(&"")
	var stream: AudioStreamOggVorbis = _ambience.stream as AudioStreamOggVorbis
	stream.loop = true
	_ambience.play()


func _exit_tree() -> void:
	_ambience.stop()
	_sound.stop()
	_settings.flush()


func _process(delta: float) -> void:
	var steady: bool = bool(_settings.read(&"reduce_motion"))
	if not steady:
		_phase += delta
	var material_settings: ShaderMaterial = _halo.material as ShaderMaterial
	material_settings.set_shader_parameter("phase", _phase * 1.28 + 2.7)
	if _pointer == -1 and absf(_velocity) > 12.0:
		_set_scroll(_scroll_value + _velocity * delta)
		_velocity *= exp(-delta * (17.0 if steady else 6.5))
	if _fps_view.visible:
		_fps_view.text = "%d FPS" % Engine.get_frames_per_second()
	if is_instance_valid(_joystick) and is_instance_valid(_preview_readout):
		var direction: Vector2 = _joystick.direction
		_preview_readout.text = "Arraste o joystick para testar." if direction.is_zero_approx() else "Direção %+.2f, %+.2f" % [direction.x, direction.y]


func _notification(what: int) -> void:
	if what == NOTIFICATION_APPLICATION_FOCUS_OUT and _pointer >= 0:
		if _touching_slider:
			_mouse_button.call_deferred(Vector2(-10.0, -10.0), false)
		_pointer = -1
		_velocity = 0.0


func _unhandled_key_input(event: InputEvent) -> void:
	if event.is_action_pressed(&"ui_cancel") and not event.is_echo():
		request_back()
		get_viewport().set_input_as_handled()


func _input(event: InputEvent) -> void:
	if _closing:
		return
	if event is InputEventScreenTouch:
		if event.pressed:
			_touch_start(event)
		elif event.index == _pointer:
			_touch_end(event)
	elif event is InputEventScreenDrag and event.index == _pointer:
		_touch_move(event)


func _touch_start(event: InputEventScreenTouch) -> void:
	if _pointer != -1:
		return
	if not _confirm.visible and is_instance_valid(_joystick) and _joystick.contains_point(event.position) \
		and _scroll.get_global_rect().has_point(event.position):
		return
	_pointer = event.index
	_press_position = event.position
	_last_position = event.position
	_last_motion = Time.get_ticks_usec()
	_dragged = false
	_velocity = 0.0
	_touching_scroll = not _confirm.visible and _scroll.get_global_rect().has_point(event.position)
	_scroll_value = _scroll.scroll_vertical
	_touching_slider = false
	if _touching_scroll:
		for row: SiderionSettingRow in _rows:
			if row.slider != null and row.slider.get_global_rect().has_point(event.position):
				_touching_slider = true
				_mouse_button.call_deferred(event.position, true)
				break
	get_viewport().set_input_as_handled()


func _touch_move(event: InputEventScreenDrag) -> void:
	var point: Vector2 = event.position
	if _touching_slider:
		var motion: InputEventMouseMotion = InputEventMouseMotion.new()
		motion.position = point
		motion.global_position = point
		motion.relative = event.relative
		motion.button_mask = MOUSE_BUTTON_MASK_LEFT
		_mouse_motion.call_deferred(motion)
	elif _touching_scroll:
		if not _dragged and point.distance_to(_press_position) >= 8.0:
			_dragged = true
			_last_position = _press_position
		if _dragged:
			var now: int = Time.get_ticks_usec()
			var displacement: float = _last_position.y - point.y
			var elapsed: float = clampf(float(now - _last_motion) / 1_000_000.0, 0.013, 0.075)
			_set_scroll(_scroll_value + displacement)
			_velocity = lerpf(_velocity, clampf(displacement / elapsed, -950.0, 950.0), 0.50)
			_last_motion = now
	_last_position = point
	get_viewport().set_input_as_handled()


func _touch_end(event: InputEventScreenTouch) -> void:
	_pointer = -1
	if _touching_slider:
		_mouse_button.call_deferred(Vector2(-10.0, -10.0) if event.canceled else event.position, false)
	elif not event.canceled and not _dragged and event.position.distance_to(_press_position) < 8.0:
		_mouse_button.call_deferred(event.position, true)
		_mouse_button.call_deferred(event.position, false)
	if event.canceled or Time.get_ticks_usec() - _last_motion > 105000:
		_velocity = 0.0
	get_viewport().set_input_as_handled()


func _mouse_button(point: Vector2, pressed: bool) -> void:
	if _closing or not is_inside_tree():
		return
	var button: InputEventMouseButton = InputEventMouseButton.new()
	button.position = point
	button.global_position = point
	button.pressed = pressed
	button.button_index = MOUSE_BUTTON_LEFT
	button.button_mask = MOUSE_BUTTON_MASK_LEFT if pressed else 0
	get_viewport().push_input(button, true)


func _mouse_motion(event: InputEventMouseMotion) -> void:
	if not _closing and is_inside_tree():
		get_viewport().push_input(event, true)


func _set_scroll(value: float) -> void:
	var bar: VScrollBar = _scroll.get_v_scroll_bar()
	_scroll_value = clampf(value, bar.min_value, maxf(bar.min_value, bar.max_value - bar.page))
	_scroll.scroll_vertical = roundi(_scroll_value)


func _select_category(index: int, animate: bool = true) -> void:
	category = index
	_heading.text = CATEGORY_NAMES[index]
	var enabled: bool = animate and not bool(_settings.read(&"reduce_motion"))
	if _category_tween != null:
		_category_tween.kill()
	for child: Node in _list.get_children():
		_list.remove_child(child)
		child.queue_free()
	_rows.clear()
	_joystick = null
	_preview_readout = null
	_velocity = 0.0
	_set_scroll(0.0)
	if index == 3:
		_build_preview()
	for entry: Array in Catalog.CATALOG[index]:
		var row: SiderionSettingRow = ROW.new() as SiderionSettingRow
		row.setup(entry, _settings)
		_list.add_child(row)
		_rows.append(row)
	_update_category_labels()
	_align_halo.call_deferred(enabled)
	if enabled:
		_category_tween = create_tween().set_parallel(true).set_trans(Tween.TRANS_SINE)
		_category_tween.tween_property(_list, "modulate:a", 1.0, 0.17).from(0.48)
		_category_tween.tween_property(_list, "position:x", 0.0, 0.18).from(9.0)
	else:
		_list.modulate.a = 1.0
		_list.position.x = 0.0
	if animate:
		_sound.play()
		_settings.pulse()


func _build_preview() -> void:
	var tray: Panel = Panel.new()
	tray.custom_minimum_size.y = 156
	tray.add_theme_stylebox_override("panel", _glass(Color("#121f32db")))
	var title: Label = Label.new()
	title.text = "Prévia interativa"
	title.position = Vector2(16, 13)
	title.anchor_right = 1.0
	title.offset_right = -16.0
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.mouse_filter = Control.MOUSE_FILTER_IGNORE
	tray.add_child(title)
	_preview_readout = Label.new()
	_preview_readout.position = Vector2(16, 36)
	_preview_readout.anchor_right = 1.0
	_preview_readout.offset_right = -16.0
	_preview_readout.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_preview_readout.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_preview_readout.add_theme_font_size_override("font_size", 13)
	tray.add_child(_preview_readout)
	_joystick = JOYSTICK.new() as StageJoystick
	_joystick.name = "Joystick"
	tray.name = "Preview"
	_joystick.preview_mode = true
	_joystick.mouse_filter = Control.MOUSE_FILTER_IGNORE
	tray.add_child(_joystick)
	_list.add_child(tray)


func _align_halo(animate: bool = false) -> void:
	if _buttons.is_empty():
		return
	var row: Button = _buttons[category]
	var p: Vector2 = _categories.position + row.position - Vector2(5.0, 0.0)
	var dimensions: Vector2 = Vector2(row.size.x + 10.0, row.size.y)
	if _highlight_tween != null:
		_highlight_tween.kill()
	if animate:
		_highlight_tween = create_tween().set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
		_highlight_tween.tween_property(_halo, "position", p, 0.22)
	else:
		_halo.position = p
	_halo.size = dimensions
	(_halo.material as ShaderMaterial).set_shader_parameter("panel_size", dimensions)


func _update_category_labels() -> void:
	var text_scale: float = float(_settings.read(&"text_size")) / 100.0
	for i: int in range(_buttons.size()):
		var row: Label = _captions[i]
		row.add_theme_font_override("font", preload("res://art/menu/Navigation-BoldItalic.ttf"))
		row.add_theme_font_size_override("font_size", roundi(18.0 * text_scale))
		row.add_theme_color_override("font_color", Color("#ffffff") if i == category else Color("#c5d3df"))


func _settings_changed(key: StringName) -> void:
	if key == &"" or key in [&"interface_scale", &"text_size", &"contrast", &"indicators"]:
		var contrast: bool = bool(_settings.read(&"contrast"))
		_nav.add_theme_stylebox_override("panel", _glass(Color("#020610f7") if contrast else Color("#07101bbb")))
		_right.add_theme_stylebox_override("panel", _glass(Color("#020610fb") if contrast else Color("#0a1522be")))
		var scale: float = float(_settings.read(&"text_size")) / 100.0
		_title.add_theme_font_size_override("font_size", roundi(32.0 * scale))
		_heading.add_theme_font_size_override("font_size", roundi(25.0 * scale))
		_update_category_labels()
		for row: SiderionSettingRow in _rows:
			row.refresh()
	else:
		for row: SiderionSettingRow in _rows:
			if row.setting == key:
				row.refresh()
	_fps_view.visible = bool(_settings.read(&"fps_counter"))
	(_halo.material as ShaderMaterial).set_shader_parameter("luminance",
		0.17 if bool(_settings.read(&"reduce_lights")) else float(_settings.read(&"glow")))


func _glass(fill: Color) -> StyleBoxFlat:
	var style: StyleBoxFlat = StyleBoxFlat.new()
	style.bg_color = fill
	style.border_color = Color("#75889c92")
	style.set_border_width_all(1)
	style.set_corner_radius_all(15)
	return style


func _fit_safe_area() -> void:
	if not OS.has_feature("android"):
		return
	var native: Vector2 = Vector2(DisplayServer.window_get_size())
	var safe_rect: Rect2i = DisplayServer.get_display_safe_area()
	if native.x <= 0 or native.y <= 0 or not safe_rect.has_area():
		return
	var factor: Vector2 = size / native
	_safe.offset_left = maxf(float(safe_rect.position.x), 0.0) * factor.x
	_safe.offset_top = maxf(float(safe_rect.position.y), 0.0) * factor.y
	_safe.offset_right = -maxf(native.x - safe_rect.end.x, 0.0) * factor.x
	_safe.offset_bottom = -maxf(native.y - safe_rect.end.y, 0.0) * factor.y


func _show_restore() -> void:
	_safe.process_mode = Node.PROCESS_MODE_DISABLED
	_confirm.show()
	_cancel.grab_focus()
	_sound.play()


func _hide_restore() -> void:
	_safe.process_mode = Node.PROCESS_MODE_INHERIT
	_confirm.hide()
	_restore.grab_focus()


func _restore_defaults() -> void:
	_settings.restore_defaults()
	if _settings.flush() == OK:
		_note.text = "Preferências restauradas."
	_hide_restore()


func _save_failed() -> void:
	_note.text = "Não foi possível gravar as preferências."


func request_back() -> void:
	if _confirm.visible:
		_hide_restore()
	elif not _closing and _settings.flush() == OK:
		_closing = true
		_sound.play()
		closed.emit()
