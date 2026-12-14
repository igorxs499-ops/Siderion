class_name SiderionIdentityStep
extends Control

signal validity_changed(valid: bool)
signal selection_changed

const SYMBOLS: Texture2D = preload("res://art/identity/form_symbols.svg")
const FLAGS: Texture2D = preload("res://art/identity/flags.png")
const AGENCY: Texture2D = preload("res://art/identity/agency.svg")
const PORTRAIT: Texture2D = preload("res://art/identity/portrait.svg")
const BARCODE: Texture2D = preload("res://art/identity/barcode.svg")
const NO_TOUCH: int = -1
const DASH: String = "—"
const FOLD: Dictionary[String, String] = {
	"á":"a", "à":"a", "â":"a", "ã":"a", "ä":"a", "é":"e", "ê":"e", "è":"e", "ë":"e",
	"í":"i", "ì":"i", "î":"i", "ï":"i", "ó":"o", "ô":"o", "õ":"o", "ò":"o", "ö":"o",
	"ú":"u", "ù":"u", "û":"u", "ü":"u", "ç":"c", "ñ":"n",
}

var draft: SiderionJourneyDraft
var _form: ScrollContainer
var _document: PanelContainer
var _document_column: VBoxContainer
var _names: Array[LineEdit] = []
var _visited_names: Array[bool] = [false, false]
var _counts: Array[Label] = []
var _values: Array[Label] = []
var _country: Button
var _gender: Button
var _error: Label
var _popup: PanelContainer
var _results: ScrollContainer
var _list: VBoxContainer
var _search: LineEdit
var _empty: Label
var _options: Array[Button] = []
var _popup_is_country: bool = true
var _touch: int = NO_TOUCH
var _start: Vector2
var _last: Vector2
var _last_drag: int
var _dragging: bool
var _velocity: float
var _inertia: float
var _document_tween: Tween
var _keyboard_visible: bool
var _country_focus: int = -1

@onready var _settings: SiderionSettings = get_node("/root/SettingsManager")


func _ready() -> void:
	if draft == null:
		draft = SiderionJourneyDraft.new()
	_build_panels()
	_build_popup()
	resized.connect(_place_popup)
	_refresh(false)


func _build_panels() -> void:
	var columns: HBoxContainer = HBoxContainer.new()
	add_child(columns)
	columns.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	columns.add_theme_constant_override("separation", 12)
	columns.mouse_filter = MOUSE_FILTER_IGNORE

	var form_panel: PanelContainer = PanelContainer.new()
	form_panel.size_flags_horizontal = SIZE_EXPAND_FILL
	form_panel.size_flags_stretch_ratio = 1.29
	form_panel.add_theme_stylebox_override("panel", SiderionIdentityTheme.box(Color("#080a0de8"), Color("#a88b6bc5"), 14, 14))
	columns.add_child(form_panel)
	_form = ScrollContainer.new()
	_form.name = "Form"
	_form.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	_form.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_SHOW_NEVER
	_form.follow_focus = true
	form_panel.add_child(_form)
	var form_content: VBoxContainer = VBoxContainer.new()
	form_content.size_flags_horizontal = SIZE_EXPAND_FILL
	form_content.add_theme_constant_override("separation", 2)
	_form.add_child(form_content)
	var header: HBoxContainer = HBoxContainer.new()
	header.add_theme_constant_override("separation", 16)
	form_content.add_child(header)
	header.add_child(_symbol(0, Vector2(49, 55)))
	var introduction: VBoxContainer = VBoxContainer.new()
	introduction.alignment = BoxContainer.ALIGNMENT_CENTER
	introduction.add_theme_constant_override("separation", 2)
	introduction.size_flags_horizontal = SIZE_EXPAND_FILL
	header.add_child(introduction)
	introduction.add_child(SiderionIdentityTheme.label("Identidade do Astronauta", 23, SiderionIdentityTheme.BOLD))
	introduction.add_child(SiderionIdentityTheme.label("Defina as informações iniciais da sua jornada.", 16, SiderionIdentityTheme.ITALIC, SiderionIdentityTheme.IVORY))
	var rule: HSeparator = HSeparator.new()
	rule.add_theme_constant_override("separation", 15)
	form_content.add_child(rule)
	_make_name(form_content, "Nome", "Digite o nome...", draft.given_name)
	_make_name(form_content, "Sobrenome", "Digite o sobrenome...", draft.surname)
	_country = _make_selector(form_content, "Nacionalidade", 3)
	_country.name = "Nationality"
	if draft.country_index >= 0:
		_country.icon = _flag(draft.country_index)
	_country.pressed.connect(_open_selector.bind(true))
	_gender = _make_selector(form_content, "Gênero", 4)
	_gender.name = "Gender"
	_gender.pressed.connect(_open_selector.bind(false))
	_error = SiderionIdentityTheme.label("", 13, SiderionIdentityTheme.BOOK, Color("#ffd0bd"))
	_error.clip_text = true
	_error.custom_minimum_size.y = 14
	form_content.add_child(_error)
	_build_document(columns)


