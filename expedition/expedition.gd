class_name SiderionExpedition
extends Node2D

const T = preload("res://ui/journey/identity_theme.gd")
const Story = preload("res://expedition/story.gd")
const Life = preload("res://expedition/life_support.gd")
const POINTS := {
	"earth":{"lia":Vector2(633,310),"med":Vector2(337,316),"sim":Vector2(330,577),"scope":Vector2(929,312),"gate":Vector2(987,582),"bed":Vector2(601,693)},
	"ship":{"bridge":Vector2(640,283),"scope":Vector2(910,289),"engine":Vector2(363,300),"crew":Vector2(619,527),"gate":Vector2(954,536),"store":Vector2(304,673),"lab":Vector2(330,490),"med":Vector2(730,704),"bed":Vector2(1030,702)},
	"surface":{"gate":Vector2(630,287),"rock":Vector2(370,449),"sensor":Vector2(975,348),"relay":Vector2(309,663),"base":Vector2(903,625),"cave":Vector2(554,641),"region":Vector2(1171,485),"back":Vector2(116,428)},
	"cave":{"gate":Vector2(642,282),"archive":Vector2(962,607),"rock":Vector2(270,495)}}
var data: Dictionary
var m: FlightMission
var desk: FlightDesk
var hud: Control
var chart: FlightChart
var actions: Control
var status: Label
var hint: Label
var alert: Label
var alarm: AudioStreamPlayer
var use_button: Button
var run_button: Button
var running := false
var jump_clock := 0.
var jump_length := 0.6
var tick := 0.
var notice := 0.
var autosave := 0.
var route := PackedVector2Array()
var nearest := ""
var grid: AStarGrid2D
var preferences: SiderionSettingsMenu
var music: AudioStreamPlayer
var sound: AudioStreamPlayer
var transit := -1
var progress := 0.
var warp := 1.
var meter: ProgressBar
var marker := ""
var suit: FlightSuit
var light: ShaderMaterial
var wash: ColorRect
var settings: SiderionSettings
@onready var player: StagePlayer = $Depth/Player
@onready var sprite: Sprite2D = $Depth/Player/Sprite
@onready var stick: StageJoystick = $HUD/Interface/Joystick
@onready var motion: StageMovementInput = $MovementInput

