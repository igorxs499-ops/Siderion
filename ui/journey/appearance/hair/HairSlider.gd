class_name SiderionHairSlider
extends HSlider

enum Channel { HUE, SATURATION, VALUE }

var channel: Channel
var hue: float
var saturation: float


func update_gradient(appearance_hue: float, appearance_saturation: float) -> void:
	hue = appearance_hue
	saturation = appearance_saturation
	queue_redraw()


func _draw() -> void:
	var bar: Rect2 = Rect2(7, (size.y - 9) * 0.5, size.x - 14, 9)
	const STEPS: int = 48
	draw_rect(bar.grow(1), Color("#ded5c29c"))
	for index: int in range(STEPS):
		var amount: float = float(index) / (STEPS - 1)
		var tint: Color
		match channel:
			Channel.HUE: tint = Color.from_hsv(amount, 0.90, 1.0)
			Channel.SATURATION: tint = Color.from_hsv(hue, amount, 0.91)
			_: tint = Color.from_hsv(hue, saturation, amount)
		var width: float = bar.size.x / STEPS
		draw_rect(Rect2(bar.position + Vector2(index * width, 0), Vector2(width + 0.5, 9)), tint)
	var center: Vector2 = Vector2(lerpf(bar.position.x, bar.end.x, ratio), size.y * 0.5)
	draw_circle(center, 6.0, Color("#f4eee2"), true, -1.0, true)
	draw_circle(center, 4.0, Color("#141820"), true, -1.0, true)


func _ready() -> void:
	var empty: StyleBoxEmpty = StyleBoxEmpty.new()
	for state: StringName in [&"slider", &"grabber_area", &"grabber_area_highlight"]:
		add_theme_stylebox_override(state, empty)
	var hidden_grabber: ImageTexture = ImageTexture.create_from_image(Image.create_empty(14, 8, false, Image.FORMAT_RGBA8))
	for state: StringName in [&"grabber", &"grabber_highlight", &"grabber_disabled"]:
		add_theme_icon_override(state, hidden_grabber)
	min_value = 0.0
	max_value = 1.0
	step = 0.001
	custom_minimum_size.y = 20.0
	scrollable = false
	value_changed.connect(func(_value: float) -> void: queue_redraw())