func _symbol(index: int, minimum: Vector2) -> TextureRect:
	var icon: AtlasTexture = AtlasTexture.new()
	icon.atlas = SYMBOLS
	icon.region = Rect2(index * 44, 0, 44, 44)
	return SiderionIdentityTheme.image(icon, minimum)


func _field_row(parent: VBoxContainer, field: String, symbol: int) -> HBoxContainer:
	var panel: PanelContainer = PanelContainer.new()
	panel.custom_minimum_size.y = 52.0
	panel.add_theme_stylebox_override("panel", SiderionIdentityTheme.box(
		Color("#04060875"), Color("#58514b73"), 10, 6))
	parent.add_child(panel)
	var row: HBoxContainer = HBoxContainer.new()
	row.add_theme_constant_override("separation", 9)
	panel.add_child(row)
	row.add_child(_symbol(symbol, Vector2(35, 37)))
	var caption: Label = SiderionIdentityTheme.label(field, 16)
	caption.custom_minimum_size.x = 88.0
	row.add_child(caption)
	return row


func _make_name(parent: VBoxContainer, field: String, placeholder: String, existing: String) -> void:
	var index: int = _names.size()
	var row: HBoxContainer = _field_row(parent, field, index + 1)
	var wrap: Control = Control.new()
	wrap.mouse_filter = MOUSE_FILTER_IGNORE
	wrap.size_flags_horizontal = SIZE_EXPAND_FILL
	row.add_child(wrap)

	var edit: LineEdit = LineEdit.new()
	edit.name = field
	edit.accessibility_name = field
	edit.placeholder_text = placeholder
	edit.max_length = SiderionJourneyDraft.NAME_LIMIT
	edit.text = existing
	edit.add_theme_font_override("font", SiderionIdentityTheme.ITALIC)
	edit.add_theme_font_size_override("font_size", 17)
	wrap.add_child(edit)
	edit.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var count: Label = SiderionIdentityTheme.label("", 13, SiderionIdentityTheme.ITALIC, SiderionIdentityTheme.FAINT)
	wrap.add_child(count)
	count.anchor_left = 1.0
	count.anchor_right = 1.0
	count.anchor_bottom = 1.0
	count.offset_left = -46.0
	count.offset_right = -9.0
	count.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	count.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_names.append(edit)
	_counts.append(count)
	edit.text_changed.connect(_name_changed.bind(index))
	edit.focus_exited.connect(_normalize_name.bind(index))
	edit.focus_entered.connect(_show_focused_field.bind(edit))
	edit.text_submitted.connect(_submit_field.bind(edit))


func _make_selector(parent: VBoxContainer, field: String, symbol: int) -> Button:
	var row: HBoxContainer = _field_row(parent, field, symbol)
	var wrap: Control = Control.new()
	wrap.mouse_filter = MOUSE_FILTER_IGNORE
	wrap.size_flags_horizontal = SIZE_EXPAND_FILL
	row.add_child(wrap)
	var choice: Button = Button.new()
	choice.accessibility_name = field
	choice.alignment = HORIZONTAL_ALIGNMENT_LEFT
	choice.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	wrap.add_child(choice)
	choice.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var arrow: Label = SiderionIdentityTheme.label("⌄", 24, SiderionIdentityTheme.BOOK, SiderionIdentityTheme.GOLD)
	wrap.add_child(arrow)
	arrow.anchor_left = 1.0
	arrow.anchor_right = 1.0
	arrow.anchor_bottom = 1.0
	arrow.offset_left = -34.0
	arrow.offset_right = -11.0
	arrow.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	arrow.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	return choice