func _ready() -> void:
	settings=get_node("/root/SettingsManager")
	m=FlightMission.new(data)
	_disable_back.call_deferred()
	_build_hud()
	sprite.hide()
	suit=FlightSuit.new()
	player.add_child(suit)
	wash=ColorRect.new()
	wash.mouse_filter=Control.MOUSE_FILTER_IGNORE
	$HUD.add_child(wash)
	$HUD.move_child(wash,0)
	wash.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	light=ShaderMaterial.new()
	light.shader=preload("res://expedition/light.gdshader")
	wash.material=light
	sound=AudioStreamPlayer.new()
	sound.bus="SFX"
	sound.volume_db=-11.
	sound.stream=preload("res://art/menu/confirm.wav")
	add_child(sound)
	alarm=AudioStreamPlayer.new()
	alarm.stream=preload("res://art/menu/select.wav")
	alarm.pitch_scale=0.6
	alarm.bus="Interface"
	alarm.volume_db=-9
	add_child(alarm)
	music=AudioStreamPlayer.new()
	music.bus="Music"
	music.volume_db=-16.
	music.stream=preload("res://art/loading/ambient.ogg")
	(music.stream as AudioStreamOggVorbis).loop=true
	add_child(music)
	music.play()
	refresh()
	if data.step==0: notify("Toque no objetivo para ir até Lia.
Use o botão à direita para conversar.")

func _disable_back() -> void:
	get_tree().quit_on_go_back=false

func _build_hud() -> void:
	hud=$HUD/Interface
	hud.theme=T.build()
	var panel := PanelContainer.new()
	hud.add_child(panel)
	panel.add_theme_stylebox_override("panel",T.box(Color("#060e19ed"),Color("#766448"),11,9))
	panel.position=Vector2(17,13)
	panel.size=Vector2(535,74)
	panel.mouse_filter=Control.MOUSE_FILTER_IGNORE
	var column := VBoxContainer.new()
	panel.add_child(column)
	column.mouse_filter=Control.MOUSE_FILTER_IGNORE
	status=T.label("",15,T.BOOK,T.IVORY)
	status.clip_text=true
	column.add_child(status)
	hint=T.label("",18,T.BOLD,T.GOLD)
	hint.clip_text=true
	column.add_child(hint)
	var target := FlightUI.Tap.new()
	hud.add_child(target)
	target.flat=true
	target.focus_mode=Control.FOCUS_NONE
	target.position=panel.position
	target.size=panel.size
	target.pressed.connect(func() -> void: navigate(m.goal()))
	chart=FlightChart.new()
	hud.add_child(chart)
	chart.walk.connect(navigate)
	chart.set_anchors_and_offsets_preset(Control.PRESET_TOP_RIGHT)
	chart.offset_left=-160
	chart.offset_right=-14
	chart.offset_top=13
	chart.offset_bottom=104
	var quick := VBoxContainer.new()
	hud.add_child(quick)
	quick.set_anchors_and_offsets_preset(Control.PRESET_TOP_RIGHT)
	quick.offset_left=-286
	quick.offset_right=-170
	quick.offset_top=13
	quick.add_child(FlightUI.action("Diário",desk_open,true))
	quick.add_child(FlightUI.action("Mochila",open_inventory))
	alert=T.label("",17,T.BOLD,T.GOLD)
	hud.add_child(alert)
	alert.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
	alert.add_theme_constant_override("outline_size",7)
	alert.add_theme_color_override("font_outline_color",Color("#060b14"))
	alert.set_anchors_and_offsets_preset(Control.PRESET_CENTER_BOTTOM)
	alert.offset_left=-235
	alert.offset_right=235
	alert.offset_top=-83
	alert.offset_bottom=-15
	alert.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	actions=VBoxContainer.new()
	hud.add_child(actions)
	use_button=FlightUI.action("Interagir",handle_near,true)
	use_button.custom_minimum_size.y=58
	actions.add_child(use_button)
	var row := HBoxContainer.new()
	actions.add_child(row)
	run_button=FlightUI.action("Correr",toggle_run)
	run_button.custom_minimum_size=Vector2(98,54)
	row.add_child(run_button)
	var jump_btn := FlightUI.action("Saltar",jump)
	jump_btn.custom_minimum_size=Vector2(98,54)
	row.add_child(jump_btn)
	desk=FlightDesk.new()
	$HUD.add_child(desk)
	desk.configure(m)
	desk.resume.connect(resume)
	desk.navigate.connect(navigate)
	desk.interact.connect(interact)
	desk.transfer_to.connect(fly)
	desk.settings.connect(open_settings)
	desk.leave.connect(leave)
	desk.visibility_changed.connect(func() -> void:
		hud.visible=not desk.visible
		if desk.visible:
			stick._reset()
			route.clear()
			player.requested_direction=Vector2.ZERO
	)
	get_viewport().size_changed.connect(fit)
	fit()

func fit() -> void:
	var left := bool(settings.read(&"left_handed"))
	actions.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_LEFT if left else Control.PRESET_BOTTOM_RIGHT)
	actions.offset_left=23 if left else -227
	actions.offset_right=227 if left else -23
	actions.offset_top=-146
	actions.offset_bottom=-26
	if OS.has_feature("android"):
		var safe := DisplayServer.get_display_safe_area()
		var extent := Vector2(DisplayServer.window_get_size())
		if safe.has_area() and extent.x>0 and extent.y>0:
			var ratio := get_viewport_rect().size/extent
			hud.offset_left=safe.position.x*ratio.x
			hud.offset_right=-maxf(0,extent.x-safe.end.x)*ratio.x
			hud.offset_top=safe.position.y*ratio.y
			hud.offset_bottom=-maxf(0,extent.y-safe.end.y)*ratio.y

func refresh() -> void:
	for node: Node in $Depth.get_children():
		if node!=player:
			$Depth.remove_child(node)
			node.queue_free()
	var sites: Dictionary=POINTS[data.room].duplicate()
	if data.room in ["surface","cave"]:
		var rng:=RandomNumberGenerator.new()
		rng.seed=hash([data.region,m.b.key,data.room])
		for id: String in sites:
			if id!="gate": sites[id]+=Vector2(rng.randi_range(-54,54),rng.randi_range(-34,34))
		if data.room=="surface" and data.region.x==0: sites.erase("back")
	marker=m.goal()
	chart.points=sites
	chart.destination=marker
	grid=AStarGrid2D.new()
	grid.region=Rect2i(1,16,78,34)
	grid.cell_size=Vector2(16,16)
	grid.diagonal_mode=AStarGrid2D.DIAGONAL_MODE_ONLY_IF_NO_OBSTACLES
	grid.update()
	for id: String in sites:
		var station:=FlightStation.new()
		station.setup(id,sites[id],id==marker,id=="base" and data.bases.has(m.key()))
		$Depth.add_child(station)
		var tile:=Vector2i((station.position/16.).round())
		grid.fill_solid_region(Rect2i(tile-Vector2i(3,2),Vector2i(7,5)),true)
	$Terrain.configure(m)
	light.set_shader_parameter("interior",data.room in ["earth","ship"])
	light.set_shader_parameter("underground",data.room=="cave")
	light.set_shader_parameter("atmosphere",Color("#ffb675") if data.room=="earth" or data.world==2 else Color("#779acd"))
	player.position=data.pos
	player.reset_physics_interpolation()
	$Depth/Player/Camera.reset_smoothing()
	route.clear()
	update_hud()

