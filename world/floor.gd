@tool
extends Node2D

const FIELD: Rect2 = Rect2(0, 0, 1920, 1200)
const PAD: Rect2 = Rect2(500, 320, 920, 560)


func _draw() -> void:
	draw_rect(FIELD, Color("#21343b"))
	draw_rect(FIELD.grow(-18), Color("#344b50"))
	draw_rect(FIELD.grow(-27), Color("#243940"))
	for x: int in range(32, 1920, 64):
		draw_line(Vector2(x, 28), Vector2(x, 1172), Color("#2c4147"))
	for y: int in range(32, 1200, 64):
		draw_line(Vector2(28, y), Vector2(1892, y), Color("#2c4147"))

	draw_rect(Rect2(28, 530, 1864, 176), Color("#39494a"))
	draw_rect(Rect2(876, 28, 168, 1144), Color("#39494a"))
	draw_rect(PAD.grow(8), Color("#13282f"))
	draw_rect(PAD, Color("#415554"))
	draw_rect(PAD.grow(-8), Color("#394b4b"))
	draw_rect(PAD.grow(-28), Color("#637b75"), false, 2.0)
	for x: int in range(564, 1410, 64):
		draw_line(Vector2(x, 338), Vector2(x, 862), Color("#435653"))
	for y: int in range(352, 876, 48):
		draw_line(Vector2(520, y), Vector2(1400, y), Color("#435653"))

	for x: int in [88, 236, 384, 1512, 1660, 1808]:
		draw_rect(Rect2(x, 612, 42, 4), Color("#85918a"))
	for x: int in [512, 1352]:
		for y: int in [332, 854]:
			for index: int in range(7):
				var top: Vector2 = Vector2(x + index * 8, y)
				draw_line(top, top + Vector2(8, 12), Color("#cd9e5c"), 3.0)

	_mark_bay(Vector2(960, 660), 88.0)
	_mark_bay(Vector2(300, 320), 74.0)
	_mark_bay(Vector2(1570, 910), 74.0)


func _mark_bay(center: Vector2, radius: float) -> void:
	draw_set_transform(center, 0.0, Vector2(1.0, 0.65))
	draw_circle(Vector2.ZERO, radius, Color("#273c40"))
	draw_arc(Vector2.ZERO, radius, 0.0, TAU, 48, Color("#81a59a"), 2.0, true)
	draw_arc(Vector2.ZERO, radius - 10.0, 0.0, TAU, 48, Color("#4d6d69"), 2.0, true)
	draw_line(Vector2(-17, 0), Vector2(17, 0), Color("#719087"), 3.0)
	draw_line(Vector2(0, -17), Vector2(0, 17), Color("#719087"), 3.0)
	draw_set_transform(Vector2.ZERO)
