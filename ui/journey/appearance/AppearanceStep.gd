class_name SiderionAppearanceStep
extends Control

signal selection_changed
signal model_confirmed(id: StringName)
signal hair_opened
signal hair_confirmed

const HAIR_PANEL: PackedScene = preload("res://ui/journey/appearance/hair/HairSelectionPanel.tscn")
const BLUE: Color = Color("#409cff")
const PINK: Color = Color("#ff70b5")
const NEUTRAL: Color = Color("#9a8b79")
const INK: Color = Color("#080a0fe8")
const PERSON_SYMBOLS: Texture2D = preload("res://art/identity/form_symbols.svg")

var draft: SiderionJourneyDraft

var _hair_panel: SiderionHairSelectionPanel
var _male: Button
var _female: Button
var _ready_button: Button
var _status: Label
var _styles: Dictionary[Button, StyleBoxFlat] = {}
var _symbols: Dictionary[Button, Label] = {}
var _blend_position: float = 0.0
var _lighting: Tween
var _finger: int = -1
var _pressed: Button
var _origin: Vector2

@onready var _preview: SiderionCharacterPreview = $CharacterPreview
@onready var _settings: SiderionSettings = get_node("/root/SettingsManager")


func _ready() -> void:
	if draft == null:
		draft = SiderionJourneyDraft.new()
	_build()
	sync_from_draft()


func sync_from_draft() -> void:
	if _lighting != null:
		_lighting.kill()
	var id: StringName = draft.base_model_id()
	_sync_character(id)
	_status.visible = draft.confirmed_base_model == id
	_set_light(1.0 if id == &"female" else 0.0)


func _build() -> void:
	var identity_icon: AtlasTexture = AtlasTexture.new()
	identity_icon.atlas = PERSON_SYMBOLS
	identity_icon.region = Rect2(44, 0, 44, 44)
	var icon: TextureRect = SiderionIdentityTheme.image(identity_icon, Vector2(44, 44))
	icon.position = Vector2(17, 14)
	icon.size = Vector2(46, 46)
	add_child(icon)
	_label_at("Seleção de Aparência", 25, Vector2(68, 14), SiderionIdentityTheme.BOLD)
	_label_at("Escolha o modelo base do seu astronauta.", 17, Vector2(68, 45), SiderionIdentityTheme.ITALIC)
	var rule: ColorRect = ColorRect.new()
	rule.color = Color("#c69a6895")
	rule.position = Vector2(16, 74)
	rule.size = Vector2(219, 1)
	rule.mouse_filter = MOUSE_FILTER_IGNORE
	add_child(rule)
	_label_at("Modelo Base", 17, Vector2(33, 98), SiderionIdentityTheme.ITALIC)
	_male = _card("Masculino", "♂", &"male", 34, 138)
	_female = _card("Feminino", "♀", &"female", 136, 138)
	_ready_button = _button("Ready", Vector2(34, 266), Vector2(190, 43))
	_ready_button.accessibility_name = "Pronto"
	_ready_button.pressed.connect(_confirm)
	var ready_text: Label = SiderionIdentityTheme.label("✓   Pronto", 21, SiderionIdentityTheme.BOLD)
	ready_text.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	ready_text.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_ready_button.add_child(ready_text)
	ready_text.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_status = _label_at("Modelo confirmado.", 12, Vector2(36, 312), SiderionIdentityTheme.ITALIC)
	_status.hide()


func _label_at(caption: String, font_size: int, at: Vector2, font: Font) -> Label:
	var label: Label = SiderionIdentityTheme.label(caption, font_size, font)
	label.position = at
	add_child(label)
	return label


func _card(caption: String, symbol: String, id: StringName, x: float, y: float) -> Button:
	var card: Button = _button(String(id), Vector2(x, y), Vector2(88, 102))
	card.accessibility_name = caption
	card.pressed.connect(_select.bind(id))
	var sign: Label = SiderionIdentityTheme.label(symbol, 45, SiderionIdentityTheme.BOOK, SiderionIdentityTheme.GOLD)
	sign.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	sign.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	card.add_child(sign)
	sign.anchor_right = 1.0
	sign.offset_top = 8.0
	sign.offset_bottom = 61.0
	_symbols[card] = sign
	var title: Label = SiderionIdentityTheme.label(caption, 17, SiderionIdentityTheme.BOLD)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	card.add_child(title)
	title.anchor_right = 1.0
	title.offset_top = 64.0
	return card


func _button(node_name: String, at: Vector2, dimensions: Vector2) -> Button:
	var button: Button = Button.new()
	button.name = node_name
	button.position = at
	button.size = dimensions
	add_child(button)
	var style: StyleBoxFlat = SiderionIdentityTheme.box(INK, NEUTRAL, 11, 3)
	_styles[button] = style
	for state: StringName in [&"normal", &"hover", &"pressed"]:
		button.add_theme_stylebox_override(state, style)
	return button