func update_hud() -> void:
	var v: Dictionary=data.vitals
	var place: String={"ship":"Órbita","surface":"Setor %d"%data.region.x,"earth":"Centro espacial","cave":"Subsolo"}[data.room]
	status.text="%s   /   %s     •     Saúde %d    O₂ %d    Energia %d    Traje %d"%[m.b.name,place,v.health,v.oxygen,v.power,v.suit]
	if bool(settings.read(&"fps_counter")): status.text+="   %d FPS"%Engine.get_frames_per_second()
	hint.text=("%02d    "%(m.chapter()+1) if m.chapter()<10 else "✦   ")+m.objective()
	chart.player=player.position
	chart.route=route
	chart.queue_redraw()
	nearest=""
	var radius:=100.
	for id: String in chart.points:
		var dist:=player.position.distance_to(chart.points[id])
		if dist<radius:
			nearest=id
			radius=dist
	use_button.text=FlightStation.ICONS.get(nearest,"Interagir")
	if notice<=0:
		alert.text=""
		if data.storm>0.: alert.text="Tempestade   /   %d s   •   Procure abrigo"%ceili(data.storm)
		elif minf(v.water,minf(v.food,minf(v.oxygen,v.power)))<20.: alert.text="Reservas críticas   /   Utilize a mochila ou retorne à nave"

func navigate(id: String) -> void:
	if desk.visible: desk.close()
	if not chart.points.has(id):
		desk_open()
		return
	var start:=Vector2i((player.position/16.).round())
	var end:=Vector2i(((chart.points[id]+Vector2(0,64))/16.).round())
	start=start.clamp(Vector2i(1,16),Vector2i(78,49))
	end=end.clamp(Vector2i(1,16),Vector2i(78,49))
	if player.position.distance_to(chart.points[id])<98:
		interact(id)
		return
	if grid.is_point_solid(start):
		# O personagem pode estar encostado em uma estação.
		var best := INF
		var free:=start
		for y: int in range(-4,5):
			for x: int in range(-5,6):
				var tile:=start+Vector2i(x,y)
				if grid.is_in_boundsv(tile) and not grid.is_point_solid(tile) and start.distance_to(tile)<best:
					free=tile
					best=start.distance_to(tile)
		start=free
	route=grid.get_point_path(start,end)
	if route.is_empty(): notify("Aproxime-se com o joystick.")

func _physics_process(delta: float) -> void:
	if desk.visible:
		player.requested_direction=Vector2.ZERO
		return
	var axis:=motion.read_direction()
	if axis.length()>0.1: route.clear()
	if not route.is_empty():
		if player.position.distance_to(route[0])<6.: route.remove_at(0)
		if not route.is_empty(): axis=player.position.direction_to(route[0])
	var v: Dictionary=data.vitals
	var sprint:=running or Input.is_key_pressed(KEY_SHIFT)
	var tired: bool=v.fatigue>85 or v.sleep<10 or v.stress>90
	var speed:=310. if sprint and not tired else (145. if tired else 205.)
	if data.rover and v.power>0.:
		speed=415.
		if axis!=Vector2.ZERO: v.power=maxf(0.,v.power-delta)
	player.speed=speed
	if data.room=="ship" and route.is_empty():
		axis=player.requested_direction.move_toward(axis,delta*4.6)
	player.requested_direction=axis
	player.position=player.position.clamp(Vector2(32,255),Vector2(1248,793))
	data.pos=player.position
	jump_clock=maxf(0.,jump_clock-delta)
	var jump_h:=sin(PI*jump_clock/jump_length)*36.
	suit.animate(axis,delta,jump_h,data.rover,v.suit<30)
	var event:=Life.cycle(data,m.b,delta,axis.length()>0.1,sprint)
	if not event.is_empty():
		alarm.play()
		notify(event)
	if v.health<=0.:
		data.credits=maxi(0,data.credits-80*(data.level+1))
		data.vitals=Life.NORMAL.duplicate()
		m.enter("ship" if data.step>=5 else "earth")
		refresh()
		notify("Resgate médico   •   Custos descontados")
	tick+=delta
	autosave+=delta
	notice-=delta
	if tick>0.1:
		tick=0.
		update_hud()
	if autosave>45.: save()

