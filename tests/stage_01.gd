extends SceneTree

const TRAINING_GROUND: PackedScene = preload("res://world/training_ground.tscn")

var _failures: int = 0


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	var arena: Node2D = TRAINING_GROUND.instantiate() as Node2D
	root.add_child(arena)
	var depth: Node2D = arena.get_node("Depth") as Node2D
	var player: StagePlayer = depth.get_node("Player") as StagePlayer
	var crate: StaticBody2D = depth.get_node("BarrierCrate") as StaticBody2D
	var camera: Camera2D = player.get_node("Camera") as Camera2D
	var joystick: StageJoystick = arena.get_node("HUD/Interface/Joystick") as StageJoystick
	await process_frame
	await _steps(2)

	for index: int in range(8):
		var expected: Vector2 = Vector2.from_angle(index * TAU / 8.0)
		var actions: Array[StringName] = _keyboard_actions(expected)
		_place(player, Vector2(300, 880))
		for action: StringName in actions:
			Input.action_press(action)
		var start: Vector2 = player.position
		await _steps(19)
		for action: StringName in actions:
			Input.action_release(action)
		var displacement: Vector2 = player.position - start
		_check(displacement.normalized().dot(expected) > 0.999, "direção %d" % index)
		_check(absf(displacement.length() - player.speed * 19.0 / 60.0) < 0.5,
			"velocidade normalizada %d" % index)

	_place(player, Vector2(960, crate.position.y))
	Input.action_press(&"move_right")
	await _steps(85)
	Input.action_release(&"move_right")
	_check(player.position.x > 1070.0 and player.position.x < 1075.0
		and player.get_slide_collision_count() > 0, "bloqueio pelo caixote")
	await _steps(2)
	_check(player.velocity.is_zero_approx(), "fim de movimento ao soltar tecla")

	_place(player, Vector2(70, 890))
	Input.action_press(&"move_left")
	await _steps(60)
	Input.action_release(&"move_left")
	_check(player.position.x > 36.0 and player.position.x < 38.0, "limite físico oeste")
	await _steps(50)
	_check(camera.get_screen_center_position().x >= 0.0, "câmera dentro da arena")
	_check(camera.position_smoothing_enabled and camera.limit_right == 1920,
		"suavização e limites da câmera")
	_check(depth.y_sort_enabled and crate.get_parent() == player.get_parent(),
		"personagem e obstáculos na camada Y-sort")

	_place(player, Vector2(300, 880))
	var center: Vector2 = joystick.get_global_transform_with_canvas() * (joystick.size * 0.5)
	_touch(7, center, true)
	_check(joystick.direction.is_zero_approx(), "zona morta do joystick")
	_touch(9, center + Vector2(-32, 0), true)
	_drag(7, center + Vector2(130, -130))
	_check(joystick.direction.is_equal_approx(Vector2(1, -1).normalized()),
		"toque diagonal normalizado com arrasto fora do controle")
	_touch(9, center, false)
	var touch_start: Vector2 = player.position
	await _steps(19)
	_check(player.position.x > touch_start.x + 40.0 and player.position.y < touch_start.y - 40.0,
		"joystick move o personagem")
	_touch(7, center, false)
	await _steps(2)
	_check(joystick.direction.is_zero_approx() and player.velocity.is_zero_approx(),
		"soltar dedo zera movimento")
	_touch(7, center + Vector2(30.0, 0.0), true)
	_check(joystick.direction.x > 0.0 and joystick.direction.x < 1.0,
		"intensidade analógica parcial")
	joystick.notification(Node.NOTIFICATION_APPLICATION_FOCUS_OUT)
	_check(joystick.direction.is_zero_approx(), "perda de foco limpa o joystick")

	if _failures == 0:
		print("Etapa 01: testes de integração passaram.")
	quit(0 if _failures == 0 else 1)


func _keyboard_actions(direction: Vector2) -> Array[StringName]:
	var actions: Array[StringName] = []
	if absf(direction.x) > 0.1:
		actions.append(&"move_right" if direction.x > 0.0 else &"move_left")
	if absf(direction.y) > 0.1:
		actions.append(&"move_down" if direction.y > 0.0 else &"move_up")
	return actions


func _place(player: StagePlayer, point: Vector2) -> void:
	player.position = point
	player.reset_physics_interpolation()


func _steps(count: int) -> void:
	for step: int in range(count):
		await physics_frame


func _touch(index: int, point: Vector2, pressed: bool) -> void:
	var event: InputEventScreenTouch = InputEventScreenTouch.new()
	event.index = index
	event.position = point
	event.pressed = pressed
	root.push_input(event, true)


func _drag(index: int, point: Vector2) -> void:
	var event: InputEventScreenDrag = InputEventScreenDrag.new()
	event.index = index
	event.position = point
	root.push_input(event, true)


func _check(condition: bool, description: String) -> void:
	if not condition:
		push_error("Falha: " + description)
		_failures += 1
