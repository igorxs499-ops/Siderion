class_name SiderionOrbitProgress
extends Control

const TRACK: Texture2D = preload("res://art/loading/orbit_track.svg")
const LIGHT: Texture2D = preload("res://art/loading/orbit_fill.svg")
const STAR: Texture2D = preload("res://art/loading/orbit_star.svg")
const START_X: float = 21.0
const END_X: float = 579.0
const BASE_HEIGHT: float = 34.0
const ARC_HEIGHT: float = 22.0

var fraction: float = 0.0:
	set(value):
		fraction = clampf(value, 0.0, 1.0)
		queue_redraw()


func _draw() -> void:
	var texture_size: Vector2 = TRACK.get_size()
	var scale_to_control: Vector2 = size / texture_size
	var tip_x: float = lerpf(START_X, END_X, fraction)
	var tip_y: float = BASE_HEIGHT - ARC_HEIGHT * 4.0 * fraction * (1.0 - fraction)

	draw_texture_rect(TRACK, Rect2(Vector2.ZERO, size), false)
	if fraction > 0.0:
		var source_size: Vector2 = Vector2(tip_x, texture_size.y)
		draw_texture_rect_region(
			LIGHT, Rect2(Vector2.ZERO, source_size * scale_to_control),
			Rect2(Vector2.ZERO, source_size)
		)
	var center: Vector2 = Vector2(tip_x, tip_y) * scale_to_control
	var diameter: float = minf(38.0, size.y * 0.83)
	var star_size: Vector2 = Vector2.ONE * diameter
	draw_texture_rect(
		STAR, Rect2(center - star_size * 0.5, star_size), false,
		Color(1.0, 1.0, 1.0, lerpf(0.55, 1.0, minf(fraction * 9.0, 1.0)))
	)
