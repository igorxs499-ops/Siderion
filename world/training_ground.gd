extends Node2D

@onready var _input_source: StageMovementInput = $MovementInput
@onready var _player: StagePlayer = $Depth/Player


func _physics_process(_delta: float) -> void:
	_player.requested_direction = _input_source.read_direction()
