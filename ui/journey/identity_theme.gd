class_name SiderionIdentityTheme
extends RefCounted

const BOOK: Font = preload("res://art/settings/Title.ttf")
const ITALIC: Font = preload("res://art/play/Copy-Italic.ttf")
const BOLD: Font = preload("res://art/menu/Navigation-BoldItalic.ttf")
const IVORY: Color = Color("#f3ebdd")
const GOLD: Color = Color("#e3bf8e")
const FAINT: Color = Color("#aeb9c4")
const RULE: Color = Color("#8d897474")


static func box(fill: Color, border: Color, radius: int = 9, inset: float = 11.0) -> StyleBoxFlat:
	var style: StyleBoxFlat = StyleBoxFlat.new()
	style.bg_color = fill
	style.border_color = border
	style.set_border_width_all(1)
	style.set_corner_radius_all(radius)
	for side: int in [SIDE_LEFT, SIDE_TOP, SIDE_RIGHT, SIDE_BOTTOM]:
		style.set_content_margin(side, inset)
	return style


static func build() -> Theme:
	var theme: Theme = Theme.new()
	theme.default_font = BOOK
	theme.default_font_size = 17
	for category: StringName in [&"LineEdit", &"Button"]:
		theme.set_color(&"font_color", category, IVORY)
		theme.set_color(&"font_hover_color", category, IVORY)
		theme.set_color(&"font_disabled_color", category, Color("#a9aeb5"))
		theme.set_stylebox(&"normal", category, box(Color("#050b1390"), RULE, 7, 7))
		theme.set_stylebox(&"focus", category, box(Color.TRANSPARENT, GOLD, 7, 7))
	theme.set_stylebox(&"hover", &"Button", box(Color("#263447be"), Color("#e2bc83b9"), 7, 7))
	theme.set_stylebox(&"pressed", &"Button", box(Color("#7b5933c2"), GOLD, 7, 7))
	theme.set_stylebox(&"disabled", &"Button", box(Color("#070c13a5"), Color("#656b7499"), 7, 7))
	theme.set_color(&"font_placeholder_color", &"LineEdit", FAINT)
	theme.set_color(&"caret_color", &"LineEdit", GOLD)
	theme.set_color(&"selection_color", &"LineEdit", Color("#866942"))
	theme.set_color(&"font_color", &"Label", IVORY)
	return theme


static func label(caption: String, height: int, font: Font = BOOK, tint: Color = IVORY) -> Label:
	var node: Label = Label.new()
	node.text = caption
	node.add_theme_font_override("font", font)
	node.add_theme_font_size_override("font_size", height)
	node.add_theme_color_override("font_color", tint)
	node.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return node


static func image(asset: Texture2D, min_size: Vector2) -> TextureRect:
	var node: TextureRect = TextureRect.new()
	node.texture = asset
	node.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	node.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	node.custom_minimum_size = min_size
	node.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return node
