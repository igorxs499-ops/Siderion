class_name FlightUI
extends Control

const T = preload("res://ui/journey/identity_theme.gd")
var column: VBoxContainer
var heading: Label
var scroll: ScrollContainer
var back: Callable

class Tap extends Button:
	var finger := -1
	var start: Vector2
	func _gui_input(event: InputEvent) -> void:
		if disabled or not event is InputEventScreenTouch:
			return
		if event.pressed and finger < 0:
			start = event.position
			finger = event.index
			self_modulate = Color("#ffe0ae")
		elif not event.pressed and finger == event.index:
			finger = -1
			self_modulate = Color.WHITE
			if not event.canceled and start.distance_to(event.position) < 14 and Rect2(Vector2.ZERO,size).has_point(event.position):
				pressed.emit()
	func _notification(what: int) -> void:
		if what in [NOTIFICATION_SCROLL_BEGIN, NOTIFICATION_VISIBILITY_CHANGED, NOTIFICATION_APPLICATION_FOCUS_OUT]:
			finger = -1
			self_modulate = Color.WHITE

static func action(title: String, call: Callable, gold := false) -> Button:
	var b := Tap.new()
	b.text = title
	b.custom_minimum_size = Vector2(0,45)
	b.add_theme_font_size_override("font_size",17)
	b.add_theme_stylebox_override("normal",T.box(Color("#30241de9") if gold else Color("#0b1726eb"),T.GOLD if gold else Color("#596777"),10,7))
	b.add_theme_color_override("font_color",T.GOLD if gold else T.IVORY)
	b.pressed.connect(call)
	b.focus_mode = FOCUS_NONE
	return b

func _ready() -> void:
	theme = T.build()
	set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	var shade := ColorRect.new()
	shade.color = Color("#00030ab5")
	add_child(shade)
	shade.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	var panel := PanelContainer.new()
	panel.add_theme_stylebox_override("panel",T.box(Color("#070e18f7"),T.GOLD,16,19))
	add_child(panel)
	panel.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	panel.anchor_left = 0.145
	panel.anchor_right = 0.855
	panel.offset_top = 32
	panel.offset_bottom = -32
	var layout := VBoxContainer.new()
	panel.add_child(layout)
	var header := HBoxContainer.new()
	layout.add_child(header)
	heading = T.label("",25,T.BOLD,T.GOLD)
	heading.size_flags_horizontal = SIZE_EXPAND_FILL
	heading.clip_text = true
	header.add_child(heading)
	header.add_child(action("  ‹   Voltar  ",go_back))
	layout.add_child(HSeparator.new())
	scroll = ScrollContainer.new()
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	scroll.size_flags_vertical = SIZE_EXPAND_FILL
	layout.add_child(scroll)
	column = VBoxContainer.new()
	column.add_theme_constant_override("separation",8)
	column.size_flags_horizontal = SIZE_EXPAND_FILL
	scroll.add_child(column)

func page(title: String, callback: Callable) -> void:
	back = callback
	heading.text = title
	for child: Node in column.get_children():
		column.remove_child(child)
		child.queue_free()
	scroll.scroll_vertical = 0
	show()

func line(message: String, gold := false) -> Label:
	var l := T.label(message,18,T.ITALIC if gold else T.BOOK,T.GOLD if gold else T.IVORY)
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	column.add_child(l)
	return l

func option(title: String, call: Callable, gold := false) -> Button:
	var b := action(title,call,gold)
	b.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	column.add_child(b)
	return b

func go_back() -> void:
	if back.is_valid():
		back.call()

func _unhandled_key_input(event: InputEvent) -> void:
	if is_visible_in_tree() and event.is_action_pressed("ui_cancel"):
		get_viewport().set_input_as_handled()
		go_back()
