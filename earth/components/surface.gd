extends TileMapLayer
## Camadas pintadas em ordem, com tiles de 32 × 24 no plano do terreno.

const ATLAS: Texture2D = preload("res://art/earth/surfaces.png")
const CELL: Vector2i = Vector2i(32, 24)
const MATERIAL_COUNT: int = 10

@export var fields: Array[Rect2i] = []
@export var materials: PackedInt32Array = PackedInt32Array()

static var _tiles: TileSet


func _ready() -> void:
	if _tiles == null:
		_tiles = _make_tiles()
	tile_set = _tiles
	for index: int in range(fields.size()):
		var field: Rect2i = fields[index]
		for y: int in range(field.position.y, field.end.y):
			for x: int in range(field.position.x, field.end.x):
				set_cell(Vector2i(x, y), 0, Vector2i(materials[index], (x * 5 + y * 3) & 3))


static func _make_tiles() -> TileSet:
	var result: TileSet = TileSet.new()
	result.tile_size = CELL
	var atlas_source: TileSetAtlasSource = TileSetAtlasSource.new()
	atlas_source.texture = ATLAS
	atlas_source.texture_region_size = CELL
	for material: int in range(MATERIAL_COUNT):
		for variant: int in range(4):
			atlas_source.create_tile(Vector2i(material, variant))
	result.add_source(atlas_source, 0)
	return result
