class_name SiderionSettingRow
extends VBoxContainer

const TITLE: Font = preload("res://art/menu/Navigation-BoldItalic.ttf")
const SWITCH: Script = preload("res://ui/settings/setting_switch.gd")
const ARROW: Texture2D = preload("res://art/settings/arrow.svg")

var setting: StringName
var slider: HSlider
var value_text: Label
var toggle: SiderionSettingSwitch
var caption: Label
var shape: HBoxContainer
var _hint: Label
var _kind: String
var _options: Array = []
var _labels: Array = []
var _unit: String = ""
var _settings: SiderionSettings
var _icon: TextureRect


func setup(entry: Array, preferences: SiderionSettings) -> void:
	_settings = preferences
	setting = entry[0]
	name = String(setting) if not setting.is_empty() else String(entry[1]).validate_node_name()
	_kind = entry[3]
	add_theme_constant_override("separation", 0)
	shape = HBoxContainer.new()
	shape.add_theme_constant_override("separation", 13)
	add_child(shape)
	_icon = TextureRect.new()
	_icon.texture = load("res://art/settings/%s.svg" % entry[2]) as Texture2D
	_icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_icon.custom_minimum_size = Vector2(30, 29)
	_icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	shape.add_child(_icon)
	caption = Label.new()
	caption.text = entry[1]
	caption.add_theme_font_override("font", TITLE)
	caption.custom_minimum_size.x = 104
	caption.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	caption.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	shape.add_child(caption)
	match _kind:
		"screen":
			if OS.has_feature("mobile"):
				_make_locked_selector("Tela cheia", "O Android mantém SIDÉRION em tela cheia.")
			else:
				_make_choices([false, true], ["Janela", "Tela cheia"])
		"choice":
			_make_choices(entry[4], entry[5])
		"slider":
			_make_slider(entry)
		"toggle":
			toggle = SWITCH.new() as SiderionSettingSwitch
			toggle.custom_minimum_size = Vector2(132, 42)
			toggle.set_pressed_no_signal(bool(_settings.read(setting)))
			toggle.toggled.connect(_write)
			shape.add_child(toggle)
		"locked":
			if entry[2] == "language":
				_make_locked_selector(entry[4], entry[5])
			else:
				_make_locked(entry[4], entry[5])
	var rule: HSeparator = HSeparator.new()
	add_child(rule)
	refresh()


func _make_locked_selector(value: String, reason: String) -> void:
	_kind = "locked"
	for side: bool in [false, true]:
		var arrow: Button = _arrow(side)
		arrow.disabled = true
		arrow.modulate.a = 0.38
		arrow.tooltip_text = reason
		shape.add_child(arrow)
		if not side:
			value_text = _make_value(135.0)
			value_text.text = value
			value_text.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			value_text.tooltip_text = reason
			value_text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART


func _make_locked(value: String, reason: String) -> void:
	_kind = "locked"
	value_text = _make_value(165.0)
	value_text.text = value
	value_text.add_theme_color_override("font_color", Color("#adbbc8"))
	shape.tooltip_text = reason
	caption.tooltip_text = reason
	value_text.tooltip_text = reason
	if value == "Indisponível":
		_hint = Label.new()
		_hint.text = reason
		_hint.add_theme_color_override("font_color", Color("#b2c4d4"))
		_hint.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		_hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
		add_child(_hint)


func _make_value(width: float) -> Label:
	var result: Label = Label.new()
	result.custom_minimum_size.x = width
	result.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	result.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	result.add_theme_font_override("font", TITLE)
	shape.add_child(result)
	return result


func _make_choices(values: Array, labels: Array) -> void:
	_kind = "choice"
	_options = values
	_labels = labels
	var back: Button = _arrow(false)
	back.pressed.connect(_cycle.bind(-1))
	shape.add_child(back)
	value_text = _make_value(135.0)
	value_text.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	value_text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	var next: Button = _arrow(true)
	next.pressed.connect(_cycle.bind(1))
	shape.add_child(next)


func _arrow(right: bool) -> Button:
	var button: Button = Button.new()
	button.custom_minimum_size = Vector2(37, 42)
	button.tooltip_text = "Próxima opção" if right else "Opção anterior"
	button.accessibility_name = button.tooltip_text
	var image: TextureRect = TextureRect.new()
	image.texture = ARROW
	image.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	image.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	image.mouse_filter = Control.MOUSE_FILTER_IGNORE
	image.flip_h = right
	button.add_child(image)
	image.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	image.offset_left = -12
	image.offset_right = 12
	image.offset_top = -13
	image.offset_bottom = 13
	return button


func _make_slider(entry: Array) -> void:
	slider = HSlider.new()
	slider.custom_minimum_size = Vector2(134, 38)
	slider.min_value = float(entry[4])
	slider.max_value = float(entry[5])
	slider.step = float(entry[6])
	slider.accessibility_name = caption.text
	_unit = entry[7]
	shape.add_child(slider)
	value_text = _make_value(60.0)
	if entry.size() > 8:
		caption.tooltip_text = entry[8]
	slider.set_value_no_signal(float(_settings.read(setting)))
	slider.value_changed.connect(_write)


func _cycle(direction: int) -> void:
	var index: int = _options.find(_settings.read(setting))
	_write(_options[posmod(index + direction, _options.size())])


func _write(value: Variant) -> void:
	_settings.update(setting, value)


func refresh() -> void:
	var scale: float = float(_settings.read(&"interface_scale")) / 100.0
	var text_scale: float = float(_settings.read(&"text_size")) / 100.0
	shape.custom_minimum_size.y = 51.0 * scale
	_icon.custom_minimum_size = Vector2(30, 29) * scale
	caption.add_theme_font_size_override("font_size", roundi(21.0 * text_scale))
	if _hint != null:
		_hint.add_theme_font_size_override("font_size", roundi(12.0 * text_scale))
		_hint.visible = bool(_settings.read(&"indicators"))
	if value_text != null:
		value_text.add_theme_font_size_override("font_size", roundi(18.0 * text_scale))
	match _kind:
		"choice":
			var index: int = _options.find(_settings.read(setting))
			value_text.text = _labels[maxi(index, 0)]
		"slider":
			var value: int = int(_settings.read(setting))
			slider.set_value_no_signal(float(value))
			value_text.text = "%d%s" % [value, _unit]
		"toggle":
			var pressed: bool = bool(_settings.read(setting))
			if toggle.button_pressed != pressed:
				toggle.synchronize(pressed)
