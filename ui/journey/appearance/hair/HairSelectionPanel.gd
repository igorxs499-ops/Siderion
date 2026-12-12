class_name SiderionHairSelectionPanel
extends Panel

signal preview_changed
signal selection_confirmed

const GOLD: Color = Color("#e5be85")
const DARK: Color = Color("#080a0cec")
const TOUCH_SLOP: float = 8.0
const SCROLL_ROW: float = 39.0
const HAIR_ICON: Texture2D = preload("res://art/appearance/hair/hair_icon.svg")

var draft: SiderionJourneyDraft
var _model: StringName
var _selected: StringName
var _edited: bool
var _color: SiderionHairColorController = SiderionHairColorController.new()
var _tiles: Dictionary[StringName, Button] = {}
var _scroll: ScrollContainer
var _grid: GridContainer
var _ready_button: Button
var _ready_style: StyleBoxFlat
var _original: Button
var _status: Label
var _swatch: ColorRect
var _sliders: Array[SiderionHairSlider] = []
var _fields: Array[LineEdit] = []
var _targets: Array[Control] = []
var _finger: int = -1
var _touch_target: Control
var _origin: Vector2
var _last: Vector2
var _last_ms: int
var _speed: float
var _offset: float
var _scroll_gesture: bool
var _scroll_drag: bool
var _touch_moved: bool
var _entrance: Tween
var _reduced_motion: bool
var _header: HBoxContainer
var _catalog_atlas: Texture2D
var _selection_tween: Tween


func _ready() -> void:
	add_theme_stylebox_override(&"panel", SiderionIdentityTheme.box(DARK, GOLD, 17))
	clip_contents = true
	_build()
	_color.changed.connect(_on_color)
	set_process(false)


func reveal(reduce_motion: bool) -> void:
	_reduced_motion = reduce_motion
	if visible:
		return
	show()
	if _entrance != null:
		_entrance.kill()
	if reduce_motion:
		modulate.a = 1.0
		return
	_entrance = create_tween().set_parallel().set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	_entrance.tween_property(self, "modulate:a", 1.0, 0.22).from(0.0)
	_entrance.tween_property(self, "offset_left", 0.0, 0.22).from(12.0)


func set_model(model_id: StringName) -> void:
	var swap: bool = _model != model_id
	if swap and _selection_tween != null:
		_selection_tween.kill()
	_model = model_id
	var saved: Dictionary = draft.hair_choice(model_id)
	_selected = SiderionHairCatalog.resolve(model_id, StringName(saved[&"style_id"])).id
	_color.restore(saved[&"rgb"])
	_edited = bool(saved[&"edited"])
	if swap:
		_build_catalog()
	_update_choices()
	_sync_color_fields()
	_update_status()


func set_accent(tint: Color, muted: bool) -> void:
	_ready_style.border_color = tint.lerp(Color.WHITE, 0.18)
	_ready_style.bg_color = Color("#080b12").lerp(tint, 0.07 if muted else 0.13)
	_ready_style.shadow_color = Color(tint, 0.19 if muted else 0.34)
	_ready_style.shadow_size = 4