func _process(delta: float) -> void:
	var reduce:=bool(settings.read(&"reduce_motion"))
	wash.visible=bool(settings.read(&"flight_light"))
	wash.modulate.a=0.48 if settings.read(&"reduce_lights") else 1.0
	light.set_shader_parameter("window_center",$Depth/Player/Camera.get_screen_center_position())
	light.set_shader_parameter("extent",get_viewport_rect().size)
	light.set_shader_parameter("phase",0. if reduce else data.time)
	light.set_shader_parameter("storm",1. if data.storm>0 and data.room=="surface" and settings.read(&"atmosphere") else 0.)
	light.set_shader_parameter("reduce",reduce)
	if transit<0: return
	progress+=delta*warp
	meter.value=progress
	if progress>=meter.max_value:
		var id:=transit
		transit=-1
		if m.voyage(id):
			refresh()
			if m.matches("travel"): story("travel")
			else: desk.close()
			save()
		else: desk.close()

func toggle_run() -> void:
	running=not running
	run_button.text="Andar" if running else "Correr"

func jump() -> void:
	if jump_clock>0 or data.vitals.power<1 or data.rover: return
	data.vitals.power-=0.6
	jump_length=clampf(0.62/sqrt(maxf(m.b.g,0.05)),0.45,1.8) if data.room=="surface" else 0.65
	jump_clock=jump_length

func notify(message: String) -> void:
	alert.text=message
	notice=4.

func desk_open() -> void:
	desk.journal()

func open_inventory() -> void:
	desk.inventory()

func handle_near() -> void:
	update_hud()
	if nearest.is_empty(): notify("Aproxime-se da estação ou toque no objetivo.")
	else: interact(nearest)

func interact(code: String) -> void:
	sound.play()
	if code=="bridge" and m.matches("travel"):
		story("travel")
		return
	if m.matches(code):
		story(code)
		return
	match code:
		"gate":
			match data.room:
				"earth":
					if data.step<5: notify("Conclua o treinamento primeiro.")
					else: switch_area("ship")
				"ship":
					if data.step<8: notify("Complete os procedimentos orbitais.")
					elif not m.b.land: notify("Pouso inviável • use o observatório.")
					elif data.world==0: switch_area("earth")
					else: switch_area("surface")
				"surface": switch_area("ship")
				"cave": switch_area("surface")
		"cave": switch_area("cave")
		"region","back":
			data.region.x=maxi(0,data.region.x+(1 if code=="region" else -1))
			switch_area("surface")
		"store": desk.cargo()
		"engine": desk.engine()
		"bridge": desk.chart()
		"crew": desk.crew()
		"bed","med":
			data.vitals=Life.NORMAL.duplicate()
			data.elapsed+=8*3600
			notify("Repouso concluído   /   Suporte de vida restaurado")
		"lia": desk.contracts()
		"sim": desk.career()
		"base":
			if data.bases.has(m.key()): desk.base()
			else:
				desk.page("Instalar abrigo",desk.close)
				desk.line("Consome dois minérios. A estação fica disponível nesta região.")
				desk.option("Construir",construct,true)
		_:
			var result:=m.work(code)
			desk.page(FlightStation.ICONS[code],desk.close)
			desk.line(result)
			desk.option("Concluir",desk.close,true)
			if data.room=="cave" and code=="rock": desk.line("O veio continua na região seguinte.")

func construct() -> void:
	var result:=m.work("base")
	if data.bases.has(m.key()): desk.base()
	else: desk.line(result)

func story(code: String) -> void:
	var task: Array=Story.TASKS[data.step]
	desk.page("%02d    /    %s"%[m.chapter()+1,Story.TITLES[m.chapter()]],desk.close)
	desk.line(task[3],true)
	if data.step==23:
		desk.line("O gravador foi devolvido à equipe resgatada." if data.choices.get(13)==0 else "Sem a equipe, só temos as coordenadas recuperadas.")
	if data.step==28:
		desk.line("A rede pública confirmou o sinal." if data.choices.get(7)==0 else "A frequência reservada está limpa.")
	desk.line(task[4])
	if task.size()>5:
		for answer: int in range(2): desk.option(task[5+answer],advance.bind(code,answer),answer==0)
	elif code=="sim":
		desk.option("Aumentar a potência da antena",func() -> void: desk.line("O ruído aumentou. Verifique a orientação."))
		desk.option("Alinhar com a estrela fixa",advance.bind(code,0))
	else:
		desk.option("Confirmar   ·   +75 cr",advance.bind(code,0),true)

