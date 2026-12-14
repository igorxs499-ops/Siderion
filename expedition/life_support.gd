class_name LifeSupport
extends RefCounted
const NORMAL := {"health":100.,"oxygen":100.,"water":100.,"food":100.,"power":100.,"sleep":100.,"heat":36.6,"radiation":0.,"fatigue":0.,"stress":0.,"suit":100.}

static func cycle(d: Dictionary,b: Dictionary,seconds: float,moving: bool,running: bool) -> String:
	var v: Dictionary = d.vitals
	var exposed: bool = d.room in ["surface","cave"]
	var dt: float = seconds * [0.55,1.,1.32,1.68][d.level]
	var effort := (1.6 if running else 1.0) if moving else 0.42
	if d.skills.has("Sobrevivência"):
		effort *= 0.7
	d.time += seconds
	d.elapsed += seconds
	var alert := ""
	if d.time >= d.next_event:
		d.next_event = d.time + 96.
		if exposed:
			d.storm = 18.
			alert = "Frente de poeira • volte à escotilha ou ao abrigo"
		elif d.room == "ship":
			d.ship.hull = maxf(10.,d.ship.hull - 6.)
			alert = "Micrometeoritos • inspecione o casco na sala de máquinas"
	d.storm = maxf(0.,d.storm - seconds)
	v.food -= dt * 0.041 * effort
	v.water -= dt * 0.065 * effort
	v.sleep -= dt * 0.037
	v.fatigue += dt * (0.13 * effort * maxf(0.3,b.g) if moving else -0.21)
	if exposed:
		var hazard := 1.0 + float(d.storm>0. and d.room == "surface") * 3.0
		v.suit -= dt * 0.024 * hazard * b.risk
		v.oxygen -= dt * (0.16 + 0.14*effort + (100.-v.suit)*0.011) * (1.+absf(b.pressure-1.)*0.08)
		v.power -= dt * (0.11 + absf(b.temp - 20.) * 0.0009) * hazard
		v.heat = move_toward(v.heat,36.6 if v.power>0 else b.temp,dt*0.09)
		v.radiation += dt * b.radiation * (0.01 if d.room=="cave" else 0.055)
		v.stress += dt*0.05*hazard
	else:
		v.oxygen += dt*4.
		v.stress -= dt*0.4
	if minf(v.oxygen,minf(v.food,v.water)) <= 0. or v.suit<=0. or absf(v.heat-36.6)>3. or v.radiation>=95.:
		v.health -= dt*2.5
	for key: String in v:
		v[key] = clampf(v[key],0.,100.)
	return alert
