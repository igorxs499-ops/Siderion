class_name EarthPortal
extends Area2D

signal entered(destination: StringName, marker: StringName)

@export var destination: StringName
@export var destination_marker: StringName
@export var footprint: Vector2 = Vector2(90.0, 30.0)


func _ready() -> void:
	var shape: RectangleShape2D = RectangleShape2D.new()
	shape.size = footprint
	var collider: CollisionShape2D = CollisionShape2D.new()
	collider.shape = shape
	add_child(collider)
	body_entered.connect(_body_entered)


func _body_entered(body: Node2D) -> void:
	if body is StagePlayer:
		entered.emit(destination, destination_marker)
