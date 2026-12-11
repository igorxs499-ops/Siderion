extends SceneTree

const CENTER: PackedScene = preload("res://earth/space_center.tscn")
const ARRIVAL_TOLERANCE: float = 4.0

var _game: Node2D
var _slot: Node2D
var _player: StagePlayer


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	_game = CENTER.instantiate() as Node2D
	root.add_child(_game)
	_slot = _game.get_node("Area") as Node2D
	_player = _zone().depth.get_node("Player") as StagePlayer
	await physics_frame
	if not _check(_player.position.is_equal_approx(Vector2(960, 917)), "início na recepção"):
		return
	var camera: StageFollowCamera = _player.get_node("Camera") as StageFollowCamera
	if not _check(camera.zoom.is_equal_approx(Vector2(1.25, 1.25)), "zoom aprovado"):
		return

	var hq_routes: Dictionary[String, PackedVector2Array] = {
		"corredor": PackedVector2Array([Vector2(1080, 917), Vector2(1080, 734), Vector2(960, 734), Vector2(960, 558)]),
		"laboratório": PackedVector2Array([Vector2(960, 412), Vector2(960, 558)]),
		"controle de missões": PackedVector2Array([Vector2(400, 558), Vector2(400, 407), Vector2(400, 558)]),
		"alojamentos": PackedVector2Array([Vector2(400, 734), Vector2(400, 558)]),
		"treinamento": PackedVector2Array([Vector2(1520, 558), Vector2(1520, 403), Vector2(1520, 558)]),
		"refeitório": PackedVector2Array([Vector2(1520, 748), Vector2(1520, 558)]),
		"volta à recepção": PackedVector2Array([Vector2(960, 558), Vector2(960, 734), Vector2(1080, 734), Vector2(1080, 902), Vector2(960, 902), Vector2(960, 1007)]),
	}
	for route: String in hq_routes:
		if not _check(await _walk(hq_routes[route]), route):
			return
	if not _check(await _cross(&"move_down", "Campus"), "recepção → campus"):
		return
	if not _check(camera.limit_right == 2496 and camera.limit_bottom == 1584
		and camera.zoom.is_equal_approx(Vector2(1.25, 1.25)), "limites e zoom do campus"):
		return

	var campus_routes: Dictionary[String, PackedVector2Array] = {
		"estacionamento e via interna": PackedVector2Array([Vector2(512, 907), Vector2(798, 907), Vector2(798, 1222), Vector2(510, 1222), Vector2(798, 1222), Vector2(798, 907)]),
		"jardim": PackedVector2Array([Vector2(1420, 907), Vector2(1420, 1265), Vector2(1420, 907)]),
		"portão de segurança": PackedVector2Array([Vector2(1140, 907), Vector2(1140, 1440), Vector2(1177, 1440), Vector2(1177, 1500), Vector2(1177, 1440), Vector2(1140, 1440), Vector2(1140, 907)]),
		"plataforma": PackedVector2Array([Vector2(2085, 907), Vector2(2085, 493), Vector2(2085, 907)]),
		"acesso do hangar": PackedVector2Array([Vector2(1344, 907), Vector2(1344, 724)]),
	}
	for route: String in campus_routes:
		if not _check(await _walk(campus_routes[route]), route):
			return

	if not _check(await _cross(&"move_up", "Hangar"), "campus → hangar"):
		return
	if not _check(await _walk(PackedVector2Array([Vector2(960, 655), Vector2(960, 932)])),
		"área técnica do hangar"):
		return
	if not _check(await _cross(&"move_down", "Campus"), "hangar → campus"):
		return
	if not _check(await _walk(PackedVector2Array([Vector2(1344, 896), Vector2(512, 896), Vector2(512, 724)])),
		"retorno entre prédios"):
		return
	if not _check(await _cross(&"move_up", "Headquarters"), "campus → recepção"):
		return

	# A parede sul tem saída apenas no centro; fora dela deve bloquear.
	if not _check(await _walk(PackedVector2Array([Vector2(960, 920), Vector2(1080, 920), Vector2(1080, 736),
		Vector2(1075, 736), Vector2(1075, 681)])), "acesso ao trecho sólido do corredor"):
		return
	Input.action_press(&"move_up")
	for tick: int in range(35):
		await physics_frame
	Input.action_release(&"move_up")
	if not _check(_player.position.y >= 675.0 and _player.position.y <= 678.0,
		"colisão com parede interna"):
		return
	print("Etapa 02: rotas de exploração, trocas de área e colisões passaram.")
	quit(0)


func _zone() -> EarthZone:
	return _slot.get_child(0) as EarthZone


func _walk(waypoints: PackedVector2Array) -> bool:
	for point: Vector2 in waypoints:
		var ticks: int = 0
		while _player.position.distance_to(point) > ARRIVAL_TOLERANCE and ticks < 380:
			var delta: Vector2 = point - _player.position
			_set_action(&"move_right", delta.x > 2.9)
			_set_action(&"move_left", delta.x < -2.9)
			_set_action(&"move_down", delta.y > 2.9)
			_set_action(&"move_up", delta.y < -2.9)
			await physics_frame
			ticks += 1
		_clear_movement()
		if ticks >= 380:
			print("Trajeto bloqueado a partir de ", _player.position, " para ", point)
			return false
	return true


func _cross(action: StringName, expected_area: String) -> bool:
	Input.action_press(action)
	for tick: int in range(75):
		await physics_frame
		if _zone().name == expected_area:
			break
	Input.action_release(action)
	for tick: int in range(24):
		await physics_frame
	return _slot.get_child_count() == 1 and _zone().name == expected_area 		and _player.get_parent() == _zone().depth


func _set_action(action: StringName, pressed: bool) -> void:
	if pressed:
		Input.action_press(action)
	else:
		Input.action_release(action)


func _clear_movement() -> void:
	for action: StringName in [&"move_left", &"move_right", &"move_up", &"move_down"]:
		Input.action_release(action)


func _check(passed: bool, description: String) -> bool:
	if passed:
		print("OK: ", description)
	else:
		_clear_movement()
		push_error("Falha: " + description)
		quit(1)
	return passed
