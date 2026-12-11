@tool
extends StaticBody2D
## Paredes, cercas e edifícios sólidos. A projeção é desenhada em coordenadas 2D.

enum Finish { WALL, FENCE, BUILDING, HANGAR }

@export var footprint: Vector2 = Vector2(96, 20)
@export var elevation: float = 24.0
@export var skin: Finish = Finish.WALL


func _ready() -> void:
	if Engine.is_editor_hint():
		return
	var shape: RectangleShape2D = RectangleShape2D.new()
	shape.size = footprint
	var collider: CollisionShape2D = CollisionShape2D.new()
	collider.shape = shape
	add_child(collider)


func _draw() -> void:
	var ground: Rect2 = Rect2(-footprint * 0.5, footprint)
	if skin == Finish.FENCE:
		_draw_fence(ground)
		return
	var upper: Rect2 = Rect2(ground.position - Vector2(0, elevation), footprint)
	var front: Rect2 = Rect2(upper.position.x, upper.end.y, footprint.x, elevation)
	var exterior: bool = skin != Finish.WALL
	draw_rect(upper.grow(2.0), Color("#152733"))
	draw_rect(front.grow(2.0), Color("#152733"))
	draw_rect(upper, Color("#9aa9ac") if exterior else Color("#abbec5"))
	draw_rect(front, Color("#536671") if exterior else Color("#536975"))
	draw_rect(Rect2(upper.position, Vector2(upper.size.x, 3)), Color("#d1dce0"))
	draw_rect(Rect2(front.position, Vector2(front.size.x, 3)), Color("#bed0d5"))
	draw_rect(Rect2(front.position.x, front.end.y - 5, front.size.x, 5), Color("#334957"))
	if exterior:
		_draw_building(upper, front)
	elif footprint.x > 48.0:
		for x: int in range(32, int(footprint.x) - 12, 64):
			draw_rect(Rect2(front.position.x + x, front.position.y + 4, 2, elevation - 9), Color("#425964"))
			draw_rect(Rect2(front.position.x + x + 8, front.position.y + 8, 17, 2), Color("#96adb1"))


func _draw_building(roof: Rect2, front: Rect2) -> void:
	var inset: Rect2 = roof.grow(-12.0)
	draw_rect(inset, Color("#647983"))
	draw_rect(inset.grow(-4.0), Color("#869da2"))
	draw_rect(Rect2(inset.position + Vector2(12, 12), Vector2(inset.size.x - 24, 3)), Color("#b4c5cb"))
	for x: int in range(36, int(footprint.x) - 36, 80):
		var column: float = roof.position.x + x
		draw_rect(Rect2(column, roof.position.y + 36, 52, 34), Color("#4a606b"))
		draw_rect(Rect2(column + 4, roof.position.y + 39, 44, 23), Color("#b3c5c8"))
		for rib: int in range(5):
			draw_rect(Rect2(column + 8, roof.position.y + 42 + rib * 3, 34, 1), Color("#637a85"))
		var window: Rect2 = Rect2(column - 5, front.position.y + 16, 53, 21)
		if skin == Finish.HANGAR:
			draw_rect(Rect2(column - 9, front.position.y + 11, 5, elevation - 16), Color("#87999f"))
		else:
			draw_rect(window.grow(3.0), Color("#273f50"))
			draw_rect(window, Color("#35556c"))
			draw_rect(Rect2(window.position, Vector2(53, 3)), Color("#79aab6"))
			draw_rect(Rect2(window.position.x + 24, window.position.y, 3, 21), Color("#253b4e"))

	var door_width: float = 134.0 if skin == Finish.BUILDING else 154.0
	var door: Rect2 = Rect2(-door_width * 0.5, front.position.y + 15.0, door_width, elevation - 15.0)
	draw_rect(door.grow(4.0), Color("#293e4a"))
	draw_rect(door, Color("#233745"))
	draw_rect(Rect2(door.position + Vector2(5, 6), door.size - Vector2(10, 7)), Color("#466878"))
	draw_rect(Rect2(door.position + Vector2(6, 8), Vector2(door_width - 12, 3)), Color("#a1c9ca"))
	draw_rect(Rect2(-2, door.position.y + 6, 4, door.size.y - 6), Color("#243c49"))
	draw_rect(Rect2(-door_width * 0.5 + 2, door.end.y - 4, door_width - 4, 4), Color("#8cb8b4"))


func _draw_fence(ground: Rect2) -> void:
	var vertical: bool = footprint.y > footprint.x
	var axis: Vector2 = Vector2.DOWN if vertical else Vector2.RIGHT
	var length_px: int = int(footprint.y if vertical else footprint.x)
	var start: Vector2 = -axis * length_px * 0.5
	var finish: Vector2 = -start
	var lift: Vector2 = Vector2.UP * elevation
	draw_line(start, finish, Color("#273942"), 4.0)
	draw_line(start + lift, finish + lift, Color("#a4bdc4"), 3.0)
	draw_line(start + lift * 0.5, finish + lift * 0.5, Color("#647e84"), 2.0)
	for offset_px: int in range(0, length_px + 1, 16 if not vertical else 30):
		var point: Vector2 = start + axis * offset_px
		draw_line(point, point + lift, Color("#9db4b8") if offset_px % 48 == 0 else Color("#526c72"), 3.0 if offset_px % 48 == 0 else 1.0)
