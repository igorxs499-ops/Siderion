class_name SiderionCharacterModelDefinition
extends RefCounted

const IDS: Array[StringName] = [&"male", &"female"]
const SIZE: Vector2 = Vector2(272.0, 720.0)
const FLOOR_Y: float = 704.0
const DIRECTIONS: int = 8
const ATLAS_COLUMNS: int = 4

var id: StringName
var frames: Array[Texture2D] = []


func _init(model_id: StringName) -> void:
	id = model_id
	var atlas: Texture2D = load(_atlas_path(id)) as Texture2D
	if atlas == null or atlas.get_size() != SIZE * Vector2(4.0, 2.0):
		return
	for index: int in range(DIRECTIONS):
		var frame: AtlasTexture = AtlasTexture.new()
		frame.atlas = atlas
		frame.region = Rect2(Vector2(index % ATLAS_COLUMNS, floori(float(index) / float(ATLAS_COLUMNS))) * SIZE, SIZE)
		frame.filter_clip = true
		frames.append(frame)


static func _atlas_path(model_id: StringName) -> String:
	return "res://art/appearance/%s_atlas.webp" % model_id


static func has_all_frames() -> bool:
	for model_id: StringName in IDS:
		if not ResourceLoader.exists(_atlas_path(model_id), "Texture2D"):
			return false
	return true
