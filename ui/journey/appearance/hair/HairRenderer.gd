class_name SiderionHairRenderer
extends RefCounted

const COLOR_SHADER: Shader = preload("res://ui/journey/appearance/hair/HairColor.gdshader")
const COLUMNS: int = SiderionCharacterModelDefinition.ATLAS_COLUMNS

var _model_id: StringName
var _style_id: StringName
var _base: TextureRect
var _rear: TextureRect
var _front: TextureRect
var _base_material: ShaderMaterial
var _hair_material: ShaderMaterial
var _base_frames: Array[Texture2D] = []
var _front_frames: Array[Texture2D] = []
var _rear_frames: Array[Texture2D] = []
var _style: SiderionHairDefinition
var _direction: int = 0


func _init(body: TextureRect, rear: TextureRect, front: TextureRect) -> void:
	_base = body
	_rear = rear
	_front = front
	_base_material = ShaderMaterial.new()
	_base_material.shader = COLOR_SHADER
	_base_material.set_shader_parameter("color_base", true)
	_hair_material = ShaderMaterial.new()
	_hair_material.shader = COLOR_SHADER
	_rear.material = _hair_material
	_front.material = _hair_material


func configure(model: StringName, style_id: StringName, color: Color, edited: bool) -> void:
	if model != _model_id or style_id != _style_id:
		_model_id = model
		_style_id = style_id
		_style = SiderionHairCatalog.resolve(model, style_id)
		_base_frames = _frames(_style.body_atlas_path, SiderionCharacterModelDefinition.SIZE)
		_front_frames = _frames(_style.front_atlas_path, _style.direction_size)
		_rear_frames = _frames(_style.rear_atlas_path, _style.direction_size)
		_base_material.set_shader_parameter("coverage", null)
	var color_original: bool = edited and _style.id == SiderionHairCatalog.ORIGINAL
	if color_original and _base_material.get_shader_parameter("coverage") == null:
		_base_material.set_shader_parameter("coverage", _texture(
			"%s/%s_mask.png" % [SiderionHairCatalog.ART, model]))
	_base.material = _base_material if color_original else null
	_base_material.set_shader_parameter("hair_color", color)
	_hair_material.set_shader_parameter("hair_color", color)


func show_direction(source: Texture2D, direction: int) -> void:
	_direction = direction
	_base.texture = _base_frames[direction] if not _base_frames.is_empty() else source
	_front.texture = _front_frames[direction] if not _front_frames.is_empty() else null
	_rear.texture = _rear_frames[direction] if not _rear_frames.is_empty() else null
	relayout()


func relayout() -> void:
	if _style == null or _style.anchors.size() != SiderionCharacterModelDefinition.DIRECTIONS:
		return
	var factor: float = _base.size.x / SiderionCharacterModelDefinition.SIZE.x
	for layer: TextureRect in [_rear, _front]:
		layer.position = _base.position + _style.anchors[_direction] * factor
		layer.size = _style.direction_size * factor


func _frames(path: String, dimensions: Vector2) -> Array[Texture2D]:
	var result: Array[Texture2D] = []
	var atlas: Texture2D = _texture(path)
	if atlas == null or atlas.get_size() != dimensions * Vector2(4, 2):
		return result
	for index: int in range(SiderionCharacterModelDefinition.DIRECTIONS):
		var frame: AtlasTexture = AtlasTexture.new()
		frame.atlas = atlas
		frame.region = Rect2(Vector2(index % COLUMNS, floori(float(index) / COLUMNS)) * dimensions, dimensions)
		frame.filter_clip = true
		result.append(frame)
	return result


func _texture(path: String) -> Texture2D:
	if path.is_empty() or not ResourceLoader.exists(path, "Texture2D"):
		return null
	return ResourceLoader.load(path, "Texture2D", ResourceLoader.CACHE_MODE_REUSE) as Texture2D
