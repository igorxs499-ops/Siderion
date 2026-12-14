class_name FlightPortrait
extends Control

const T = preload("res://ui/journey/identity_theme.gd")

static func create(profile: Dictionary, full := false) -> Control:
	var frame := Control.new()
	frame.mouse_filter = MOUSE_FILTER_IGNORE
	frame.clip_contents = true
	frame.custom_minimum_size = Vector2(127,156) if not full else Vector2(155,284)
	var rear := T.image(null,Vector2.ZERO)
	var body := T.image(null,Vector2.ZERO)
	var front := T.image(null,Vector2.ZERO)
	for layer: TextureRect in [rear,body,front]:
		frame.add_child(layer)
		layer.texture_filter = TEXTURE_FILTER_NEAREST
	body.size = SiderionCharacterModelDefinition.SIZE * (0.4 if full else 0.91)
	body.position = Vector2((frame.custom_minimum_size.x - body.size.x)*0.5,0)
	if not full:
		body.position.y = -52.0 if profile.model == &"female" else -6.0
	var renderer := SiderionHairRenderer.new(body,rear,front)
	renderer.configure(profile.model,profile.hair.style_id,profile.hair.rgb,profile.hair.edited)
	renderer.show_direction(SiderionCharacterModelDefinition.new(profile.model).frames[0],0)
	return frame

static func confirmation(profile: Dictionary, mode: String) -> PanelContainer:
	var panel := PanelContainer.new()
	panel.name = "Confirmation"
	panel.add_theme_stylebox_override("panel",T.box(Color("#040910ef"),T.GOLD,16,16))
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation",24)
	panel.add_child(row)
	row.add_child(create(profile,true))
	var content := VBoxContainer.new()
	content.size_flags_horizontal = SIZE_EXPAND_FILL
	row.add_child(content)
	content.add_child(T.label("AGÊNCIA ESPACIAL INTERNACIONAL",18,T.BOOK,T.GOLD))
	content.add_child(HSeparator.new())
	var details := HBoxContainer.new()
	details.add_theme_constant_override("separation",18)
	content.add_child(details)
	details.add_child(create(profile))
	var info := VBoxContainer.new()
	info.size_flags_horizontal = SIZE_EXPAND_FILL
	details.add_child(info)
	for line: String in [profile.name,profile.country + "   ·   " + profile.gender, "Dificuldade   /   " + profile.difficulty,mode]:
		var label := T.label(line,19 if line == profile.name else 16,T.BOLD if line == profile.name else T.BOOK)
		label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		info.add_child(label)
	content.add_child(HSeparator.new())
	var hint := T.label("Terra   /   Centro espacial     •     Apresente-se a Lia e conquiste sua primeira vaga em órbita." if mode == "O Legado" else "Órbita terrestre   /   Expedição independente com acesso direto ao mapa estelar.",16,T.ITALIC,T.GOLD)
	hint.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	content.add_child(hint)
	content.add_child(T.label("A confirmação cria uma nova jornada neste dispositivo.",14,T.BOOK,T.FAINT))
	return panel