func _build_document(columns: HBoxContainer) -> void:
	_document_column = VBoxContainer.new()
	var column: VBoxContainer = _document_column
	column.add_theme_constant_override("separation", 0)
	column.size_flags_horizontal = SIZE_EXPAND_FILL
	columns.add_child(column)
	var inset: Control = Control.new()
	inset.custom_minimum_size.y = 6.0
	column.add_child(inset)
	var outer: PanelContainer = PanelContainer.new()
	outer.add_theme_stylebox_override("panel", SiderionIdentityTheme.box(Color("#03070bd7"), Color("#6a675db0"), 17, 9))
	column.add_child(outer)
	_document = PanelContainer.new()
	_document.name = "CandidateCard"
	_document.add_theme_stylebox_override("panel", SiderionIdentityTheme.box(Color("#0a0e14e0"), Color("#b09979ca"), 11, 13))
	outer.add_child(_document)
	var card: VBoxContainer = VBoxContainer.new()
	card.add_theme_constant_override("separation", 6)
	_document.add_child(card)

	var header: HBoxContainer = HBoxContainer.new()
	header.add_theme_constant_override("separation", 10)
	card.add_child(header)
	header.add_child(SiderionIdentityTheme.image(AGENCY, Vector2(55, 49)))
	var heading: VBoxContainer = VBoxContainer.new()
	heading.size_flags_horizontal = SIZE_EXPAND_FILL
	heading.alignment = BoxContainer.ALIGNMENT_CENTER
	heading.add_theme_constant_override("separation", 3)
	header.add_child(heading)
	var agency_title: Label = SiderionIdentityTheme.label("AGÊNCIA ESPACIAL INTERNACIONAL", 12, SiderionIdentityTheme.BOOK, SiderionIdentityTheme.IVORY)
	agency_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	agency_title.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	heading.add_child(agency_title)
	heading.add_child(HSeparator.new())
	var register: Label = SiderionIdentityTheme.label("REGISTRO DE CANDIDATO", 12, SiderionIdentityTheme.BOOK, SiderionIdentityTheme.IVORY)
	register.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	heading.add_child(register)
	card.add_child(HSeparator.new())

	var details: HBoxContainer = HBoxContainer.new()
	details.add_theme_constant_override("separation", 16)
	card.add_child(details)
	var photo: PanelContainer = PanelContainer.new()
	photo.size_flags_vertical = SIZE_SHRINK_BEGIN
	photo.add_theme_stylebox_override("panel", SiderionIdentityTheme.box(Color("#10141a"), Color("#be966ecd"), 8, 1))
	details.add_child(photo)
	_portrait = photo
	photo.add_child(SiderionIdentityTheme.image(PORTRAIT, Vector2(127, 156)))

	var entries: VBoxContainer = VBoxContainer.new()
	entries.size_flags_horizontal = SIZE_EXPAND_FILL
	entries.add_theme_constant_override("separation", 5)
	entries.alignment = BoxContainer.ALIGNMENT_CENTER
	details.add_child(entries)
	for title: String in ["NOME", "NACIONALIDADE", "GÊNERO"]:
		var entry: VBoxContainer = VBoxContainer.new()
		entry.add_theme_constant_override("separation", 2)
		entry.add_child(SiderionIdentityTheme.label(title, 12, SiderionIdentityTheme.BOOK, SiderionIdentityTheme.IVORY))
		var value: Label = SiderionIdentityTheme.label(DASH, 17, SiderionIdentityTheme.BOOK)
		value.name = "Value"
		value.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		entry.add_child(value)
		entry.add_child(HSeparator.new())
		entries.add_child(entry)
		_values.append(value)
	var barcode: TextureRect = SiderionIdentityTheme.image(BARCODE, Vector2(122, 15))
	barcode.size_flags_horizontal = SIZE_SHRINK_END
	barcode.modulate.a = 0.65
	entries.add_child(barcode)


