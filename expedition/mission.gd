class_name FlightMission
extends RefCounted

const Story = preload("res://expedition/story.gd")
const Atlas = preload("res://expedition/atlas.gd")
const Life = preload("res://expedition/life_support.gd")
const WEIGHT := {"ore":2.,"water":1.,"food":0.5,"patch":0.5,"sample":1.}
const SKILLS := {"Engenharia":"Repare o casco com minério.", "Medicina":"Recupere a saúde consumindo água.",
	"Geologia":"Extraia minério extra por jazida.","Sobrevivência":"Poupe provisões durante a corrida.",
	"Pilotagem":"Use o rover da nave.", "Astronomia":"Faça levantamentos remotos pelo mapa.",
	"Negociação":"Venda o minério por 40 créditos.","Pesquisa":"Obtenha 2 publicações por amostra.",
	"Liderança":"Contrate a segunda especialista sem custo.","Navegação":"Reduza o consumo em saltos.",
	"Robótica":"Automatize a mineração na base.","Biologia":"Reconheça sinais de vida com o sensor."}
const FLEET := ["Cápsula Aurora","Módulo lunar","Transporte","Laboratório orbital","Cargueiro","Exploradora","Interestelar","Expedicionária"]
var d: Dictionary
var b: Dictionary

static func begin(profile: Dictionary,mode: String) -> Dictionary:
	var free := mode != "O Legado"
	var qty: int = 6 - profile.level
	return {"slot":ExpeditionArchive.next_slot(),"profile":profile,"mode":mode,"level":profile.level,
		"step":Story.TASKS.size() if free else 0,"seed":randi_range(1,2147483646),"world":0,"room":"ship" if free else "earth",
		"time":0.,"elapsed":0.,"stamp":"","region":Vector2i.ZERO,"pos":Vector2(640,390),
		"ship":{"fuel":100,"hull":100.,"tier":6 if free else 0,"cargo":{"ore":0,"sample":0,"patch":0,"water":0,"food":0}},
		"vitals":Life.NORMAL.duplicate(),"bag":{"food":qty,"water":qty,"patch":3,"sample":0,"ore":2},
		"credits":1200 if free else 150,"xp":600 if free else 0,"reputation":0,"choices":{},"crew":{},"skills":{},
		"log":{0:"Terra"},"sites":{},"bases":{},"reports":0,"storm":0.,"next_event":90.,"rover":false,"contract":{}}

func _init(data: Dictionary) -> void:
	d = data
	b = Atlas.body(d.seed,d.world)
	b.name=d.log.get(d.world,b.name)

func key() -> String:
	return "%s/%s/%s" % [d.world,d.region.x,d.region.y]

func chapter() -> int:
	return 10 if d.step >= Story.TASKS.size() else Story.TASKS[d.step][0]

func rank() -> int:
	if d.mode != "O Legado":
		return mini(10,4 + floori(d.reports/4.0))
	return mini(chapter() + int(d.step >= 2),mini(10,floori((d.xp + d.reputation * 5)/105.0)))

func target() -> int:
	if d.step < 8: return 0
	if d.step < 11: return 1
	if d.step < 15: return 2
	if d.step < 17: return 3
	if d.step < 20: return 4
	var start := 16 if d.step < 25 else 34
	for id: int in range(start,start+18):
		if Atlas.body(d.seed,id).land:
			return id
	return 2

func objective() -> String:
	if chapter() == 10:
		if not d.contract.is_empty():
			return "Contrato • %s em %s" % [d.contract.label,Atlas.body(d.seed,d.contract.id).name]
		return "Exploração livre   /   Consulte o diário de bordo"
	var task: Array = Story.TASKS[d.step]
	if d.step > 7 and d.world != target():
		if d.room=="cave": return "Saia pela escotilha da caverna"
		if d.room!="ship": return "Retorne à nave pela escotilha"
		return "Ponte • Traçar rota para " + Atlas.body(d.seed,target()).name
	if d.room!=task[1] and d.room=="ship" and task[1] in ["surface","cave"]:
		return "Escotilha • Desembarque em " + str(b.name)
	if d.room!=task[1] and task[1]=="ship": return "Escotilha • Retorne à nave"
	return task[3]

