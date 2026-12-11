class_name StageMovementInput
extends Node
## Produz direção de movimento a partir das ações de teclado e do joystick.

@export var joystick: StageJoystick


func read_direction() -> Vector2:
	var keyboard: Vector2 = Input.get_vector(
		&"move_left", &"move_right", &"move_up", &"move_down"
	)
	var stick: Vector2 = joystick.direction if is_instance_valid(joystick) else Vector2.ZERO
	return stick if stick.length_squared() > keyboard.length_squared() else keyboard
