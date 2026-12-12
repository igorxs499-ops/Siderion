class_name SiderionDifficultyStep
extends Control

signal selection_changed

const SYMBOLS: Texture2D = preload("res://art/difficulty/symbols.svg")
const BANNER_SHADER: Shader = preload("res://ui/journey/difficulty_banner.gdshader")

var draft: SiderionJourneyDraft
var selected: SiderionDifficultyDefinition

var _options: Array[SiderionDifficultyDefinition]
var _cards: Array[Button] = []
var _marks: Array[TextureRect] = []
var _illustrations: Dictionary[StringName, Texture2D]
var _front: TextureRect
var _under: TextureRect
var _icon: TextureRect
var _title: Label
var _description: Label
var _traits: ScrollContainer
var _trait_rows: VBoxContainer
var _notice: Label
var _blend: Tween
var _finger: int = -1
var _start: Vector2
var _previous: Vector2
var _dragged: bool
var _card_at_press: Button
var _scroll_at_press: bool

@onready var _settings: SiderionSettings = get_node("/root/SettingsManager")


func _ready() -> void:
	if draft == null:
		draft = SiderionJourneyDraft.new()
	if theme == null:
		theme = SiderionIdentityTheme.build()
	_options = SiderionDifficultyDefinition.catalog()
	_build()
	_select(draft.difficulty_id, false)


func confirm() -> bool:
	if not draft.submit_difficulty():
		return false
	_notice.show()
	return true


func _build() -> void:
	var layout: HBoxContainer = HBoxContainer.new()
	layout.mouse_filter = MOUSE_FILTER_IGNORE
	add_child(layout)
	layout.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	layout.add_theme_constant_override("separation", 12)

	var left: PanelContainer = PanelContainer.new()
	left.size_flags_horizontal = SIZE_EXPAND_FILL
	left.size_flags_stretch_ratio = 1.2
	left.add_theme_stylebox_override("panel", SiderionIdentityTheme.box(
		Color("#080a0dea"), Color("#a88b6bc5"), 14, 14))
	layout.add_child(left)
	var stack: VBoxContainer = VBoxContainer.new()
	stack.add_theme_constant_override("separation", 8)
	left.add_child(stack)

	var heading: HBoxContainer = HBoxContainer.new()
	heading.add_theme_constant_override("separation", 15)
	heading.custom_minimum_size.y = 48.0
	stack.add_child(heading)
	heading.add_child(SiderionIdentityTheme.image(_symbol(Rect2(0, 0, 48, 48)), Vector2(49, 48)))
	var introduction: VBoxContainer = VBoxContainer.new()
	introduction.alignment = BoxContainer.ALIGNMENT_CENTER
	introduction.add_theme_constant_override("separation", 4)
	heading.add_child(introduction)
	introduction.add_child(SiderionIdentityTheme.label(tr("Nível de Dificuldade"), 24, SiderionIdentityTheme.BOLD))
	introduction.add_child(SiderionIdentityTheme.label(tr("Defina o nível de desafio da sua jornada."), 16,
		SiderionIdentityTheme.ITALIC, SiderionIdentityTheme.IVORY))
	stack.add_child(HSeparator.new())

	var group: ButtonGroup = ButtonGroup.new()
	for definition: SiderionDifficultyDefinition in _options:
		_build_card(stack, group, definition)
	_build_info(layout)


