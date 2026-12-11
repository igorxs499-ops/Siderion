class_name StagePlayer
extends CharacterBody2D

@export_range(10.0, 500.0) var speed: float = 205.0

var requested_direction: Vector2 = Vector2.ZERO


func _physics_process(_delta: float) -> void:
	velocity = requested_direction.limit_length() * speed
	move_and_slide()
