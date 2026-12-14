class_name FlightTerrain
extends Node2D
## A panorâmica e o piso ficam em um único CanvasItem por setor.
var panorama: Texture2D
var scene_id: String
var body: Dictionary
var terrain_seed: int
var ground: Color
const PALETTE := {"Deserto":"754736","Planície gelada":"516778","Crateras":"4c4d55","Vulcanismo":"462d33","Bacia tóxica":"505138","Floresta":"233e3b","Dunas":"876143","Montanhas":"414559"}
const SKIES := ["res://art/difficulty/astronaut.webp","res://art/difficulty/veteran.webp","res://art/difficulty/beyond_limit.webp","res://art/credits/last_light.webp"]

func configure(m: FlightMission) -> void:
	body = m.b
	scene_id = m.d.room
	terrain_seed = hash([body.key,m.d.region,scene_id])
	ground = Color(PALETTE.get(body.terrain,"455565"))
	var path := "res://art/credits/last_light.webp" if scene_id=="earth" else "res://art/loading/orbit.webp"
	if scene_id=="surface":
		path = SKIES[abs(int(body.key))%3]
	panorama = load(path) as Texture2D if scene_id!="cave" else null
	queue_redraw()

func rect(x: float,y: float,w: float,h: float,c: Color) -> void:
	draw_rect(Rect2(x,y,w,h),c)

func _draw() -> void:
	if body.is_empty(): return
	var rng := RandomNumberGenerator.new()
	rng.seed = terrain_seed
	rect(0,0,1280,820,Color("#090f18"))
	if panorama:
		var dims := panorama.get_size()
		# Janela lateral do hangar ou recorte do céu sem personagens da ilustração.
		var crop := Rect2(0,0,dims.x,dims.x*0.17)
		if scene_id=="surface":
			crop = Rect2(dims.x*0.61,dims.y*0.51,dims.x*0.39,dims.x*0.067)
		elif scene_id=="earth":
			crop = Rect2(dims.x*0.34,dims.y*0.695,dims.x*0.66,dims.x*0.112)
		elif scene_id=="ship":
			crop.position.y = dims.y*0.34
		draw_texture_rect_region(panorama,Rect2(0,0,1280,218),crop)
	if scene_id in ["earth","ship"]:
		_deck(rng)
	else:
		_surface(rng)

func _deck(rng: RandomNumberGenerator) -> void:
	for col: int in range(17):
		for row: int in range(14):
			var x := col*80
			var y := 216 + row*46
			var base := Color("#26323f").lightened(rng.randf_range(0.,0.052))
			if col in [7,8] or row in [5,6]: base=base.lightened(0.095)
			rect(x,y,79,45,base)
			rect(x,y,78,1,Color("#637183"))
			rect(x+1,y+3,2,38,Color("#202837"))
			rect(x+5,y+4,3,2,Color("#121726"))
			rect(x+73,y+4,3,2,Color("#121726"))
			if row%4==0:
				for i: int in range(7): rect(x+28+i*4,y+34,2,6,Color("#171e2a"))
	for x: int in [552,727]:
		rect(x,215,3,605,Color("#dfbe86"))
	for y: int in [440,540]:
		rect(0,y,550,2,Color("#c9aa75"))
		rect(730,y,551,2,Color("#c9aa75"))
	for col: int in range(7):
		var x := col*214
		draw_colored_polygon(PackedVector2Array([Vector2(x,216),Vector2(x+120,216),Vector2(x+270,820),Vector2(x+141,820)]),Color("#eab6780e"))
		rect(x-20,0,40,220,Color("#070e19"))
		rect(x-15,0,23,220,Color("#273347"))
		rect(x-12,0,5,220,Color("#10192c"))
		rect(x+10,0,2,210,Color("#d8a969"))
		rect(x-24,152,48,62,Color("#0e1622"))
		rect(x-15,160,30,26,Color("#313f49"))
		rect(x-13,167,26,4,Color("#ffc77a"))
	rect(0,194,1280,32,Color("#0c131e"))
	rect(0,198,1280,5,Color("#566075"))
	for i: int in range(20):
		rect(i*64,208,62,12,Color("#293345"))
		rect(i*64+9,211,39,3,Color("#a9d9ea") if i%3==0 else Color("#151f2e"))
	for i: int in range(65):
		rect(0,226+i,1280,1,Color(0.04,0.07,0.13,0.58-i*0.008))
	for i: int in range(30):
		draw_arc(Vector2(640,490),109-i,0,TAU,64,Color("#15202a0c"),1.)
	draw_arc(Vector2(640,490),106,0,TAU,64,Color("#aab5ba92"),2.)
	draw_arc(Vector2(640,490),94,0.1,PI+1.2,48,Color("#ecd4ac"),2.)
	draw_string(SiderionIdentityTheme.BOOK,Vector2(592,499),"AEI   /   01" if scene_id=="earth" else "AURORA",HORIZONTAL_ALIGNMENT_CENTER,96,18,Color("#ebdfce"))