func _build_card(parent: VBoxContainer, group: ButtonGroup, definition: SiderionDifficultyDefinition) -> void:
	var card: Button = Button.new()
	card.name = definition.id
	card.accessibility_name = tr(definition.title)
	card.accessibility_description = tr(definition.summary)
	card.custom_minimum_size.y = 50.0
	card.size_flags_vertical = SIZE_EXPAND_FILL
	card.toggle_mode = true
	card.button_group = group
	card.add_theme_stylebox_override("normal", SiderionIdentityTheme.box(Color("#0a0d11c4"), Color("#7f736a91"), 10, 0))
	card.add_theme_stylebox_override("hover", SiderionIdentityTheme.box(Color("#171615de"), Color("#a38c71c6"), 10, 0))
	var selected_style: StyleBoxFlat = SiderionIdentityTheme.box(Color("#191510ee"), Color("#e6bc8b"), 10, 0)
	selected_style.set_border_width_all(2)
	selected_style.shadow_color = Color("#c28e561a")
	selected_style.shadow_size = 3
	card.add_theme_stylebox_override("pressed", selected_style)
	card.add_theme_stylebox_override("hover_pressed", selected_style)
	parent.add_child(card)
	_cards.append(card)

	var face: HBoxContainer = HBoxContainer.new()
	face.mouse_filter = MOUSE_FILTER_IGNORE
	face.add_theme_constant_override("separation", 13)
	card.add_child(face)
	face.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	face.offset_left = 15.0
	face.offset_right = -15.0
	face.add_child(SiderionIdentityTheme.image(_symbol(definition.icon_region), Vector2(57, 35)))

	var copy: VBoxContainer = VBoxContainer.new()
	copy.mouse_filter = MOUSE_FILTER_IGNORE
	copy.size_flags_horizontal = SIZE_EXPAND_FILL
	copy.alignment = BoxContainer.ALIGNMENT_CENTER
	copy.add_theme_constant_override("separation", 1)
	face.add_child(copy)
	var title_row: HBoxContainer = HBoxContainer.new()
	title_row.mouse_filter = MOUSE_FILTER_IGNORE
	title_row.add_theme_constant_override("separation", 12)
	copy.add_child(title_row)
	title_row.add_child(SiderionIdentityTheme.label(tr(definition.title), 19, SiderionIdentityTheme.BOLD))
	if definition.id == SiderionDifficultyDefinition.DEFAULT_ID:
		var badge: PanelContainer = PanelContainer.new()
		badge.mouse_filter = MOUSE_FILTER_IGNORE
		badge.size_flags_vertical = SIZE_SHRINK_CENTER
		var badge_style: StyleBoxFlat = SiderionIdentityTheme.box(Color("#684521"), Color("#a78053"), 9, 1)
		badge_style.content_margin_left = 7.0
		badge_style.content_margin_right = 7.0
		badge.add_theme_stylebox_override("panel", badge_style)
		badge.add_child(SiderionIdentityTheme.label(tr("RECOMENDADO"), 10, SiderionIdentityTheme.ITALIC, SiderionIdentityTheme.IVORY))
		title_row.add_child(badge)
	var summary: Label = SiderionIdentityTheme.label(tr(definition.summary), 13, SiderionIdentityTheme.ITALIC, SiderionIdentityTheme.IVORY)
	summary.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	copy.add_child(summary)

	var mark: TextureRect = SiderionIdentityTheme.image(_radio(false), Vector2(25.0, 25.0))
	mark.size_flags_vertical = SIZE_SHRINK_CENTER
	face.add_child(mark)
	_marks.append(mark)
	card.pressed.connect(_select.bind(definition.id, true))


func _build_info(layout: HBoxContainer) -> void:
	var column: VBoxContainer = VBoxContainer.new()
	column.size_flags_horizontal = SIZE_EXPAND_FILL
	column.add_theme_constant_override("separation", 5)
	layout.add_child(column)

	var outer: PanelContainer = PanelContainer.new()
	outer.custom_minimum_size.y = 285.0
	outer.add_theme_stylebox_override("panel", SiderionIdentityTheme.box(Color("#04070bd9"), Color("#797068a9"), 17, 7))
	column.add_child(outer)
	var panel: Panel = Panel.new()
	panel.clip_contents = true
	panel.add_theme_stylebox_override("panel", SiderionIdentityTheme.box(Color("#0a0c10fd"), Color("#b09979ba"), 12, 0))
	outer.add_child(panel)

	_under = _banner(panel, "PreviousIllustration")
	_front = _banner(panel, "Illustration")
	var content: VBoxContainer = VBoxContainer.new()
	content.mouse_filter = MOUSE_FILTER_IGNORE
	content.add_theme_constant_override("separation", 3)
	panel.add_child(content)
	content.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	content.offset_top = 91.0
	content.offset_left = 17.0
	content.offset_right = -17.0
	content.offset_bottom = -10.0

	var heading: HBoxContainer = HBoxContainer.new()
	heading.add_theme_constant_override("separation", 12)
	content.add_child(heading)
	_icon = SiderionIdentityTheme.image(null, Vector2(43, 40))
	_icon.size_flags_vertical = SIZE_SHRINK_BEGIN
	heading.add_child(_icon)
	var text: VBoxContainer = VBoxContainer.new()
	text.size_flags_horizontal = SIZE_EXPAND_FILL
	text.add_theme_constant_override("separation", 2)
	heading.add_child(text)
	_title = SiderionIdentityTheme.label("", 22, SiderionIdentityTheme.BOLD)
	_title.name = "DifficultyTitle"
	text.add_child(_title)
	_description = SiderionIdentityTheme.label("", 13, SiderionIdentityTheme.BOOK, SiderionIdentityTheme.IVORY)
	_description.name = "DifficultyDescription"
	_description.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	text.add_child(_description)

	var separator: HBoxContainer = HBoxContainer.new()
	separator.add_theme_constant_override("separation", 12)
	for index: int in range(3):
		if index == 1:
			separator.add_child(SiderionIdentityTheme.label(tr("Características"), 14,
				SiderionIdentityTheme.BOOK, SiderionIdentityTheme.GOLD))
		else:
			var rule: HSeparator = HSeparator.new()
			rule.size_flags_horizontal = SIZE_EXPAND_FILL
			separator.add_child(rule)
	content.add_child(separator)

	_traits = ScrollContainer.new()
	_traits.name = "Traits"
	_traits.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	_traits.size_flags_vertical = SIZE_EXPAND_FILL
	content.add_child(_traits)
	_trait_rows = VBoxContainer.new()
	_trait_rows.size_flags_horizontal = SIZE_EXPAND_FILL
	_trait_rows.add_theme_constant_override("separation", 1)
	_traits.add_child(_trait_rows)
	_notice = SiderionIdentityTheme.label(tr("Dificuldade registrada."), 13, SiderionIdentityTheme.ITALIC, SiderionIdentityTheme.GOLD)
	_notice.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_notice.hide()
	_notice.mouse_filter = MOUSE_FILTER_IGNORE
	add_child(_notice)
	_notice.anchor_left = 0.56
	_notice.anchor_right = 0.94
	_notice.anchor_top = 1.0
	_notice.anchor_bottom = 1.0
	_notice.offset_top = 2.0
	_notice.offset_bottom = 23.0