func _build_popup() -> void:
	_popup = PanelContainer.new()
	_popup.name = "Selector"
	_popup.z_index = 6
	_popup.hide()
	_popup.add_theme_stylebox_override("panel", SiderionIdentityTheme.box(Color("#101b28fa"), SiderionIdentityTheme.GOLD, 11, 9))
	add_child(_popup)
	var body: VBoxContainer = VBoxContainer.new()
	body.add_theme_constant_override("separation", 5)
	_popup.add_child(body)
	_search = LineEdit.new()
	_search.name = "Search"
	_search.accessibility_name = "Pesquisar país"
	_search.placeholder_text = "Pesquisar país..."
	_search.custom_minimum_size.y = 38
	_search.text_changed.connect(_filter_options)
	_search.text_submitted.connect(_select_search_result)
	body.add_child(_search)
	_results = ScrollContainer.new()
	_results.name = "Options"
	_results.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	_results.size_flags_vertical = SIZE_EXPAND_FILL
	_results.follow_focus = true
	body.add_child(_results)
	_list = VBoxContainer.new()
	_list.size_flags_horizontal = SIZE_EXPAND_FILL
	_list.add_theme_constant_override("separation", 2)
	_results.add_child(_list)
	_empty = SiderionIdentityTheme.label("Nenhum país encontrado.", 16, SiderionIdentityTheme.ITALIC, SiderionIdentityTheme.FAINT)
	body.add_child(_empty)


func _open_selector(countries: bool) -> void:
	_popup_is_country = countries
	var focused: Control = get_viewport().gui_get_focus_owner()
	if focused is LineEdit:
		focused.release_focus()
	for option: Button in _options:
		_list.remove_child(option)
		option.queue_free()
	_options.clear()
	_search.clear()
	_search.visible = countries
	_country_focus = draft.country_index if countries else draft.gender_index
	var items: int = SiderionCountryCatalog.COUNTRIES.size() if countries else SiderionJourneyDraft.GENDERS.size()
	for index: int in range(items):
		var option: Button = Button.new()
		option.custom_minimum_size.y = 40.0
		option.alignment = HORIZONTAL_ALIGNMENT_LEFT
		if countries:
			option.text = SiderionCountryCatalog.COUNTRIES[index][1]
			option.icon = _flag(index)
			option.add_theme_constant_override("h_separation", 10)
		else:
			option.text = SiderionJourneyDraft.GENDERS[index]
		if index == _country_focus:
			option.add_theme_color_override("font_color", SiderionIdentityTheme.GOLD)
			option.add_theme_stylebox_override("normal", SiderionIdentityTheme.box(Color("#403122d9"), SiderionIdentityTheme.GOLD, 7, 7))
		option.pressed.connect(_choose.bind(index))
		_options.append(option)
		_list.add_child(option)
	_empty.hide()
	_popup.show()
	_place_popup()
	if _country_focus >= 0:
		_results.ensure_control_visible.call_deferred(_options[_country_focus])
	else:
		_results.scroll_vertical = 0
	if _moving():
		create_tween().tween_property(_popup, "modulate:a", 1.0, 0.16).from(0.0)


func _place_popup() -> void:
	if not is_instance_valid(_popup) or not _popup.visible:
		return
	var width: float = minf(maxf(_form.size.x - 8.0, 225.0), size.x - 20.0)
	var height: float = minf(259.0 if _popup_is_country else 100.0, size.y - 12.0)
	var anchor: Button = _country if _popup_is_country else _gender
	var preferred: Vector2 = anchor.global_position - global_position
	_popup.size = Vector2(width, maxf(height, 72.0))
	_popup.position = Vector2(clampf(preferred.x, 0.0, size.x - width),
		clampf(preferred.y + anchor.size.y + 4.0, 3.0, maxf(3.0, size.y - _popup.size.y - 3.0)))


func _filter_options(raw: String) -> void:
	var query: String = ""
	for character: String in raw.to_lower().strip_edges():
		query += FOLD.get(character, character)
	var matches: int = 0
	for index: int in range(_options.size()):
		var item: Array = SiderionCountryCatalog.COUNTRIES[index]
		var option: Button = _options[index]
		option.visible = query.is_empty() or item[2].contains(query) or item[0].to_lower() == query
		matches += int(option.visible)
	_empty.visible = matches == 0
	_results.scroll_vertical = 0