func _surface(rng: RandomNumberGenerator) -> void:
	var cave := scene_id=="cave"
	var c := ground.darkened(0.63) if cave else ground
	rect(0,208,1280,612,c)
	for n: int in range(3):
		var height := rng.randi_range(22,54) if body.terrain!="Montanhas" else 73
		var ridge := 0.
		for x: int in range(0,1280,4):
			ridge = clampf(ridge+rng.randf_range(-5,5),-height,height)
			var top := int(148+n*29+ridge)
			rect(x,top,4,265-top,c.darkened(0.25*n).lightened(0.13*(2-n)))
			rect(x,top,4,3,c.lightened(0.09))
	for i: int in range(1850):
		var x := rng.randi_range(0,1280)
		var y := rng.randi_range(214,820)
		var w := rng.randi_range(2,23)
		rect(x,y,w,rng.randi_range(1,4),c.lightened(rng.randf_range(0.,0.105)) if i%2 else c.darkened(rng.randf_range(0.,0.22)))
	for i: int in range(70):
		var x:=rng.randi_range(12,1250)
		var y:=rng.randi_range(253,805)
		var w:=rng.randi_range(3,12)
		var h:=rng.randi_range(3,8)
		rect(x-w,y,w*3,4,c.darkened(0.43))
		rect(x,y-h,w,h,c.darkened(0.2))
		rect(x,y-h,w/2,2,c.lightened(0.29))
		if body.terrain=="Floresta" and i%3==1:
			rect(x,y-25,4,25,Color("#151822"))
			for j: int in range(5):
				rect(x-10+j*2,y-13-j*5,24-j*4,7,Color("#425b4b").darkened(j*0.08))
	if cave:
		for i: int in range(65):
			var x:=rng.randi_range(0,1280)
			var y:=rng.randi_range(195,242)
			var h:=rng.randi_range(18,92)
			rect(x,y-h,11,h,Color("#366284"))
			rect(x,y-h,3,h,Color("#91c4d6"))
			rect(x-5,y-4,23,6,Color("#1e354a"))
	if body.terrain=="Vulcanismo" and not cave:
		for j: int in range(6):
			var y:=rng.randi_range(225,780)
			var x:=rng.randi_range(8,998)
			for i: int in range(60):
				y+=rng.randi_range(-3,3)
				rect(x+4*i,y,5,3,Color("#f88c51"))
	for i: int in range(19):
		var center := Vector2(rng.randi_range(8,1272),rng.randi_range(268,814))
		var scale_factor := rng.randf_range(0.23,1.1)
		draw_set_transform(center,0,Vector2(1.,0.36)*scale_factor)
		draw_circle(Vector2.ZERO,48,c.lightened(0.13))
		draw_circle(Vector2(0,-5),46,c.darkened(0.42))
		draw_circle(Vector2(0,5),35,c.darkened(0.19))
	draw_set_transform(Vector2.ZERO)
