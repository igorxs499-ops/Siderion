extends SceneTree

const SCREEN: PackedScene = preload("res://ui/loading/LoadingScreen.tscn")
const DESTINATION: String = "res://earth/space_center.tscn"
const CONTEXT: PackedStringArray = ["res://earth/areas/headquarters.tscn"]


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	var screen: SiderionLoadingScreen = SCREEN.instantiate() as SiderionLoadingScreen
	screen.auto_start = false
	root.add_child(screen)
	current_scene = screen
	screen.begin("res://absent/loading_test.tscn")
	var retry: Button = screen.get_node("Canvas/Viewport/Readout/Retry") as Button
	if not _check(retry.visible and not retry.disabled and screen.real_progress == 0.0,
		"falha controlada sem troca de cena ou progresso falso"):
		return

	var orbit: SiderionOrbitProgress = screen.get_node("Canvas/Viewport/Readout/Line")
	var percentage: Label = screen.get_node("Canvas/Viewport/Readout/Percentage")
	var started_at: int = Time.get_ticks_msec()
	screen.begin(DESTINATION, CONTEXT)
	if not _check(orbit.fraction == 0.0 and percentage.text == "0%", "órbita começa em zero"):
		return
	var deadline: int = Time.get_ticks_msec() + 14000
	var previous: float = 0.0
	var previous_orbit: float = 0.0
	var saw_midpoint: bool = false
	while current_scene == screen and Time.get_ticks_msec() < deadline:
		await process_frame
		if not _check(screen.real_progress >= previous and screen.real_progress <= 1.0,
			"progresso real dentro do intervalo e monotônico"):
			return
		previous = screen.real_progress
		if not _check(orbit.fraction >= previous_orbit and orbit.fraction <= screen.real_progress,
			"órbita progride sem ultrapassar os recursos carregados"):
			return
		previous_orbit = orbit.fraction
		var elapsed: float = (Time.get_ticks_msec() - started_at) / 1000.0
		if elapsed >= 4.1 and elapsed <= 4.6 and orbit.fraction >= 0.42 and orbit.fraction <= 0.58:
			saw_midpoint = true

	if not _check(current_scene != null and current_scene.name == &"SpaceCenter"
		and screen.real_progress == 1.0, "chegada automática ao Centro Espacial"):
		return
	var wordmark: TextureRect = screen.get_node("Canvas/Viewport/Wordmark") as TextureRect
	if not _check(saw_midpoint and orbit.fraction == 1.0 and percentage.text == "100%"
		and Time.get_ticks_msec() - started_at >= 8000 and wordmark.modulate.a >= 0.99,
		"órbita passa pelo meio e chega a 100% em cerca de oito segundos"):
		return
	var player: StagePlayer = current_scene.get_node("Area").get_child(0).get_node("Depth/Player") as StagePlayer
	if not _check(player.position.is_equal_approx(Vector2(960, 917)),
		"chegada à recepção sem alteração da cena de destino"):
		return

	await create_timer(0.88).timeout
	if not _check(not is_instance_valid(screen), "liberação da tela após a transição"):
		return
	print("Abertura: órbita de 0% a 100% em oito segundos, carregamento real e transição verificados.")
	quit(0)


func _check(passed: bool, description: String) -> bool:
	if not passed:
		push_error("Falha: " + description)
		quit(1)
	return passed