func goal() -> String:
	if chapter() == 10:
		if d.contract.is_empty():
			return ""
		if d.world != d.contract.id:
			return "bridge" if d.room=="ship" else "gate"
		return d.contract.action if d.room == "surface" else "gate"
	var task: Array = Story.TASKS[d.step]
	if d.step > 7 and d.world != target():
		return "bridge" if d.room=="ship" else "gate"
	if d.room != task[1]:
		return "cave" if d.room == "surface" and task[1]=="cave" else "gate"
	return "bridge" if task[2] == "travel" else task[2]

func matches(action: String) -> bool:
	if chapter()==10:
		return false
	var task: Array = Story.TASKS[d.step]
	return task[1] == d.room and task[2] == action and (d.step < 8 or d.world == target())

func finish(action: String,answer := 0) -> bool:
	if not matches(action):
		return false
	var index: int = d.step
	if answer < 0 or answer > maxi(0,Story.TASKS[index].size()-6):
		return false
	d.choices[index] = answer
	d.step += 1
	d.xp += 50
	d.credits += 75
	d.reputation += 1
	match index:
		0: d.skills["Astronomia" if answer == 0 else "Sobrevivência"] = true
		4: enter("ship")
		7:
			d.ship.tier = maxi(1,d.ship.tier)
			if answer==0: d.reputation+=4
			else: d.credits+=160
		10: d.ship.tier = maxi(2,d.ship.tier)
		13:
			if answer==0: d.reputation+=6
			else: d.skills["Navegação"] = true
		14:
			d.crew["Ivo" if answer==0 else "Mara"] = 2
			d.ship.tier = maxi(5,d.ship.tier)
		19: d.ship.tier = maxi(6,d.ship.tier)
		22:
			if answer==0: d.skills["Biologia"] = true
			else: d.vitals.suit = maxf(0.,d.vitals.suit-20.)
		24:
			if answer==1: d.ship.hull -= 18.
			else: d.reputation += 3
		29:
			if answer==0: d.reports += 5
			else: d.ship.tier = 7
	return true

func enter(room: String) -> void:
	d.room = room
	d.pos = Vector2(640,390)
	d.rover = false
	if room in ["ship","earth"]:
		d.region = Vector2i.ZERO
		d.storm = 0.

func allowed(id: int) -> bool:
	if id < 0 or id >= Atlas.LIMIT or d.step < 8:
		return false
	return id <= 1 or (id == 2 and d.step>=11) or (id<16 and d.step>=15) or d.step>=20

func fuel(id: int) -> int:
	if id == d.world: return 0
	var other := Atlas.body(d.seed,id)
	var distance := absf(b.au - other.au)
	var jump := 30 if b.system != other.system else 0
	if d.skills.has("Navegação"):
		jump /= 2
	return 7 + mini(30,roundi(sqrt(distance)*4.)) + jump + d.level*2

func voyage(id: int) -> bool:
	var cost := fuel(id)
	if d.room != "ship" or not allowed(id) or cost <= 0 or d.ship.fuel < cost or d.ship.hull < 15.:
		return false
	d.ship.fuel -= cost
	d.elapsed += cost * 3600.
	d.ship.hull = maxf(10.,d.ship.hull - (1. if d.crew.has("Ivo") else 3.) - d.level)
	d.world = id
	b = Atlas.body(d.seed,id)
	b.name=d.log.get(id,b.name)
	if not d.log.has(id):
		d.log[id] = b.name
		d.xp += 20
	enter("ship")
	return true

func weight(inventory: Dictionary) -> float:
	var result := 0.
	for item: String in WEIGHT:
		result += inventory[item]*WEIGHT[item]
	return result