func _banner(panel: Control, node_name: String) -> TextureRect:
	var banner: TextureRect = SiderionIdentityTheme.image(null, Vector2.ZERO)
	banner.name = node_name
	banner.texture_filter = TEXTURE_FILTER_NEAREST
	banner.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	var material: ShaderMaterial = ShaderMaterial.new()
	material.shader = BANNER_SHADER
	banner.material = material
	panel.add_child(banner)
	banner.anchor_right = 1.0
	banner.offset_bottom = 113.0
	return banner


func _symbol(region: Rect2) -> AtlasTexture:
	var texture: AtlasTexture = AtlasTexture.new()
	texture.atlas = SYMBOLS
	texture.region = region
	texture.filter_clip = true
	return texture


func _radio(active: bool) -> AtlasTexture:
	return _symbol(Rect2(288 if active else 240, 0, 48, 48))


func _select(id: StringName, interactive: bool) -> void:
	var index: int = SiderionDifficultyDefinition.IDS.find(id)
	if index < 0:
		index = SiderionDifficultyDefinition.IDS.find(SiderionDifficultyDefinition.DEFAULT_ID)
	var definition: SiderionDifficultyDefinition = _options[index]
	if selected == definition:
		return
	selected = definition
	draft.select_difficulty(definition.id)
	for row: int in range(_cards.size()):
		var active: bool = row == index
		_cards[row].set_pressed_no_signal(active)
		_marks[row].texture = _radio(active)
	_title.text = tr(definition.title)
	_description.text = tr(definition.description)
	_icon.texture = _symbol(definition.icon_region)
	for row: Node in _trait_rows.get_children():
		_trait_rows.remove_child(row)
		row.queue_free()
	for line: String in definition.traits:
		var entry: HBoxContainer = HBoxContainer.new()
		entry.add_theme_constant_override("separation", 6)
		entry.add_child(SiderionIdentityTheme.label("✓", 14, SiderionIdentityTheme.BOOK, SiderionIdentityTheme.GOLD))
		var feature_label: Label = SiderionIdentityTheme.label(tr(line), 13, SiderionIdentityTheme.BOOK)
		feature_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		feature_label.size_flags_horizontal = SIZE_EXPAND_FILL
		entry.add_child(feature_label)
		_trait_rows.add_child(entry)
	_traits.scroll_vertical = 0
	_notice.visible = draft.submitted_difficulty_id == definition.id
	_show_illustration(definition, interactive and not bool(_settings.read(&"reduce_motion")))
	if interactive:
		selection_changed.emit()


func _show_illustration(definition: SiderionDifficultyDefinition, animate: bool) -> void:
	if not _illustrations.has(definition.id):
		_illustrations[definition.id] = load(definition.illustration_path) as Texture2D
	if _blend != null:
		_blend.kill()
	var previous: Texture2D = _front.texture if _front.modulate.a >= 0.5 else _under.texture
	_front.texture = _illustrations[definition.id]
	_under.texture = previous if animate else null
	if _under.texture != null:
		_front.modulate.a = 0.0
		_blend = create_tween().set_trans(Tween.TRANS_SINE)
		_blend.tween_property(_front, "modulate:a", 1.0, 0.24)
		_blend.tween_callback(_clear_previous)
	else:
		_front.modulate.a = 1.0


func _clear_previous() -> void:
	_under.texture = null


func _input(event: InputEvent) -> void:
	if not is_visible_in_tree():
		return
	if event is InputEventScreenTouch:
		if event.pressed and _finger == -1:
			_card_at_press = null
			for option: Button in _cards:
				if option.get_global_rect().has_point(event.position):
					_card_at_press = option
					break
			_scroll_at_press = _traits.get_global_rect().has_point(event.position)
			if _card_at_press == null and not _scroll_at_press:
				return
			_finger = event.index
			_start = event.position
			_previous = _start
			_dragged = false
		elif not event.pressed and event.index == _finger:
			_finger = -1
			if not event.canceled and not _dragged and _start.distance_to(event.position) < 11.0 \
				and _card_at_press != null and _card_at_press.get_global_rect().has_point(event.position):
				_card_at_press.pressed.emit()
		else:
			return
		get_viewport().set_input_as_handled()
	elif event is InputEventScreenDrag and event.index == _finger:
		_dragged = _dragged or _start.distance_to(event.position) >= 11.0
		if _dragged and _scroll_at_press:
			_traits.scroll_vertical += roundi(_previous.y - event.position.y)
		_previous = event.position
		get_viewport().set_input_as_handled()


func _notification(what: int) -> void:
	if what == NOTIFICATION_APPLICATION_FOCUS_OUT or what == NOTIFICATION_VISIBILITY_CHANGED:
		_finger = -1
