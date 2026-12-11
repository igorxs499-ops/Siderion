@tool
extends Node2D

const LIGHT_POOL: Texture2D = preload("res://art/earth/light_pool.png")

@export var rectangles: Array[Rect2] = []
@export var colors: PackedColorArray = PackedColorArray()
@export var outlines: PackedFloat32Array = PackedFloat32Array()
@export var light_points: PackedVector2Array = PackedVector2Array()
@export var light_radius: float = 82.0


func _draw() -> void:
	for index: int in range(rectangles.size()):
		var thickness: float = outlines[index] if index < outlines.size() else 0.0
		if thickness > 0.0:
			draw_rect(rectangles[index], colors[index], false, thickness)
		else:
			draw_rect(rectangles[index], colors[index])
	var size: Vector2 = Vector2(2.0, 1.5) * light_radius
	for point: Vector2 in light_points:
		draw_texture_rect(LIGHT_POOL, Rect2(point - size * 0.5, size), false)