func _select_search_result(_query: String) -> void:
	for index: int in range(_options.size()):
		if _options[index].visible:
			_choose(index)
			break


func _choose(index: int) -> void:
	if _popup_is_country:
		draft.country_index = index
		_country.icon = _flag(index)
	else:
		draft.gender_index = index
	draft.submitted_identity.clear()
	_close_popup()
	_refresh(true)
	selection_changed.emit()


func _flag(index: int) -> AtlasTexture:
	var texture: AtlasTexture = AtlasTexture.new()
	texture.atlas = FLAGS
	texture.region = Rect2((index % 16) * 32, floori(float(index) / 16.0) * 24, 32, 24)
	return texture


func dismiss_input() -> bool:
	if _popup.visible:
		_close_popup()
		return true
	var focused: Control = get_viewport().gui_get_focus_owner()
	if _keyboard_visible and focused is LineEdit and is_ancestor_of(focused):
		focused.release_focus()
		DisplayServer.virtual_keyboard_hide()
		return true
	return false


func _close_popup() -> void:
	if _search.has_focus():
		_search.release_focus()
		DisplayServer.virtual_keyboard_hide()
	_popup.hide()
	_inertia = 0.0


func _name_changed(value: String, index: int) -> void:
	var clean: String = draft.filter_name(value)
	var edit: LineEdit = _names[index]
	_visited_names[index] = true
	_error.text = "" if clean == value else "Use letras, espaços, hífens e apóstrofos."
	_error.add_theme_color_override("font_color", Color("#ffd0bd"))
	if clean != value:
		var caret: int = draft.filter_name(value.left(edit.caret_column)).length()
		edit.text = clean
		edit.caret_column = caret
	if index == 0:
		draft.given_name = clean
	else:
		draft.surname = clean
	draft.submitted_identity.clear()
	_refresh(true)


func _normalize_name(index: int) -> void:
	_visited_names[index] = true
	var edit: LineEdit = _names[index]
	var clean: String = draft.clean_name(edit.text)
	if clean != edit.text:
		edit.text = clean
		_name_changed(clean, index)
	else:
		_refresh(false)


func _show_focused_field(edit: LineEdit) -> void:
	_form.ensure_control_visible.call_deferred(edit)


func _submit_field(_value: String, edit: LineEdit) -> void:
	edit.release_focus()
	DisplayServer.virtual_keyboard_hide()


func keyboard_visibility_changed(visible_keyboard: bool) -> void:
	_keyboard_visible = visible_keyboard
	_document_column.visible = not visible_keyboard
	_place_popup.call_deferred()
	var focused: Control = get_viewport().gui_get_focus_owner()
	if focused is LineEdit and _form.is_ancestor_of(focused):
		_form.ensure_control_visible.call_deferred(focused)


func confirm() -> bool:
	var successful: bool = draft.submit()
	for index: int in range(_names.size()):
		_names[index].text = draft.given_name if index == 0 else draft.surname
	_error.text = "Identidade registrada." if successful else "Verifique os campos obrigatórios."
	_error.add_theme_color_override("font_color", SiderionIdentityTheme.GOLD if successful else Color("#ffd0bd"))
	_refresh(successful)
	return successful


var _portrait: PanelContainer

func refresh_draft() -> void:
	_refresh(false)


