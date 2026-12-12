class_name SiderionCharacterModelDefinition
extends RefCounted

const IDS: Array[StringName] = [&"male", &"female"]
const SIZE: Vector2 = Vector2(272.0, 720.0)
const FLOOR_Y: float = 704.0
const DIRECTIONS: int = 8

var id: StringName
var frames: Array[Texture2D] = []


func _init(model_id: StringName) -> void:
	id = model_id
	for index: int in range(DIRECTIONS):
		var path: String = frame_path(id, index)
		if ResourceLoader.exists(path, "Texture2D"):
			frames.append(load(path) as Texture2D)


static func frame_path(model_id: StringName, index: int) -> String:
	return "res://art/appearance/%s/%03d.webp" % [model_id, index * 45]


static func has_all_frames() -> bool:
	for model_id: StringName in IDS:
		for index: int in range(DIRECTIONS):
			if not ResourceLoader.exists(frame_path(model_id, index), "Texture2D"):
				return false
	return true