func advance(code: String,answer: int) -> void:
	if not m.matches(code): return
	if code in ["base","rock","relay","sensor","scope","lab","archive"]:
		var result:=m.work(code)
		if code in ["base","rock","relay"] and not data.sites.has(m.key()+"/"+code):
			desk.close()
			notify(result)
			return
	var launch: bool=data.step==4
	if not m.finish(code,answer): return
	desk.close()
	refresh()
	save()
	if launch:
		desk.page("Aurora   /   Inserção orbital",desk.close)
		var view:=T.image(load("res://art/loading/orbit.webp"),Vector2(0,186))
		desk.column.add_child(view)
		desk.line("Lia • Separação confirmada. O azul ficou para trás. Bem-vindo à sua primeira órbita.")
		desk.option("Entrar no convés",desk.close,true)
	elif m.chapter()==10:
		desk.page("O Legado",desk.close)
		desk.line(Story.ending(data))
		desk.option("Continuar explorando",desk.close,true)
	else: notify("Registro atualizado    •    +75 cr    /    +50 XP")

func switch_area(room: String) -> void:
	m.enter(room)
	refresh()
	save()
	if not settings.read(&"reduce_motion"):
		create_tween().tween_property($Depth,"modulate:a",1.,0.32).from(0.)

func fly(id: int) -> void:
	transit=id
	progress=0.
	warp=1.
	desk.page("Piloto automático   /   "+FlightAtlas.body(data.seed,id).name,cancel_flight)
	desk.line("Transferência orbital   •   %d horas de missão"%m.fuel(id))
	var view:=T.image(load("res://art/menu/deep_field.webp"),Vector2(0,162))
	desk.column.add_child(view)
	meter=ProgressBar.new()
	meter.max_value=2.0+m.fuel(id)*0.07
	meter.step=0.01
	meter.add_theme_stylebox_override("fill",T.box(T.GOLD,T.GOLD,6,2))
	desk.column.add_child(meter)
	desk.option("Acelerar tempo   × 4",func() -> void: warp=4.)
	desk.option("Interromper voo",cancel_flight)

func cancel_flight() -> void:
	transit=-1
	desk.chart()

func resume() -> void:
	if marker!=m.goal() or data.room=="surface": refresh()
	update_hud()

func open_settings() -> void:
	preferences=preload("res://ui/settings/SettingsMenu.tscn").instantiate()
	$HUD.add_child(preferences)
	desk.set_process_unhandled_key_input(false)
	preferences.closed.connect(close_settings)

func close_settings() -> void:
	preferences.queue_free()
	preferences=null
	desk.set_process_unhandled_key_input(true)
	fit()

func save(force:=false) -> bool:
	autosave=0.
	if not force and not settings.read(&"autosave"): return true
	data.pos=player.position
	var ok:=ExpeditionArchive.save(data)
	if not ok: notify("Erro ao salvar • verifique o espaço livre.")
	return ok

func leave() -> void:
	if save(true):
		get_tree().change_scene_to_file("res://ui/menu/MainMenu.tscn")
	else: desk.line("Não foi possível salvar. A partida continua aberta.")

func _exit_tree() -> void:
	if alarm: alarm.stop()
	if sound: sound.stop()
	if music: music.stop()

func _notification(what: int) -> void:
	if not is_node_ready() or m==null: return
	if what in [NOTIFICATION_APPLICATION_PAUSED,NOTIFICATION_WM_CLOSE_REQUEST,NOTIFICATION_APPLICATION_FOCUS_OUT]:
		save()
	elif what==NOTIFICATION_WM_GO_BACK_REQUEST:
		if is_instance_valid(preferences): preferences.request_back()
		elif desk.visible: desk.go_back()
		else: desk_open()

func _unhandled_key_input(event: InputEvent) -> void:
	if desk.visible: return
	if event is InputEventKey and event.pressed and not event.echo:
		match event.keycode:
			KEY_SPACE: jump()
			KEY_E,KEY_ENTER: handle_near()
			KEY_ESCAPE,KEY_TAB: desk_open()
			KEY_I: open_inventory()
			KEY_M: desk.chart()
