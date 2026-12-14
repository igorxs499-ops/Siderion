extends SceneTree

var failed := false

func check(ok: bool, title: String) -> void:
	if not ok:
		push_error(title)
		failed = true

func _initialize() -> void:
	for level: int in range(4):
		var draft := SiderionJourneyDraft.new()
		draft.given_name = "Luís"
		draft.surname = "Sá"
		draft.country_index = 0
		draft.gender_index = level%2
		draft.difficulty_id = SiderionDifficultyDefinition.IDS[level]
		draft.submit()
		draft.submit_difficulty()
		draft.confirm_base_model()
		draft.update_hair(draft.base_model_id(),SiderionHairCatalog.ORIGINAL,Color.BROWN,true)
		draft.confirm_hair(draft.base_model_id())
		var d := FlightMission.begin(draft.flight_profile(),"O Legado")
		var m := FlightMission.new(d)
		check(not m.allowed(1),"Terra")
		for task: Array in FlightStory.TASKS:
			if task[1] != d.room: m.enter(task[1])
			var a: String = task[2]
			if a=="travel":
				d.ship.fuel=100
				check(m.voyage(m.target()), "Viagem "+str(d.step))
				check(m.b.land, "Pouso")
			if a=="base" and d.bag.ore<2:
				check(m.spend(50),"Loja")
				d.bag.ore+=2
			m.work(a)
			check(m.finish(a,level%2 if task.size()>5 else 0),"Etapa %d %s"%[d.step,a])
		check(m.chapter()==10 and m.rank()==10 and d.bases.size()==2,"Progresso")
		check(not m.name_discovery(0,"Mundo") and not m.name_discovery(d.world,"Terra") and m.name_discovery(d.world,"Íris") and not m.name_discovery(d.world,"Êxodo"),"Nomenclatura")
		check(m.transfer("food",true) and m.transfer("food",false),"Carga")
		check(not m.transfer("ore",false),"Sem duplicação")
		m.enter("surface")
		d.vitals.suit = 12.
		LifeSupport.cycle(d,m.b,1.,true,true)
		check(d.vitals.oxygen<99.5 and m.consume("patch"),"Traje")
		check(ExpeditionArchive.save(d),"Gravar")
		var original: int = d.credits
		d.credits+=20
		check(ExpeditionArchive.save(d) and ExpeditionArchive.recover(d.slot).credits==original+20,"Reler")
		var path := ExpeditionArchive.PREFIX + str(d.slot)
		var f := FileAccess.open(path+".sav",FileAccess.WRITE)
		f.store_8(0)
		f.close()
		var restored := ExpeditionArchive.recover(d.slot)
		check(restored.credits==original and restored.profile.hair.rgb == d.profile.hair.rgb and restored.log==d.log,"Backup")
		for ext: String in [".sav",".bak"]:
			DirAccess.remove_absolute(path+ext)
	for i: int in range(FlightAtlas.LIMIT):
		var b := FlightAtlas.body(2345,i)
		check(b.id==i and b.g>0 and b.days>0 and b.temp>=-273,"Atlas")
		if i%137==0: check(b==FlightAtlas.body(2345,i),"Seed")
	print("Missões / níveis / persistência / 49.168 destinos: ",not failed)
	quit(1 if failed else 0)
