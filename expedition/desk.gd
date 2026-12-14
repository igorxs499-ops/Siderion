class_name FlightDesk
extends FlightUI

const Story = preload("res://expedition/story.gd")
const Atlas = preload("res://expedition/atlas.gd")
const Life = preload("res://expedition/life_support.gd")
const ITEMS := {"food":"Ração","water":"Água","patch":"Remendo","ore":"Minério","sample":"Amostra"}
const MODULES := ["Energia","Laboratório","Depósito","Suporte de vida","Comunicações","Extração","Estufa","Enfermaria","Hangar","Comando"]
var m: FlightMission
var d: Dictionary
signal navigate(code: String)
signal interact(code: String)
signal transfer_to(id:int)
signal settings
signal leave
signal resume
var course := 0
var message := ""

func configure(model: FlightMission) -> void:
	m = model
	d = m.d
	hide()

func screen(title: String,return_to: Callable) -> void:
	page(title,return_to)
	if not message.is_empty():
		line(message,true)
		message = ""

func close() -> void:
	hide()
	resume.emit()

func journal() -> void:
	screen("Diário de bordo",close)
	line("%s    •    %s    /    %d cr    /    %d XP" % [d.profile.name,Story.RANKS[m.rank()],d.credits,d.xp],true)
	line(m.objective())
	if d.room=="ship" and (d.ship.fuel<50 or d.ship.hull<25):
		option("Ir à sala de máquinas   /   Combustível e reparos",navigate.emit.bind("engine"))
	if d.room=="ship" and d.bag.ore<2:
		option("Ir à carga   /   Suprimentos e minério",navigate.emit.bind("store"))
	if not m.goal().is_empty():
		option("Ir até " + FlightStation.ICONS[m.goal()],navigate.emit.bind(m.goal()),true)
	var grid := GridContainer.new()
	grid.columns = 2
	column.add_child(grid)
	for pair: Array in [["Mochila e traje",inventory],["Mapa e rotas",chart],["Carreira e habilidades",career],["Enciclopédia",science],["Nave e tripulação",crew],["Contratos",contracts],["Configurações",settings.emit],["Salvar agora",manual],["Salvar e voltar ao menu",leave.emit]]:
		var button := action(pair[0],pair[1])
		button.size_flags_horizontal = SIZE_EXPAND_FILL
		grid.add_child(button)
	if m.chapter()==10 and d.mode=="O Legado": line(Story.ending(d))

func manual() -> void:
	message = "Jornada salva." if ExpeditionArchive.save(d) else "Falha ao gravar. Verifique o espaço disponível."
	journal()

func inventory() -> void:
	screen("Mochila   /   %.1f de 22 kg" % m.weight(d.bag),journal)
	var v: Dictionary = d.vitals
	line("Saúde %d   •   O₂ %d   •   Traje %d   •   Carga %d   •   %.1f °C\nÁgua %d   •   Nutrição %d   •   Descanso %d   •   Fadiga %d   •   Estresse %d   •   Radiação %d" % [v.health,v.oxygen,v.suit,v.power,v.heat,v.water,v.food,v.sleep,v.fatigue,v.stress,v.radiation])
	for item: String in ITEMS:
		var qty: int = d.bag[item]
		if item in ["sample","ore"]:
			line("%s   × %d   •   %.1f kg" % [ITEMS[item],qty,qty*FlightMission.WEIGHT[item]])
		else:
			option("Usar   /   %s   × %d"%[ITEMS[item],qty],use.bind(item)).disabled = qty==0
	if d.room=="surface" and m.d.skills.has("Pilotagem"):
		option("Descer do rover" if d.rover else "Conduzir rover",toggle_rover)
	if d.room=="ship": option("Transferir carga",cargo)

func toggle_rover() -> void:
	d.rover = not d.rover
	close()

func use(item: String) -> void:
	message = "Suprimento utilizado." if m.consume(item) else "Sem necessidade no momento."
	inventory()

