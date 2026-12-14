extends SceneTree
## Usa uma nova jornada no perfil isolado do teste. Só limpa o slot que criou.
var game: SiderionExpedition
var slot: int
var failed := false

func _initialize() -> void:
	run.call_deferred()

func check(ok: bool,title: String) -> bool:
	if not ok:
		push_error(title)
		failed=true
		quit(1)
	return ok

func capture(tag: String) -> void:
	if not OS.get_cmdline_user_args().has("--capture"): return
	await create_timer(0.3).timeout
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png("/workspace/work/exp/"+tag+".png")

func touch(at: Vector2) -> void:
	for state: bool in [true,false]:
		var event:=InputEventScreenTouch.new()
		event.pressed=state
		event.position=at
		event.index=3
		root.push_input(event,true)

func run() -> void:
	root.size=Vector2i(960,540)
	var menu: SiderionMainMenu=load("res://ui/menu/MainMenu.tscn").instantiate()
	root.add_child(menu)
	current_scene=menu
	menu._open_play_menu()
	var draft:=menu._journey_draft
	draft.given_name="Ana"
	draft.surname="Silva"
	draft.country_index=30
	draft.gender_index=1
	menu._open_journey()
	var step:=menu._journey
	step._confirm()
	step._confirm()
	await create_timer(0.27).timeout
	var appearance:=step._appearance
	appearance._confirm()
	await create_timer(0.3).timeout
	(appearance.find_child("ConfirmHair",true,false) as Button).pressed.emit()
	await process_frame
	if not check(draft.ready_for_launch(),"Rascunho incompleto"): return
	step._confirm()
	await create_timer(0.3).timeout
	if not check(step._summary.visible,"Confirmação"):return
	await capture("confirm")
	step._confirm()
	await process_frame
	await process_frame
	game=current_scene as SiderionExpedition
	if not check(game!=null,"Falha ao abrir campanha"):return
	slot=game.data.slot
	await capture("earth")
	await process_frame
	touch(Vector2(731,34))
	await process_frame
	if not check(game.desk.visible,"Toque em Diário"):return
	await capture("journal")
	game.desk.close()
	for page: String in ["inventory","chart","contracts","crew","career","science"]:
		game.desk.call(page)
		await process_frame
		game.desk.close()
	game.jump()
	game.toggle_run()
	for task: Array in FlightStory.TASKS:
		for attempt: int in range(8):
			await process_frame
			var code:=game.m.goal()
			if not check(game.chart.points.has(code),"Falta destino "+code): return
			if game.player.position.distance_to(game.chart.points[code])>=98.:
				game.navigate(code)
				for frame: int in range(460):
					await physics_frame
					if game.route.is_empty():break
			if not check(game.player.position.distance_to(game.chart.points[code])<101.,"Bloqueio em %s %s %s"%[code,game.player.position,game.route]): return
			if code=="gate" and task[2]!="gate":
				touch(game.use_button.get_global_rect().get_center())
				continue
			if code=="cave":
				touch(game.use_button.get_global_rect().get_center())
				continue
			if code=="bridge" and task[2]=="travel":
				touch(game.use_button.get_global_rect().get_center())
				if game.data.step==8:
					await capture("route")
					game.fly(1)
					game.cancel_flight()
					if not check(game.data.world==0 and game.transit==-1,"Cancelar viagem"):return
				if game.m.fuel(game.m.target())>game.data.ship.fuel:
					game.desk.service(0)
				game.desk.chart()
				await process_frame
				await process_frame
				var go: Button=game.desk.column.get_child(3)
				touch(go.get_global_rect().get_center())
				await process_frame
				if not check(game.transit>=0,"Iniciar viagem por toque"):return
				game.warp=100.
				while game.transit>=0: await process_frame
				game.desk.close()
				game.interact("bridge")
			else:
				if code=="base" and game.data.bag.ore<2:
					game.desk.trade("ore",40)
					game.desk.close()
				touch(game.use_button.get_global_rect().get_center())
			if game.data.step==5: await capture("ship-task")
			if not check(game.desk.visible,"Sem interação "+code):return
			var old: int=game.data.step
			await process_frame
			await process_frame
			var action_button: Button = game.desk.column.get_child(3 if code=="sim" else 2) as Button
			if action_button==null:
				for child: Node in game.desk.column.get_children():
					if child is Button:
						action_button=child
						break
			if not check(action_button!=null,"Botão "+code):return
			touch(action_button.get_global_rect().get_center())
			await process_frame
			if not check(game.data.step==old+1,"Etapa travou "+str(old)):return
			print("Etapa ",old+1," ",game.data.room," ",game.m.b.name)
			if game.desk.visible:game.desk.close()
			if old==9:await capture("moon")
			if old==12:
				game.desk.base()
				game.desk.close()
			break
	if not check(game.m.chapter()==10,"Final"):return
	game.leave()
	await scene_changed
	var restart:=current_scene as SiderionMainMenu
	restart._open_play_menu()
	restart._show_library(false)
	restart._resume(slot)
	await process_frame
	game=current_scene as SiderionExpedition
	if not check(game!=null and game.m.chapter()==10 and game.data.profile.name=="Ana Silva","Retomar"):return
	game.queue_free()
	await process_frame
	await create_timer(0.3).timeout
	OS.delay_msec(120)
	for suffix: String in [".sav",".bak"]:
		DirAccess.remove_absolute(ExpeditionArchive.PREFIX+str(slot)+suffix)
	print("Confirmação, navegação, campanha, retorno e retomada passaram.")
	quit()