func _build() -> void:
	var content: VBoxContainer = VBoxContainer.new()
	content.add_theme_constant_override("separation", 2)
	add_child(content)
	content.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	content.offset_left = 11
	content.offset_top = 6
	content.offset_right = -10
	content.offset_bottom = -6

	_header = HBoxContainer.new()
	_header.add_theme_constant_override("separation", 7)
	content.add_child(_header)
	_header.add_child(SiderionIdentityTheme.image(HAIR_ICON, Vector2(32, 28)))
	var titles: VBoxContainer = VBoxContainer.new()
	titles.add_theme_constant_override("separation", -3)
	titles.size_flags_horizontal = SIZE_EXPAND_FILL
	_header.add_child(titles)
	var topline: HBoxContainer = HBoxContainer.new()
	titles.add_child(topline)
	var heading: Label = SiderionIdentityTheme.label("Cabelo", 20, SiderionIdentityTheme.BOLD)
	heading.size_flags_horizontal = SIZE_EXPAND_FILL
	topline.add_child(heading)
	_original = _button("Original", "Cabelo original", 12)
	_original.size_flags_vertical = SIZE_SHRINK_CENTER
	_original.pressed.connect(_choose.bind(SiderionHairCatalog.ORIGINAL))
	topline.add_child(_original)
	var subtitle: Label = SiderionIdentityTheme.label("Escolha o penteado do seu personagem.", 11, SiderionIdentityTheme.ITALIC)
	subtitle.clip_text = true
	titles.add_child(subtitle)

	_scroll = ScrollContainer.new()
	_scroll.name = "Catalog"
	_scroll.custom_minimum_size.y = SCROLL_ROW * 4.0 - 3.0
	_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	_scroll.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_SHOW_ALWAYS
	_scroll.follow_focus = true
	_scroll.size_flags_vertical = SIZE_SHRINK_BEGIN
	content.add_child(_scroll)
	var bar: VScrollBar = _scroll.get_v_scroll_bar()
	bar.custom_minimum_size.x = 7
	bar.add_theme_stylebox_override("scroll", SiderionIdentityTheme.box(Color("#30261e"), Color("#9c7947"), 4, 0))
	for state: StringName in [&"grabber", &"grabber_highlight", &"grabber_pressed"]:
		bar.add_theme_stylebox_override(state, SiderionIdentityTheme.box(Color("#ba8756"), GOLD, 4, 0))
	_grid = GridContainer.new()
	_grid.name = "HairGrid"
	_grid.columns = 3
	_grid.size_flags_horizontal = SIZE_EXPAND_FILL
	_grid.add_theme_constant_override("h_separation", 5)
	_grid.add_theme_constant_override("v_separation", 3)
	_scroll.add_child(_grid)

	var rule: HSeparator = HSeparator.new()
	rule.add_theme_stylebox_override("separator", SiderionIdentityTheme.box(GOLD, GOLD, 0, 0))
	content.add_child(rule)
	var section: HBoxContainer = HBoxContainer.new()
	content.add_child(section)
	var section_title: Label = SiderionIdentityTheme.label("Cor do Cabelo", 15, SiderionIdentityTheme.ITALIC)
	section_title.size_flags_horizontal = SIZE_EXPAND_FILL
	section.add_child(section_title)
	_status = SiderionIdentityTheme.label("", 11, SiderionIdentityTheme.ITALIC, GOLD)
	section.add_child(_status)

	var controls: HBoxContainer = HBoxContainer.new()
	controls.add_theme_constant_override("separation", 5)
	content.add_child(controls)
	var swatch_frame: Panel = Panel.new()
	swatch_frame.add_theme_stylebox_override("panel", SiderionIdentityTheme.box(Color("#0f0e0e"), GOLD, 5, 2))
	swatch_frame.custom_minimum_size.x = 33.0
	controls.add_child(swatch_frame)
	_swatch = ColorRect.new()
	_swatch.mouse_filter = MOUSE_FILTER_IGNORE
	swatch_frame.add_child(_swatch)
	_swatch.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_swatch.offset_left = 2
	_swatch.offset_top = 2
	_swatch.offset_bottom = -2
	_swatch.offset_right = -2
	var sliders: VBoxContainer = VBoxContainer.new()
	sliders.size_flags_horizontal = SIZE_EXPAND_FILL
	sliders.add_theme_constant_override("separation", 0)
	controls.add_child(sliders)
	var names: PackedStringArray = ["Tonalidade", "Saturação", "Luminosidade"]
	for channel: int in range(3):
		var slider: SiderionHairSlider = SiderionHairSlider.new()
		slider.name = names[channel]
		slider.accessibility_name = names[channel]
		slider.tooltip_text = names[channel]
		slider.channel = channel as SiderionHairSlider.Channel
		slider.value_changed.connect(_set_hsv.bind(channel))
		sliders.add_child(slider)
		_sliders.append(slider)
		_targets.append(slider)
	var rgb: VBoxContainer = VBoxContainer.new()
	rgb.add_theme_constant_override("separation", 0)
	controls.add_child(rgb)
	var channels: PackedStringArray = ["R", "G", "B"]
	for index: int in range(3):
		var row: HBoxContainer = HBoxContainer.new()
		row.add_theme_constant_override("separation", 3)
		rgb.add_child(row)
		row.add_child(SiderionIdentityTheme.label(channels[index], 11, SiderionIdentityTheme.BOOK, GOLD))
		row.add_child(_make_field(channels[index], index))
	section.add_child(_make_field("Hex", 3))

	_ready_button = _button("✓   Pronto", "Confirmar penteado e cor", 18)
	_ready_button.name = "ConfirmHair"
	_ready_button.custom_minimum_size.y = 28
	_ready_style = SiderionIdentityTheme.box(DARK, Color.WHITE, 11, 1)
	for state: StringName in [&"normal", &"hover", &"pressed"]:
		_ready_button.add_theme_stylebox_override(state, _ready_style)
	_ready_button.pressed.connect(_confirm)
	content.add_child(_ready_button)