func cargo() -> void:
	screen("Porão    /    %d cr" % d.credits,close)
	line("Mochila %.1f / 22 kg     •     Nave %.1f / %d kg" % [m.weight(d.bag),m.weight(d.ship.cargo),30+10*d.ship.tier])
	for id: String in ITEMS:
		var row := HBoxContainer.new()
		column.add_child(row)
		for deposit: bool in [true,false]:
			var count: int = d.bag[id] if deposit else d.ship.cargo[id]
			var b := action("%s  × %d   %s" % [ITEMS[id],count,"→ Nave" if deposit else "→ Mochila"],move_item.bind(id,deposit))
			b.disabled = count==0
			b.size_flags_horizontal = SIZE_EXPAND_FILL
			row.add_child(b)
	option("Vender minério    +%d cr" % (40 if d.skills.has("Negociação") else 20),trade.bind("sell",0)).disabled = d.bag.ore<1
	for id: String in ["ore","water","food","patch"]:
		var price := (35 if id=="ore" else 18) + int(d.level)*5
		option("Comprar %s   •   %d cr" % [ITEMS[id],price],trade.bind(id,price))

func move_item(item: String,deposit: bool) -> void:
	if not m.transfer(item,deposit): message = "Sem espaço para esta transferência."
	cargo()

func trade(id: String,price: int) -> void:
	if id=="sell" and d.bag.ore>0:
		d.bag.ore-=1
		d.credits+=40 if d.skills.has("Negociação") else 20
	elif m.weight(d.bag)+FlightMission.WEIGHT[id]>22:
		message="Mochila cheia."
	elif m.spend(price):
		d.bag[id]+=1
	else: message="Créditos insuficientes."
	cargo()

func career() -> void:
	screen(Story.RANKS[m.rank()],journal)
	line("%d XP    •    Reputação %d    •    %d tarefas concluídas" % [d.xp,d.reputation,d.choices.size()])
	var points: int = floori(d.xp/120.)+1-d.skills.size()
	line("Competências disponíveis   /   %d" % maxi(0,points),true)
	for skill: String in FlightMission.SKILLS:
		var learned: bool = d.skills.has(skill)
		option(("✓  " if learned else "")+skill + "   ·   " + FlightMission.SKILLS[skill],learn.bind(skill),learned).disabled = learned or points<=0

func learn(skill: String) -> void:
	if d.skills.size() < floori(d.xp/120.)+1:
		d.skills[skill]=true
	career()

func crew() -> void:
	screen(FlightMission.FLEET[d.ship.tier] if d.step>=5 else "Centro espacial",journal)
	line("Casco %d%%   •   Combustível %d%%   •   %d cr" % [d.ship.hull,d.ship.fuel,d.credits])
	if d.step<5:
		line("Acesso à nave após o treinamento.")
		return
	for key: String in ["Ivo","Mara"]:
		var cost := 0 if d.skills.has("Liderança") else 200
		line("Ivo Vidal  /  Brasil  •  Engenharia  ·  reduz o desgaste do casco." if key=="Ivo" else "Mara Okafor  /  Nigéria  •  Radioastronomia  ·  aumenta o retorno das publicações.")
		if d.crew.has(key):
			line("✓  A bordo    /    " + ("Confiante" if d.ship.hull>55 else "Preocupado com o casco"),true)
		else:
			option("Contratar   /   %d cr" % cost,recruit.bind(key,cost)).disabled = d.credits<cost
	if d.room=="ship" and d.ship.tier<7:
		option("Mudar para %s    •    450 cr   /   +10 kg" % FlightMission.FLEET[d.ship.tier+1],upgrade).disabled = d.credits<450 or d.ship.tier>m.rank()

func upgrade() -> void:
	if m.spend(450): d.ship.tier+=1
	crew()

func recruit(key: String,cost: int) -> void:
	if not d.crew.has(key) and m.spend(cost): d.crew[key]=1
	crew()

func science() -> void:
	screen("Enciclopédia científica",journal)
	line("%d destinos    ·    %d publicações    ·    %d bases" % [d.log.size(),d.reports,d.bases.size()],true)
	line("Os ambientes além do Sistema Solar são simulações fictícias. As órbitas das luas indicam o período ao redor do planeta.")
	for id: int in d.log:
		var body := Atlas.body(d.seed,id)
		if id>=16 and d.log[id]==body.name:
			option("Nomear descoberta   /   "+body.name,naming.bind(id))
		elif d.log[id]!=body.name:
			line(d.log[id],true)
		line(Atlas.report(body))
		if d.skills.has("Biologia") and d.sites.has("%d/0/0/sensor"%id):
			line("Biossinais    /    " + body.life,true)
		column.add_child(HSeparator.new())

