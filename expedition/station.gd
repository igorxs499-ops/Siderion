class_name FlightStation
extends StaticBody2D

const ICONS := {"lia":"Lia • Recepção","med":"Enfermaria","sim":"Simulador","scope":"Observatório","gate":"Escotilha","lab":"Laboratório","engine":"Máquinas","bridge":"Ponte","crew":"Tripulação","store":"Carga","bed":"Alojamento","rock":"Jazida","sensor":"Sensor","relay":"Repetidor","base":"Abrigo","cave":"Caverna","archive":"Vestígios","region":"Próxima região","back":"Região anterior"}
var code: String
var caption: Label
var marked := false
var built := false

func setup(key: String,at: Vector2,active: bool,constructed := false) -> void:
	code = key
	position = at
	marked = active
	built = constructed
	texture_filter = TEXTURE_FILTER_NEAREST
	collision_mask = 0
	var shape := CollisionShape2D.new()
	var foot := RectangleShape2D.new()
	foot.size = Vector2(56,22) if key!="rock" else Vector2(38,18)
	shape.shape = foot
	add_child(shape)
	if code == "rock": return
	caption = SiderionIdentityTheme.label(("◆  " if active else "")+str(ICONS[key]),14,SiderionIdentityTheme.BOLD,Color("#ffe1a3") if active else Color("#f5f4eb"))
	caption.position = Vector2(-95,-100)
	caption.size = Vector2(190,22)
	caption.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	caption.add_theme_constant_override("outline_size",5)
	caption.add_theme_color_override("font_outline_color",Color("#09101a"))
	add_child(caption)

func block(x:int,y:int,w:int,h:int,color:String) -> void:
	draw_rect(Rect2(x,y,w,h),Color(color))

func _draw() -> void:
	draw_set_transform(Vector2(5,3),0.,Vector2(1.,0.32))
	draw_circle(Vector2.ZERO,43,Color("#03061180"))
	if marked: draw_arc(Vector2.ZERO,52,0.,TAU,48,Color("#ffd79a"),4.)
	draw_set_transform(Vector2.ZERO)
	var light := "ffd492" if marked else "a9deeb"
	match code:
		"rock","archive","cave":
			for i: int in range(5):
				var h := [16,29,36,24,13][i] as int
				if code=="cave": h+=28
				block(-30+i*12,-h,15,h,"252534")
				block(-31+i*12,-h,12,6,"9c9591")
				block(-31+i*12,-h+6,7,h-8,"555262")
			if code=="cave": block(-13,-40,26,42,"0a0c12")
			if code=="archive": block(-10,-51,20,51,"718d9b")
		"lia","crew":
			for x: int in [-12,3]:
				block(x,-25,10,26,"0c1422")
				block(x,-21,6,16,"333e59")
				block(x-1,-3,13,6,"151925")
			block(-14,-49,28,26,"152033")
			block(-17,-48,34,19,"7d94af")
			block(-10,-49,20,22,"bdc9d4")
			block(-3,-49,6,22,"263650")
			block(5,-43,6,4,"e6b671")
			block(-10,-69,20,20,"633e35")
			block(-8,-65,16,15,"cc9069")
			block(-10,-71,20,8,"231c22")
			block(-11,-65,5,11,"231c22")
			block(-5,-60,3,2,"221a17")
			block(3,-60,3,2,"221a17")
			block(-3,-54,6,1,"573733")
		"gate","base","region","back":
			block(-37,-65,74,68,"101725")
			block(-32,-71,64,65,"536070")
			block(-26,-58,52,56,"0a1421")
			block(-20,-54,40,53,"283040")
			block(-1,-54,2,53,"080d19")
			block(-17,-67,34,4,light)
			block(-15,-44,30,10,"141f29")
			if built: block(-18,-36,36,5,"99efb2")
			block(-37,-4,74,8,"818799")
			block(-42,4,84,5,"34394a")
		"sensor","relay","scope":
			block(-24,-11,48,15,"1b2333")
			block(-15,-19,30,12,"757986")
			block(-6,-52,12,34,"394657")
			block(-3,-52,4,31,"a5acb2")
			for i: int in range(9):
				block(-27+i*6,-60+i*3,7,8,"c6c0ad")
				block(-27+i*6,-53+i*3,7,5,"515769")
			block(4,-68,3,20,"c5c6cb")
			block(2,-70,7,4,light)
		_:
			block(-37,-33,74,38,"101928")
			block(-34,-34,68,31,"515e70")
			block(-30,-22,59,18,"20293a")
			block(-35,-56,70,31,"141c26")
			block(-30,-52,60,23,"235063")
			for i: int in range(6):
				block(-24+i*8,-34-(i*7)%14,5,3,light)
			block(-39,-27,78,5,"9faebb")
			block(-25,-16,15,3,light)
			for i: int in range(3): block(7+i*6,-18,3,11,"0c131d")
			if code=="med":
				block(-3,-51,6,21,"f4ead8")
				block(-10,-44,20,6,"f4ead8")
