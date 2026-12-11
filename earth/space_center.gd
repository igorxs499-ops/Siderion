extends Node2D
## Uma área ativa. O jogador e a interface são mantidos entre carregamentos.

const AREA_PATHS: Dictionary[StringName, String] = {
	&"headquarters": "res://earth/areas/headquarters.tscn",
	&"campus": "res://earth/areas/campus.tscn",
	&"hangar": "res://earth/areas/hangar.tscn",
}

var _area: EarthZone
var _pending_travel: bool = false
@onready var _player: StagePlayer = $Player
@onready var _camera: StageFollowCamera = $Player/Camera
@onready var _input_source: StageMovementInput = $MovementInput
@onready var _area_slot: Node2D = $Area
@onready var _zone_title: Label = $HUD/Interface/Title/Text
@onready var _transition: ColorRect = $HUD/Interface/Transition


func _ready() -> void:
	_load_area(&"headquarters", &"campaign_start")


func _physics_process(_delta: float) -> void:
	_player.requested_direction = Vector2.ZERO if _pending_travel else _input_source.read_direction()


func _request_travel(destination: StringName, marker: StringName) -> void:
	if _pending_travel:
		return
	_pending_travel = true
	_transition.show()
	_travel.call_deferred(destination, marker)


func _travel(destination: StringName, marker: StringName) -> void:
	var reveal: Tween = create_tween()
	reveal.tween_property(_transition, "modulate:a", 1.0, 0.10).from(0.0)
	await reveal.finished
	_load_area(destination, marker)
	var uncover: Tween = create_tween()
	uncover.tween_property(_transition, "modulate:a", 0.0, 0.18)
	await uncover.finished
	_transition.hide()
	_pending_travel = false


func _load_area(destination: StringName, marker: StringName) -> void:
	var packed: PackedScene = load(AREA_PATHS[destination]) as PackedScene
	var next_area: EarthZone = packed.instantiate() as EarthZone
	_player.get_parent().remove_child(_player)
	if is_instance_valid(_area):
		_area_slot.remove_child(_area)
		_area.queue_free()
	_area = next_area
	_area_slot.add_child(_area)
	var arrival: Marker2D = _area.markers.get_node(NodePath(marker)) as Marker2D
	_player.position = _area.depth.to_local(arrival.global_position)
	_player.requested_direction = Vector2.ZERO
	_player.velocity = Vector2.ZERO
	_area.depth.add_child(_player)
	_player.reset_physics_interpolation()
	_camera.make_current()
	_camera.set_world_bounds(_area.bounds)
	for child: Node in _area.portals.get_children():
		var portal: EarthPortal = child as EarthPortal
		portal.entered.connect(_request_travel)
	_zone_title.text = "SIDÉRION   /   " + _area.display_name