func _select(id: StringName) -> void:
	if draft.base_model_id() == id:
		return
	draft.select_base_model(id)
	if _hair_panel != null:
		draft.confirm_base_model()
		_begin_hair_edit(id)
	_sync_character(id)
	_status.hide()
	var target: float = 1.0 if id == &"female" else 0.0
	if _lighting != null:
		_lighting.kill()
	if bool(_settings.read(&"reduce_motion")):
		_set_light(target)
	else:
		_lighting = create_tween().set_trans(Tween.TRANS_SINE)
		_lighting.tween_method(_set_light, _blend_position, target, 0.25)
	selection_changed.emit()


func _set_light(amount: float) -> void:
	_blend_position = amount
	var ready_tint: Color = BLUE.lerp(PINK, amount)
	_light_button(_male, BLUE, 1.0 - amount)
	_light_button(_female, PINK, amount)
	_light_button(_ready_button, ready_tint, 1.0)
	_status.add_theme_color_override("font_color", ready_tint)
	if _hair_panel != null:
		_hair_panel.set_accent(ready_tint, bool(_settings.read(&"reduce_lights")))


func _light_button(button: Button, accent: Color, strength: float) -> void:
	var muted: float = 0.35 if bool(_settings.read(&"reduce_lights")) else 1.0
	var style: StyleBoxFlat = _styles[button]
	style.border_color = NEUTRAL.lerp(accent, strength)
	style.bg_color = INK.lerp(accent, strength * 0.105 * muted)
	style.shadow_color = Color(accent, strength * 0.33 * muted)
	style.shadow_size = 5
	if _symbols.has(button):
		_symbols[button].add_theme_color_override("font_color", SiderionIdentityTheme.GOLD.lerp(accent, strength))


func _confirm() -> void:
	if not draft.confirm_base_model():
		return
	_status.show()
	if _hair_panel == null:
		_hair_panel = HAIR_PANEL.instantiate() as SiderionHairSelectionPanel
		_hair_panel.draft = draft
		_hair_panel.hide()
		add_child(_hair_panel)
		_hair_panel.anchor_right = 1.0
		_hair_panel.anchor_bottom = 1.0
		_hair_panel.offset_right = -2
		_layout_hair()
		resized.connect(_layout_hair)
		_hair_panel.preview_changed.connect(_update_hair)
		_hair_panel.selection_confirmed.connect(func() -> void: hair_confirmed.emit())
		_set_light(_blend_position)
	var id: StringName = draft.base_model_id()
	_begin_hair_edit(id)
	_hair_panel.set_model(id)
	_hair_panel.reveal(bool(_settings.read(&"reduce_motion")))
	_update_hair()
	hair_opened.emit()
	model_confirmed.emit(draft.confirmed_base_model)


func _begin_hair_edit(id: StringName) -> void:
	var saved: Dictionary = draft.hair_choice(id)
	if not bool(saved[&"edited"]):
		draft.update_hair(id, saved[&"style_id"], saved[&"rgb"], true)


func _layout_hair() -> void:
	if size.x <= 0.0:
		return
	_hair_panel.anchor_left = maxf(0.610, (_preview.turn_end_x() + 4.0) / size.x)


func hair_is_open() -> bool:
	return _hair_panel != null and _hair_panel.visible


func _sync_character(id: StringName) -> void:
	_preview.show_model(id)
	if _hair_panel != null:
		_hair_panel.set_model(id)
	_update_hair()


func _update_hair() -> void:
	var data: Dictionary = draft.hair_choice(draft.base_model_id())
	_preview.show_hair(data[&"style_id"], data[&"rgb"], data[&"edited"])


func dismiss_hair_keyboard() -> bool:
	return _hair_panel != null and _hair_panel.dismiss_keyboard()


func hair_keyboard_visible(active: bool) -> void:
	if _hair_panel != null:
		_hair_panel.keyboard_visible(active)


func _input(event: InputEvent) -> void:
	if not is_visible_in_tree() or not event is InputEventScreenTouch:
		return
	if event.pressed and _finger == -1:
		for button: Button in [_male, _female, _ready_button]:
			if button.get_global_rect().has_point(event.position):
				_pressed = button
				_origin = event.position
				_finger = event.index
				get_viewport().set_input_as_handled()
				return
	elif not event.pressed and event.index == _finger:
		_finger = -1
		if not event.canceled and _origin.distance_to(event.position) < 12.0 \
			and _pressed.get_global_rect().has_point(event.position):
			_pressed.pressed.emit()
		_pressed = null
		get_viewport().set_input_as_handled()


func _notification(what: int) -> void:
	if what == NOTIFICATION_APPLICATION_FOCUS_OUT or what == NOTIFICATION_VISIBILITY_CHANGED:
		_finger = -1
		_pressed = null