func _make_field(node_name: String, index: int) -> LineEdit:
	var field: LineEdit = LineEdit.new()
	field.name = node_name
	field.alignment = HORIZONTAL_ALIGNMENT_CENTER
	field.max_length = 7 if index == 3 else 3
	field.custom_minimum_size.x = 58
	field.add_theme_font_size_override("font_size", 11)
	field.add_theme_stylebox_override("normal", SiderionIdentityTheme.box(Color("#070a10"), GOLD, 4, 1))
	field.add_theme_stylebox_override("focus", SiderionIdentityTheme.box(Color.TRANSPARENT, Color.WHITE, 4, 1))
	field.add_theme_constant_override("minimum_character_width", 4)
	field.virtual_keyboard_type = LineEdit.KEYBOARD_TYPE_NUMBER if index < 3 else LineEdit.KEYBOARD_TYPE_DEFAULT
	field.accessibility_name = "Código hexadecimal" if index == 3 else "Canal " + node_name
	field.text_changed.connect(_type_color.bind(index))
	field.text_submitted.connect(_commit_field.bind(field))
	field.focus_exited.connect(_sync_color_fields)
	_fields.append(field)
	_targets.append(field)
	return field


func _button(caption: String, description: String, points: int) -> Button:
	var action: Button = Button.new()
	action.text = caption
	action.accessibility_name = description
	action.add_theme_font_override("font", SiderionIdentityTheme.BOLD)
	action.add_theme_font_size_override("font_size", points)
	action.add_theme_stylebox_override("normal", SiderionIdentityTheme.box(Color("#0c0c10"), Color("#967d60"), 7, 2))
	_targets.append(action)
	return action


func _build_catalog() -> void:
	_stop_scroll()
	for child: Node in _grid.get_children():
		_grid.remove_child(child)
		child.queue_free()
	_tiles.clear()
	_scroll.scroll_vertical = 0
	var path: String = "%s/%s_catalog.webp" % [SiderionHairCatalog.ART, _model]
	_catalog_atlas = ResourceLoader.load(path, "Texture2D", ResourceLoader.CACHE_MODE_IGNORE) as Texture2D
	for item: SiderionHairDefinition in SiderionHairCatalog.choices(_model):
		var tile: Button = Button.new()
		tile.name = String(item.id)
		tile.custom_minimum_size.y = SCROLL_ROW - 3.0
		tile.size_flags_horizontal = SIZE_EXPAND_FILL
		tile.tooltip_text = item.title if item.is_available() else "%s · indisponível" % item.title
		tile.accessibility_name = tile.tooltip_text
		tile.disabled = not item.is_available()
		tile.add_theme_stylebox_override("disabled", SiderionIdentityTheme.box(Color("#101116"), Color("#66574b"), 7, 2))
		tile.pressed.connect(_choose.bind(item.id))
		_grid.add_child(tile)
		_tiles[item.id] = tile

		var asset: AtlasTexture = AtlasTexture.new()
		asset.atlas = _catalog_atlas
		asset.region = item.thumbnail_region
		asset.filter_clip = true
		var image: TextureRect = SiderionIdentityTheme.image(asset, Vector2.ZERO)
		tile.add_child(image)
		image.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		image.offset_top = 2.0
		image.offset_bottom = -2.0
		image.modulate.a = 0.66 if tile.disabled else 1.0
		var label: Label = SiderionIdentityTheme.label(String(item.id).get_slice("_", 1), 9, SiderionIdentityTheme.BOOK, GOLD)
		tile.add_child(label)
		label.position = Vector2(4, 2)
		if tile.disabled:
			var mark: Label = SiderionIdentityTheme.label("×", 12, SiderionIdentityTheme.BOOK, Color("#dcc5ac"))
			tile.add_child(mark)
			mark.anchor_left = 1.0
			mark.offset_left = -12.0


