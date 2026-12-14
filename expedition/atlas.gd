class_name FlightAtlas
extends RefCounted
## 64 galáxias × 128 sistemas × 6 mundos. O registro solar é curado.
const LIMIT := 49168
const SOL := [
	# Nome, raio km, g, T média °C, bar, atmosfera, geologia, mineral, UA, ano dias, rotação horas, massa terrestre
	["Terra",6371,1.,15,1.013,"N₂ e O₂","Continentes","Quartzo",1.,365.26,23.93,1.],
	["Lua",1737,0.165,-23,0.,"Exosfera","Crateras","Ilmenita",1.,27.32,655.7,0.0123],
	["Marte",3390,0.38,-63,0.006,"CO₂","Deserto","Hematita",1.524,687.,24.62,0.107],
	["Ceres",470,0.029,-105,0.,"Exosfera","Crateras","Carbonatos",2.77,1682.,9.07,0.000157],
	["Europa",1561,0.134,-160,0.,"Exosfera","Planície gelada","Gelo",5.2,3.55,85.2,0.008],
	["Titã",2575,0.138,-179,1.47,"N₂ e CH₄","Dunas","Gelo",9.58,15.95,382.7,0.0225],
	["Mercúrio",2440,0.378,167,0.,"Exosfera","Crateras","Enxofre",0.387,88.,1407.6,0.0553],
	["Vênus",6052,0.904,464,92.,"CO₂","Vulcanismo","Basalto",0.723,224.7,-5832.5,0.815],
	["Júpiter",69911,2.53,-110,1.,"H₂ e He","Gigante gasoso","Hidrogênio",5.2,4333.,9.93,317.8],
	["Saturno",58232,1.065,-140,1.,"H₂ e He","Gigante gasoso","Hélio",9.58,10759.,10.7,95.2],
	["Urano",25362,0.886,-195,1.,"H₂ e He","Gigante de gelo","Metano",19.2,30687.,-17.2,14.54],
	["Netuno",24622,1.14,-200,1.,"H₂ e He","Gigante de gelo","Metano",30.1,60190.,16.1,17.15],
	["Plutão",1188,0.063,-229,0.00001,"N₂","Planície gelada","Gelo",39.5,90560.,-153.3,0.00218],
	["Vesta",263,0.025,-18,0.,"Exosfera","Crateras","Piroxênio",2.36,1325.,5.34,0.000043],
	["Io",1822,0.183,-130,0.000000001,"SO₂","Vulcanismo","Enxofre",5.2,1.77,42.5,0.015],
	["Encélado",252,0.011,-201,0.,"Exosfera","Planície gelada","Gelo",9.58,1.37,32.9,0.000018]
]
const STARS := ["Anã vermelha","Anã laranja","Análoga solar","Binária","Gigante vermelha","Anã branca","Pulsar","Estrela de nêutrons","Buraco negro"]
const ROCK := ["Olivina","Magnetita","Níquel","Silicatos","Cobalto","Quartzo"]

static func system_name(index: int) -> String:
	return "G%02d  /  %03d" % [1 + floori(index/128.0),index%128 + 1]

static func body(key: int,id: int) -> Dictionary:
	assert(id >= 0 and id < LIMIT)
	var rng := RandomNumberGenerator.new()
	var system := floori((id - 16) / 6.0)
	var coords := "Sol"
	var star := "Anã amarela"
	var x: Array
	var life := "Sem evidência"
	var radiation := 0.2
	if id < 16:
		x = SOL[id]
		if id == 0:
			life = "Biosfera conhecida"
		if id in [4,8,14]:
			radiation = 4.
	else:
		rng.seed = hash(Vector2i(key,system))
		var group := rng.randi_range(0,99)
		var kind := group % 4 if group < 85 else 4 + group % 5
		star = STARS[kind]
		coords = system_name(system)
		var solar_mass: float = [0.35,0.78,1.,1.4,1.9,0.6,1.4,1.5,8.][kind]
		var luminosity: float = [0.018,0.38,1.,1.8,110.,0.015,0.002,0.003,0.0001][kind]
		var prefix := ["Aster","Vela","Lume","Iri","Orla","Cais","Umbra","Talos"][rng.randi()%8] as String
		var orbit := (id-16)%6
		rng.seed = hash(Vector3i(key,id,17))
		var au := pow(1.86,orbit) * rng.randf_range(0.28,0.40) * maxf(0.32,sqrt(luminosity))
		var radius := rng.randf_range(0.27,1.5)
		var mass := pow(radius,3)*rng.randf_range(0.56,1.24)
		var gravity := mass/(radius*radius)
		var pressure := 0.0 if gravity < 0.34 else rng.randf_range(0.03,2.4)*gravity
		var temp := roundi(252.0*pow(luminosity,0.25)/sqrt(au)-273.15 + 31.*sqrt(pressure))
		var land := "Montanhas" if rng.randf() < 0.5 else "Deserto"
		radiation = clampf((6. if kind > 4 else 0.8)/(0.35 + au + pressure),0.15,5.)
		var gas := "N₂ e CO₂" if pressure > 0 else "Exosfera"
		if temp < -40:
			land = "Planície gelada"
		elif temp > 180:
			land = "Vulcanismo"
		elif pressure > 2.0:
			land = "Bacia tóxica"
		elif pressure > 0.4 and temp in range(0,50) and radiation < 1.0 and rng.randf() < 0.14:
			life = ["Microrganismos","Colônias simples","Flora","Ecossistema complexo"][rng.randi()%4]
			if life in ["Flora","Ecossistema complexo"]:
				land = "Floresta"
		x = [prefix + "-%d %s" % [system+1,"bcdefg"[orbit]],roundi(radius*6371),gravity,temp,pressure,gas,land,
			"Gelo" if land == "Planície gelada" else ROCK[rng.randi()%6],au,sqrt(pow(au,3)/solar_mass)*365.25,rng.randf_range(9.,300.),mass]
	var danger := clampi(1+int(absf(float(x[3])-15.0)/95.)+int(radiation)+int(float(x[4])>2.),1,5)
	return {"id":id,"key":hash(Vector2i(key,id)),"name":x[0],"radius":x[1],"g":x[2],"temp":x[3],"pressure":x[4],"gas":x[5],
		"terrain":x[6],"mineral":x[7],"au":x[8],"days":x[9],"hours":x[10],"mass":x[11],"star":star,"system":coords,
		"radiation":radiation,"life":life,"risk":danger,"land":not id in [7,8,9,10,11] and (id < 16 or absf(float(x[3])) < 330.)}

static func report(b: Dictionary) -> String:
	return ("%s    /    %s    ·    %s\n%s   •   %s   •   %s   •   risco %d/5\n%d km    ·    %.5f M⊕    ·    %.2f g    ·    %d °C    ·    %.4f bar\n%.2f UA    ·    órbita %.2f dias    ·    rotação %.1f h\n%s" %
		[b.name,b.system,b.star,b.terrain,b.gas,b.mineral,b.risk,b.radius,b.mass,b.g,b.temp,b.pressure,b.au,b.days,b.hours,
		"Superfície acessível" if b.land else "Apenas observação orbital e sondas"])