func naming(id: int) -> void:
	page("Nomear descoberta",science)
	var edit:=LineEdit.new()
	edit.placeholder_text="Nome único de 2 a 24 caracteres"
	edit.max_length=24
	edit.custom_minimum_size.y=48
	column.add_child(edit)
	option("Registrar nome",func() -> void:
		if m.name_discovery(id,edit.text):
			DisplayServer.virtual_keyboard_hide()
			science()
		else:
			edit.text=""
			edit.placeholder_text="Nome já utilizado ou inválido."
	,true)
	edit.grab_focus()

func contracts() -> void:
	screen("Contratos científicos",journal)
	if d.step<8:
		line("O conselho libera contratos depois da certificação orbital.")
		return
	if not d.contract.is_empty():
		line("Ativo   /   %s em %s  •  300 cr" % [d.contract.label,Atlas.body(d.seed,d.contract.id).name])
		line("Se a área já estiver estudada, use o terminal Próxima região.")
		option("Encerrar contrato",set_contract.bind({}))
		return
	for i: int in range(3):
		var id := 1 + absi(hash([d.seed,d.reputation,i])) % (15 if d.step>=15 else (2 if d.step>=11 else 1))
		if not Atlas.body(d.seed,id).land: id = 1
		var offer := {"id":id,"action":["rock","sensor","relay"][i],"label":["Amostragem","Instalar sensor","Reparar antena"][i]}
		option("%s    /    %s    +300 cr" % [offer.label,Atlas.body(d.seed,id).name],set_contract.bind(offer))

func set_contract(offer: Dictionary) -> void:
	d.contract=offer
	contracts()

func engine() -> void:
	screen("Sala de máquinas    /    %d cr"%d.credits,close)
	line("Casco %d%%   •   Combustível %d%%" % [d.ship.hull,d.ship.fuel])
	option("Reabastecer   /   45 cr",service.bind(0)).disabled = d.ship.fuel>=100
	option("Reparar casco   /   55 cr",service.bind(1)).disabled = d.ship.hull>=100
	if d.skills.has("Engenharia"):
		option("Reparar com um minério",service.bind(2)).disabled=d.bag.ore<1 or d.ship.hull>=100
	option("Trabalhar um turno de manutenção   /   +35 cr",service.bind(3))

func service(kind: int) -> void:
	if kind==3:
		d.credits+=35
		d.elapsed+=6*3600
		d.vitals.sleep=maxf(0.,d.vitals.sleep-20.)
	elif kind==2 and d.bag.ore>0:
		d.bag.ore-=1
		d.ship.hull=100.
	elif m.spend(45 if kind==0 else 55):
		if kind==0: d.ship.fuel=100
		else: d.ship.hull=100.
	else: message="Faça um turno para obter créditos."
	engine()

func base() -> void:
	var home: Dictionary=d.bases[m.key()]
	var days := floori((d.elapsed-home.last)/3600.)
	if days>0:
		if home.modules.has("Energia"):
			home.power=100.
		if home.modules.has("Extração") and d.skills.has("Robótica"):
			home.ore+=mini(days,int(home.power/5.))
			home.power=maxf(0.,home.power-days*5.)
		home.last=d.elapsed
	screen("Estação de superfície",close)
	line("Energia %d%%    •    %d minérios    •    %d cr" % [home.power,d.bag.ore,d.credits])
	line("Módulos    /    "+", ".join(home.modules),true)
	option("Descansar e pressurizar o traje",support.bind("rest")).disabled=home.power<10.
	option("Manutenção   /   20 cr",support.bind("power")).disabled=home.power>=100
	if home.ore>0: option("Recolher minério    /    %d"%home.ore,support.bind("ore"))
	for id: String in MODULES:
		if not home.modules.has(id):
			option("Construir "+id+"    /    1 minério + 45 cr",support.bind(id)).disabled = d.bag.ore<1 or d.credits<45
		elif id=="Laboratório": option("Analisar amostra",interact.emit.bind("lab"))
		elif id=="Comunicações": option("Contratos",contracts)
		elif id=="Hangar": option("Rover",toggle_rover)
		elif id=="Comando": option("Centro de comando",journal)
		elif id=="Depósito": option("Guardar um minério",support.bind("deposit")).disabled=d.bag.ore<1
		elif id=="Estufa" or id=="Enfermaria" or id=="Suporte de vida":
			option("Operar "+id,support.bind("use"+id)).disabled=home.power<5.

