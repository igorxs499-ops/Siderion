class_name SiderionHairDefinition
extends RefCounted

var id: StringName
var title: String
var thumbnail_region: Rect2
var body_atlas_path: String
var front_atlas_path: String
var rear_atlas_path: String
var anchors: PackedVector2Array
var direction_size: Vector2


func _init(style_id: StringName, caption: String, thumbnail: Rect2 = Rect2()) -> void:
	id = style_id
	title = caption
	thumbnail_region = thumbnail


func is_available() -> bool:
	if body_atlas_path.is_empty():
		return id == SiderionHairCatalog.ORIGINAL
	if not ResourceLoader.exists(body_atlas_path, "Texture2D"):
		return false
	if front_atlas_path.is_empty() and rear_atlas_path.is_empty():
		return true
	return anchors.size() == SiderionCharacterModelDefinition.DIRECTIONS and direction_size > Vector2.ZERO \
		and (front_atlas_path.is_empty() or ResourceLoader.exists(front_atlas_path, "Texture2D")) \
		and (rear_atlas_path.is_empty() or ResourceLoader.exists(rear_atlas_path, "Texture2D"))
