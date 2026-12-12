class_name SiderionIntroSolarSystem
extends Control
## Estudo visual 2D do Sistema Solar. Tamanhos e distâncias são comprimidos para leitura.

const BODIES: Texture2D = preload("res://art/intro/solar_bodies.png")
const HALO: Texture2D = preload("res://art/intro/sun_halo.png")
const RADII: PackedFloat32Array = [0.075, 0.108, 0.145, 0.189, 0.252, 0.319, 0.388, 0.457]
const SIZES: PackedFloat32Array = [7.0, 12.0, 14.0, 10.0, 36.0, 29.0, 19.0, 18.0]
const ANGLES: PackedFloat32Array = [2.82, -0.87, 0.93, -1.94, -0.42, 1.80, -0.81, 0.43]

var shot_time: float
var moving: bool = true
var glow: float = 1.0


func _draw() -> void:
	var travel: float = smoothstep(0.0, 10.0, shot_time) if moving else 1.0
	var unit: float = minf(size.x, size.y * 1.81)
	var center: Vector2 = Vector2(size.x * lerpf(0.28, 0.48, travel), size.y * 0.45)
	var map_scale: float = lerpf(1.47, 0.93, travel) * unit
	var sun_radius: float = lerpf(52.0, 38.0, travel) * unit / 960.0
	draw_texture_rect(HALO, Rect2(center - Vector2.ONE * sun_radius * 3.3,
		Vector2.ONE * sun_radius * 6.6), false, Color(1.0, 0.70, 0.40, 0.76 * glow))
	_body(0, center, sun_radius * 2.0, 0.0)

	for index: int in range(RADII.size()):
		var orbit: float = RADII[index] * map_scale
		var line: PackedVector2Array = []
		for sample: int in range(65):
			line.append(center + _ellipse(TAU * float(sample) / 64.0, orbit))
		draw_polyline(line, Color(0.58, 0.65, 0.75, 0.16), 1.0, true)

		var angle: float = ANGLES[index]
		if moving:
			angle += shot_time * 0.12 / float(index + 1)
		var point: Vector2 = center + _ellipse(angle, orbit)
		var diameter: float = SIZES[index] * unit / 960.0 * lerpf(1.25, 0.92, travel)
		if index == 5:
			draw_set_transform(point, -0.43, Vector2(1.0, 0.35))
			draw_arc(Vector2.ZERO, diameter * 0.87, 0, TAU, 44, Color("#a99a80a4"), 2.1, true)
			draw_set_transform(Vector2.ZERO)
		_body(index + 1, point, diameter, sin(shot_time * 0.22 + float(index)) * 0.085 if moving else 0.0)


func _ellipse(angle: float, orbit: float) -> Vector2:
	return (Vector2(cos(angle), sin(angle) * 0.32) * orbit).rotated(-0.25)


func _body(index: int, point: Vector2, diameter: float, rotation: float) -> void:
	draw_set_transform(point, rotation)
	var rect: Rect2 = Rect2(-Vector2.ONE * diameter * 0.5, Vector2.ONE * diameter)
	draw_texture_rect_region(BODIES, rect, Rect2(index * 128, 0, 128, 128))
	draw_set_transform(Vector2.ZERO)