func _refresh(animate: bool) -> void:
	if _portrait and _portrait.get_child_count():
		var original := _portrait.get_child(0) as Control
		var complete := draft.confirmed_base_model == draft.base_model_id() and bool(draft.hair_choice(draft.base_model_id()).confirmed)
		original.visible = not complete
		if _portrait.get_child_count() > 1:
			_portrait.get_child(1).queue_free()
		if complete:
			_portrait.add_child(FlightPortrait.create(draft.flight_profile()))
	_country.text = draft.country_name() if draft.country_index >= 0 else "Selecione um país"
	_gender.text = draft.gender() if draft.gender_index >= 0 else "Selecione o gênero"
	for index: int in range(_names.size()):
		var field: LineEdit = _names[index]
		_counts[index].text = "%d/%d" % [field.text.length(), SiderionJourneyDraft.NAME_LIMIT]
		var invalid: bool = _visited_names[index] and not draft.valid_name(field.text)
		var normal: StyleBoxFlat = SiderionIdentityTheme.box(Color("#05080bd9"),
			Color("#c48174") if invalid else Color("#8b7e70b0"), 7, 7)
		normal.content_margin_right = 49.0
		field.add_theme_stylebox_override("normal", normal)

	var name: String = (draft.clean_name(draft.given_name) + " " + draft.clean_name(draft.surname)).strip_edges()
	_values[0].text = name if not name.is_empty() else DASH
	_values[1].text = draft.country_name() if draft.country_index >= 0 else DASH
	_values[2].text = draft.gender() if draft.gender_index >= 0 else DASH
	if animate and _moving():
		if _document_tween != null:
			_document_tween.kill()
		_document_tween = create_tween()
		_document_tween.tween_property(_document, "modulate:a", 1.0, 0.20).from(0.90)
	validity_changed.emit(draft.complete())


func _moving() -> bool:
	return not bool(_settings.read(&"reduce_motion"))


func _input(event: InputEvent) -> void:
	if not is_visible_in_tree():
		return
	if event is InputEventScreenTouch:
		if event.pressed and _touch == NO_TOUCH:
			_press_at(event)
		elif not event.pressed and event.index == _touch:
			_release_at(event)
	elif event is InputEventScreenDrag and event.index == _touch:
		_drag_at(event)
	elif event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT \
		and _popup.visible and not _popup.get_global_rect().has_point(event.position):
		_close_popup()


func _press_at(event: InputEventScreenTouch) -> void:
	var point: Vector2 = event.position
	if _popup.visible and not _popup.get_global_rect().has_point(point):
		_close_popup()
		get_viewport().set_input_as_handled()
		return
	if not _popup.visible and not _form.get_global_rect().has_point(point):
		return
	_touch = event.index
	_start = point
	_last = point
	_last_drag = Time.get_ticks_msec()
	_dragging = false
	_velocity = 0.0
	_inertia = 0.0
	get_viewport().set_input_as_handled()


func _drag_at(event: InputEventScreenDrag) -> void:
	var point: Vector2 = event.position
	if point.distance_to(_start) >= 9.0:
		_dragging = true
	if _dragging:
		var now: int = Time.get_ticks_msec()
		var change: float = _last.y - point.y
		var dt: float = maxf(float(now - _last_drag) / 1000.0, 0.012)
		_velocity = lerpf(_velocity, clampf(change / dt, -1100.0, 1100.0), 0.52)
		_scroll(change)
		_last_drag = now
	_last = point
	get_viewport().set_input_as_handled()


func _release_at(event: InputEventScreenTouch) -> void:
	_touch = NO_TOUCH
	if not event.canceled:
		if _dragging:
			if _moving() and Time.get_ticks_msec() - _last_drag < 100:
				_inertia = _velocity
		elif event.position.distance_to(_start) < 9.0:
			_tap(event.position)
	get_viewport().set_input_as_handled()


func _tap(point: Vector2) -> void:
	if _popup.visible:
		if _search.visible and _search.get_global_rect().has_point(point):
			_search.grab_focus()
			_search.edit()
		elif _results.get_global_rect().has_point(point):
			for option: Button in _options:
				if option.visible and option.get_global_rect().has_point(point):
					option.pressed.emit()
					break
		return
	for field: LineEdit in _names:
		if field.get_global_rect().has_point(point):
			field.grab_focus()
			field.edit()
			return
	for choice: Button in [_country, _gender]:
		if choice.get_global_rect().has_point(point):
			choice.pressed.emit()
			return


func _scroll(change: float) -> void:
	var frame: ScrollContainer = _results if _popup.visible else _form
	frame.scroll_vertical = roundi(frame.scroll_vertical + change)


func _process(delta: float) -> void:
	if absf(_inertia) >= 7.0:
		_scroll(_inertia * delta)
		_inertia *= exp(-delta * 7.5)


func _notification(what: int) -> void:
	if what == NOTIFICATION_APPLICATION_FOCUS_OUT:
		_touch = NO_TOUCH
		_inertia = 0.0
