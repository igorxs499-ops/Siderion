class_name StageFollowCamera
extends Camera2D

@export var world_bounds: Rect2i = Rect2i(0, 0, 1920, 1200)
@export_range(0.75, 2.0, 0.05) var base_zoom: float = 1.25


func _ready() -> void:
	get_viewport().size_changed.connect(_fit_world)
	set_world_bounds(world_bounds)


func set_world_bounds(bounds: Rect2i) -> void:
	world_bounds = bounds
	limit_left = world_bounds.position.x
	limit_top = world_bounds.position.y
	limit_right = world_bounds.end.x
	limit_bottom = world_bounds.end.y
	_fit_world()
	reset_smoothing()


func _fit_world() -> void:
	var visible_size: Vector2 = get_viewport_rect().size
	var minimum_zoom: float = maxf(
		visible_size.x / world_bounds.size.x, visible_size.y / world_bounds.size.y
	)
	zoom = Vector2.ONE * maxf(base_zoom, minimum_zoom)