func transfer(item: String,deposit: bool) -> bool:
	var src: Dictionary = d.bag if deposit else d.ship.cargo
	var dest: Dictionary = d.ship.cargo if deposit else d.bag
	if d.room != "ship" or not WEIGHT.has(item) or src[item] <= 0 or weight(dest)+WEIGHT[item] > (30.+10.*d.ship.tier if deposit else 22.):
		return false
	src[item]-=1
	dest[item]+=1
	return true

func spend(price: int) -> bool:
	if d.credits < price: return false
	d.credits -= price
	return true

func consume(item: String) -> bool:
	if not item in ["food","water","patch"] or d.bag[item]<=0:
		return false
	var attr := "suit" if item=="patch" else item
	if d.vitals[attr]>=100 and not (item=="water" and d.skills.has("Medicina") and d.vitals.health<100):
		return false
	d.bag[item]-=1
	d.vitals[attr] = minf(100.,d.vitals[attr]+55.)
	if item=="water" and d.skills.has("Medicina"):
		d.vitals.health = minf(100.,d.vitals.health+35.)
	return true

func work(action: String) -> String:
	var site := key() + "/" + ("subsolo/" if d.room=="cave" else "") + action
	if action in ["sensor","rock","relay","base","archive","scope"] and d.sites.has(site) and not matches(action):
		return "Registro já catalogado nesta região."
	var msg := ""
	match action:
		"rock":
			var yield_count := 2 if d.level<2 else 1
			if d.skills.has("Geologia"): yield_count+=1
			if weight(d.bag)+yield_count*2+1 > 22:
				return "Mochila cheia. Descarregue no porão da nave."
			d.bag.ore+=yield_count
			d.bag.sample+=1
			msg = "%s • +%d minério e uma amostra" % [b.mineral,yield_count]
		"sensor":
			d.vitals.power = maxf(0.,d.vitals.power-6.)
			msg = "Medição concluída • " + b.gas
			if d.skills.has("Biologia"):
				msg += "   /   " + b.life
		"relay":
			if d.bag.patch<=0:
				return "Compre um remendo no terminal de carga."
			d.bag.patch-=1
			msg = "Repetidor em operação."
		"base":
			if not d.bases.has(key()):
				if d.bag.ore < 2:
					return "São necessários 2 minérios. Extraia, mude de região ou compre na nave."
				d.bag.ore-=2
				d.bases[key()] = {"power":100.,"modules":["Habitação"],"last":d.elapsed,"ore":0}
			msg = "Habitação pressurizada."
		"lab":
			if not matches(action):
				if d.bag.sample < 1: return "Colete uma amostra na superfície."
				d.bag.sample-=1
				d.reports+=2 if d.skills.has("Pesquisa") else 1
				d.credits+=180 if d.crew.has("Mara") else 110
				d.reputation+=2
				msg = "Análise publicada • créditos e reputação recebidos."
		"archive": msg = "Registro geológico recuperado."
		"scope": msg = "Sonda • "+Atlas.report(b)
		_: return ""
	if action!="lab":
		d.sites[site] = d.elapsed
	d.xp+=15
	if not d.contract.is_empty() and action==d.contract.action and d.world==d.contract.id:
		d.credits+=300
		d.reputation+=3
		d.contract.clear()
		msg+="   •   Contrato cumprido +300 cr"
	return msg


func name_discovery(id: int, proposed: String) -> bool:
	if id<16 or not d.log.has(id) or d.log[id]!=Atlas.body(d.seed,id).name:
		return false
	var value:=proposed.strip_edges()
	var valid:=RegEx.create_from_string("^[\\p{L}][\\p{L}0-9 ’-]{1,23}$")
	if valid.search(value)==null: return false
	for name: String in d.log.values():
		if name.nocasecmp_to(value)==0: return false
	for body: Array in Atlas.SOL:
		if value.nocasecmp_to(body[0])==0: return false
	d.log[id]=value
	if d.world==id: b.name=value
	return true