func _choose(style_id: StringName) -> void:
	var entry: SiderionHairDefinition = SiderionHairCatalog.resolve(_model, style_id)
	if entry.id != style_id or _selected == style_id:
		return
	_selected = style_id
	_edited = true
	_save()
	_update_choices()
	_update_status()
	if not _reduced_motion and _tiles.has(style_id):
		var highlight: StyleBoxFlat = _tiles[style_id].get_theme_stylebox("normal") as StyleBoxFlat
		_animate_highlight(highlight)


func _animate_highlight(highlight: StyleBoxFlat) -> void:
	if _selection_tween != null:
		_selection_tween.kill()
	_selection_tween = create_tween().set_trans(Tween.TRANS_SINE)
	_selection_tween.tween_property(highlight, "border_color", GOLD, 0.18).from(Color("#9d7950"))


func _set_hsv(amount: float, channel: int) -> void:
	_color.set_hsv(channel, amount)


func _type_color(text: String, index: int) -> void:
	if index == 3:
		_color.set_hex(text)
	else:
		_color.set_channel(index, text)


func _commit_field(_text: String, field: LineEdit) -> void:
	field.release_focus()


func _on_color(_tint: Color) -> void:
	if _selected == &"male_50":
		return
	_edited = true
	_save()
	_sync_color_fields(true)
	_update_status()


func _save() -> void:
	draft.update_hair(_model, _selected, _color.color, _edited)
	preview_changed.emit()


func _confirm() -> void:
	_save()
	if draft.confirm_hair(_model):
		_update_status()
		selection_confirmed.emit()


func _update_status() -> void:
	if bool(draft.hair_choice(_model)[&"confirmed"]):
		_status.text = "Confirmado"
	elif _selected == &"male_50":
		_status.text = "Sem cabelo"
	else:
		_status.text = "× Indisponível"
	for slider: SiderionHairSlider in _sliders:
		slider.editable = _selected != &"male_50"
	for field: LineEdit in _fields:
		field.editable = _selected != &"male_50"


func _update_choices() -> void:
	for id: StringName in _tiles:
		var tile: Button = _tiles[id]
		if tile.disabled:
			continue
		var selected: bool = id == _selected
		var style: StyleBoxFlat = SiderionIdentityTheme.box(
			Color("#21180f") if selected else Color("#0d0d11"), GOLD if selected else Color("#88715b"), 7, 2)
		if selected:
			style.shadow_size = 3
			style.shadow_color = Color("#b56d333f")
		tile.add_theme_stylebox_override("normal", style)
	_original.add_theme_stylebox_override("normal", SiderionIdentityTheme.box(
		Color("#251b12") if _selected == SiderionHairCatalog.ORIGINAL else Color("#101117"), GOLD, 7, 3))


func _sync_color_fields(keep_focus: bool = false) -> void:
	var values: PackedStringArray = [str(_color.color.r8), str(_color.color.g8), str(_color.color.b8),
		"#" + _color.color.to_html(false).to_upper()]
	for index: int in range(_fields.size()):
		if not keep_focus or not _fields[index].has_focus():
			_fields[index].text = values[index]
	_swatch.color = _color.color
	_sliders[0].set_value_no_signal(_color.hue)
	_sliders[1].set_value_no_signal(_color.saturation)
	_sliders[2].set_value_no_signal(_color.value)
	for slider: SiderionHairSlider in _sliders:
		slider.update_gradient(_color.hue, _color.saturation)