func support(id: String) -> void:
	var home: Dictionary=d.bases[m.key()]
	match id:
		"rest":
			home.power-=10.
			for attr: String in ["oxygen","sleep","power"]: d.vitals[attr]=100.
			d.vitals.fatigue=0.
			d.storm=0.
		"power":
			if m.spend(20): home.power=100.
			else: message="Créditos insuficientes."
		"ore":
			if m.weight(d.bag)<=20. and home.ore>0:
				home.ore-=1
				d.bag.ore+=1
		"deposit":
			home.ore+=1
			d.bag.ore-=1
		"useEstufa","useEnfermaria","useSuporte de vida":
			home.power-=5.
			d.vitals[{"useEstufa":"food","useEnfermaria":"health","useSuporte de vida":"water"}[id]]=100.
		_:
			if d.bag.ore>0 and m.spend(45):
				d.bag.ore-=1
				home.modules.append(id)
	base()

func chart() -> void:
	course = m.target() if m.chapter()!=10 and d.world!=m.target() else d.world
	routes(course)

func routes(id: int) -> void:
	course=id
	var b := Atlas.body(d.seed,id)
	b.name=d.log.get(id,b.name)
	screen("Rotas   /   "+b.system,journal)
	var map := FlightChart.new()
	map.custom_minimum_size.y = 57
	map.current=d.world
	map.selected=id
	var start := 0 if id<16 else id-(id-16)%6
	for i: int in range(start,start+(16 if start==0 else 6)): map.worlds.append(i)
	map.picked.connect(routes)
	column.add_child(map)
	line(Atlas.report(b))
	var cost := m.fuel(id)
	line("Voo estimado %d h    ·    Combustível %d / %d    ·    Casco %d%%" % [cost,cost,d.ship.fuel,d.ship.hull],true)
	if d.room=="ship" and d.pos.distance_to(Vector2(640,283))<=104.:
		if d.world!=id:
			if m.allowed(id):
				option("Iniciar viagem" if d.ship.fuel>=cost and d.ship.hull>=15. else "Reabasteça ou repare na sala de máquinas",transfer_to.emit.bind(id),true).disabled=d.ship.fuel<cost or d.ship.hull<15.
			else: line("Destino ainda não autorizado pelo comando.")
		if d.skills.has("Astronomia") and not d.log.has(id) and m.allowed(id):
			option("Sondagem remota   /   20 cr",probe.bind(id))
	elif d.room=="ship":
		option("Ir até a ponte para voar",navigate.emit.bind("bridge"),true)
	else: line("Para viajar, vá à ponte da nave.")
	if m.chapter()!=10 and d.step>=8:
		option("Objetivo   /   "+Atlas.body(d.seed,m.target()).name,routes.bind(m.target()),true)
	option("Sistema Solar",routes.bind(0))
	if d.step>=20:
		var sys := maxi(0,floori((id-16)/6.))
		var row := HBoxContainer.new()
		column.add_child(row)
		for pair: Array in [["‹ Galáxia",-128],["‹ Sistema",-1],["Sistema ›",1],["Galáxia ›",128]]:
			var btn := action(pair[0],routes.bind(16+posmod(sys+pair[1],8192)*6))
			btn.size_flags_horizontal = SIZE_EXPAND_FILL
			row.add_child(btn)
		option("Abrir sistema   /   "+Atlas.system_name(sys),routes.bind(16+sys*6))
	for other: int in map.worlds:
		var info := Atlas.body(d.seed,other)
		option(d.log.get(other,info.name) + "    /    "+info.terrain,routes.bind(other),id==other)

func probe(id: int) -> void:
	if not d.log.has(id) and m.spend(20):
		d.log[id]=Atlas.body(d.seed,id).name
		d.xp+=8
		message="Espectro registrado."
	else: message="Sem créditos para a sonda."
	routes(id)
