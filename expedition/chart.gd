class_name FlightChart
extends Control
var points: Dictionary
var player: Vector2
var destination: String
var route := PackedVector2Array()
var worlds: Array[int] = []
var current: int
var selected: int
signal picked(id: int)
signal walk(code: String)

func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO,size),Color("#040d19de"))
	draw_rect(Rect2(Vector2.ZERO,size),Color("#968561aa"),false,1.0)
	if not worlds.is_empty():
		var rng := RandomNumberGenerator.new()
		rng.seed = 93
		for i: int in range(140):
			draw_circle(Vector2(rng.randf(),rng.randf())*size,0.85,Color("#c4e0fa80"))
		for i: int in range(worlds.size()):
			var center := Vector2((i+0.5)*size.x/worlds.size(),size.y*0.5)
			draw_circle(center,6.0+float(worlds[i]%5),Color("#c5cfdc") if i%2 else Color("#cb9765"))
			if worlds[i] in [current,selected]:
				draw_arc(center,14,0,TAU,32,Color("#ffcf79") if worlds[i]==selected else Color("#8ecbff"),2.)
		return
	var ratio := size/Vector2(1280,820)
	for id: String in points:
		var pt: Vector2 = points[id]*ratio
		draw_circle(pt,4 if id==destination else 2,Color("#ffcb77") if id==destination else Color("#9caabb"))
	if not route.is_empty():
		draw_line(player*ratio,route[-1]*ratio,Color("#ffdb7290"),1.)
	draw_circle(player*ratio,3.5,Color.WHITE)

func _gui_input(event: InputEvent) -> void:
	if (event is InputEventMouseButton and event.pressed) or (event is InputEventScreenTouch and event.pressed):
		if worlds.is_empty():
			var nearest: String = ""
			var dist:=23.
			for code: String in points:
				var p: Vector2=points[code]*size/Vector2(1280,820)
				if event.position.distance_to(p)<dist:
					dist=event.position.distance_to(p)
					nearest=code
			if not nearest.is_empty(): walk.emit(nearest)
			accept_event()
			return
		picked.emit(worlds[clampi(int(event.position.x*worlds.size()/size.x),0,worlds.size()-1)])
		accept_event()