func keyboard_visible(active: bool) -> void:
	_header.visible = not active
	_scroll.visible = not active


func has_keyboard_focus() -> bool:
	return _fields.has(get_viewport().gui_get_focus_owner())


func dismiss_keyboard() -> bool:
	if not has_keyboard_focus():
		return false
	get_viewport().gui_release_focus()
	return true


func _input(event: InputEvent) -> void:
	if not is_visible_in_tree():
		return
	if event is InputEventScreenTouch:
		if event.pressed and _finger == -1 and get_global_rect().has_point(event.position):
			_start_touch(event.index, event.position)
		elif not event.pressed and event.index == _finger:
			_end_touch(event.position, event.canceled)
		else:
			return
	elif event is InputEventScreenDrag and event.index == _finger:
		_move_touch(event.position)
	else:
		return
	get_viewport().set_input_as_handled()


func _start_touch(index: int, point: Vector2) -> void:
	_stop_scroll()
	_finger = index
	_origin = point
	_last = point
	_last_ms = Time.get_ticks_msec()
	_scroll_gesture = _scroll.get_global_rect().has_point(point)
	_scroll_drag = false
	_touch_moved = false
	_touch_target = null
	if _scroll_gesture:
		for tile: Button in _tiles.values():
			if tile.get_global_rect().has_point(point):
				_touch_target = tile
				return
	for target: Control in _targets:
		if target.get_global_rect().has_point(point):
			_touch_target = target
			if target is SiderionHairSlider:
				_move_slider(target, point)
			return


func _move_touch(point: Vector2) -> void:
	_touch_moved = _touch_moved or _origin.distance_to(point) >= TOUCH_SLOP
	if _touch_target is SiderionHairSlider:
		_move_slider(_touch_target, point)
	if _scroll_gesture and absf(point.y - _origin.y) >= TOUCH_SLOP:
		_scroll_drag = true
	if _scroll_drag:
		var now: int = Time.get_ticks_msec()
		var travel: float = _last.y - point.y
		_scroll_to(_offset + travel)
		_speed = lerpf(_speed, clampf(travel * 1000.0 / maxf(6.0, float(now - _last_ms)), -720, 720), 0.6)
		_last_ms = now
	_last = point


func _end_touch(point: Vector2, canceled: bool) -> void:
	_finger = -1
	if not canceled and _scroll_drag and not _reduced_motion and Time.get_ticks_msec() - _last_ms < 100:
		set_process(absf(_speed) > 10.0)
	elif not canceled and not _touch_moved and _origin.distance_to(point) < TOUCH_SLOP \
		and _touch_target != null and _touch_target.get_global_rect().has_point(point):
		if _touch_target is Button and not _touch_target.disabled:
			_touch_target.pressed.emit()
		elif _touch_target is LineEdit and _touch_target.editable:
			_touch_target.edit()
	_touch_target = null


func _move_slider(slider: SiderionHairSlider, point: Vector2) -> void:
	if slider.editable:
		var bounds: Rect2 = slider.get_global_rect()
		slider.ratio = clampf((point.x - bounds.position.x - 7.0) / (bounds.size.x - 14.0), 0.0, 1.0)


func _process(delta: float) -> void:
	_scroll_to(_offset + _speed * delta)
	_speed *= exp(-7.5 * delta)
	if absf(_speed) < 10.0:
		_stop_scroll()


func _scroll_to(requested: float) -> void:
	var bar: VScrollBar = _scroll.get_v_scroll_bar()
	_offset = clampf(requested, 0.0, maxf(0.0, bar.max_value - bar.page))
	_scroll.scroll_vertical = roundi(_offset)


func _stop_scroll() -> void:
	set_process(false)
	_speed = 0.0
	_offset = _scroll.scroll_vertical


func _notification(what: int) -> void:
	if _scroll != null and (what == NOTIFICATION_APPLICATION_FOCUS_OUT or what == NOTIFICATION_VISIBILITY_CHANGED):
		_finger = -1
		_touch_target = null
		_stop_scroll()
