class_name FlightSuit
extends Node2D
## Partes do traje em coordenadas locais inteiras. Pivô nos pés.
var phase := 0.
var direction := 2
var stride := 0
var on_rover := false
var damaged := false
var step_time := 0.

func animate(axis: Vector2,delta: float,height: float,vehicle: bool,critical: bool) -> void:
	position.y=-roundf(height)
	var previous := direction
	if axis.length()>0.2:
		phase+=delta*12.
		direction=roundi(axis.angle()/(PI/4.0))
	var gait:=roundi(sin(phase)*5.) if axis.length()>0.2 else 0
	if stride==gait and direction==previous and vehicle==on_rover and critical==damaged:
		return
	stride=gait
	on_rover=vehicle
	damaged=critical
	queue_redraw()

func r(x:int,y:int,w:int,h:int,c:String) -> void:
	draw_rect(Rect2(x,y,w,h),Color(c))

func _draw() -> void:
	var back := direction<0 and direction>-4
	var side := 0 if absi(direction)==2 else (1 if absi(direction)<2 else -1)
	var profile := direction==0 or absi(direction)==4
	var dark := "0b1421"
	var flat := "8093a8"
	var lit := "e9e1ce"
	var red := "e26146" if damaged else "e5a45c"
	var lift := -absi(stride)/3
	if on_rover:
		for x: int in [-32,20]:
			for y: int in [-36,-14]:
				r(x,y,14,19,dark)
				for j: int in range(4): r(x+1,y+3+j*4,12,2,"3e5164")
		r(-27,-40,55,37,dark)
		r(-25,-38,51,32,"58657a")
		r(-24,-36,49,6,lit)
		r(-20,-34,39,23,"142738")
		lift=-6
	else:
		for s: int in [-1,1]:
			var x:=s*(3 if profile else 6)-5+s*stride*side
			var y:=mini(0,s*stride)
			r(x-1,-32+lift,12,31+y-lift,dark)
			r(x,-31+lift,10,13,flat)
			r(x+2,-30+lift,7,10,lit)
			r(x+2,-18+y,7,3,"495968")
			r(x,-14+y,10,9,flat)
			r(x+2,-14+y,7,6,lit)
			r(x-1+side*2,-5+y,12,6,dark)
			r(x+side*2,-5+y,10,3,"606c76")
	draw_set_transform(Vector2(0,lift))
	r(-16-side*3,-59,33,28,dark)
	r(-14-side*3,-57,29,22,"526176")
	r(-12,-57,25,26,dark)
	r(-11,-56,23,20,flat)
	r(-9,-56,19,17,lit)
	r(-11,-37,23,4,"424f5d")
	r(-6,-36,10,2,red)
	if back:
		r(-10,-55,21,19,"384859")
		r(-8,-54,17,14,"abb8b9")
		for i: int in range(3):r(-5,-51+3*i,12,2,"536878")
	else:
		r(-6+side*3,-51,13,10,"394b61")
		r(-4+side*3,-49,9,3,"81c3d5")
		r(-4+side*3,-45,4,2,red)
	for s: int in [-1,1]:
		var x:=s*(10 if profile else 15)-4
		var y:=s*stride
		r(x-1,-55,10,26+y,dark)
		r(x,-54,8,11,flat)
		r(x+1,-54,6,7,lit)
		r(x,-48,8,3,red)
		r(x,-41+y,8,9,flat)
		r(x+2,-40+y,5,6,lit)
		r(x,-33+y,8,5,"2c3748")
	r(-10,-76,21,21,dark)
	r(-13,-72,27,14,dark)
	r(-9,-74,19,17,flat)
	r(-11,-71,23,12,"b4bfbb")
	r(-7,-74,15,4,lit)
	r(-11,-70,22,3,lit)
	if not back:
		var x: int=-9+side*4
		r(x,-70,19,11,dark)
		r(x+2,-71,15,13,dark)
		r(x+1,-69,17,7,"714529")
		r(x+2,-68,16,4,"c0803e")
		r(x+4,-68,10,2,"ffdd96")
		r(x+2,-64,14,3,"352837")
		r(x+13,-69,2,4,"fff8d6")
	else:
		r(-7,-66,15,6,"516379")
		r(-5,-64,11,2,red)
	r(-13*side-2,-68,5,8,"566372")
	if on_rover:
		r(-26,-14,53,15,dark)
		r(-25,-14,51,8,lit)
		r(-15,-12,30,6,"263246")
		r(-22,-12,6,4,"ffe7af")
		r(17,-12,6,4,"ffe7af")
