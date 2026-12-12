class_name SiderionHairCatalog
extends RefCounted

const ORIGINAL: StringName = &"original"
const MALE_NAMES: PackedStringArray = [
	"Buzz Cut", "Militar", "Degradê Baixo", "Degradê Médio", "Degradê Alto",
	"Undercut", "Slick Back", "Topete Clássico", "Topete Desconexo", "Quiff",
	"Middle Part", "Mod Cut", "Wolf Cut", "Flow", "Curtain",
	"Side Part", "Caesar", "French Crop", "Texturizado", "Messy",
	"Spiky", "Moicano Discreto", "Moicano", "Moicano Alto", "Faux Hawk",
	"Desarrumado", "Bagunçado", "Cacheado Curto", "Cacheado Médio", "Cacheado Longo",
	"Crespo Curto", "Crespo Médio", "Crespo Alto", "Afro Curto", "Afro Médio",
	"Afro Volumoso", "Dreads Curtos", "Dreads Médios", "Dreads Longos", "Tranças",
	"Tranças Curtas", "Tranças Médias", "Tranças Longas", "Coque", "Rabo de Cavalo",
	"Meio Preso", "Longo Liso", "Longo Ondulado", "Longo Desconexo", "Careca",
]
const CARD: Vector2 = Vector2(104, 92)
const CARD_COLUMNS: int = 8
const ART: String = "res://art/appearance/hair"


static func choices(model_id: StringName) -> Array[SiderionHairDefinition]:
	var entries: Array[SiderionHairDefinition] = []
	if not SiderionCharacterModelDefinition.IDS.has(model_id):
		return entries
	for index: int in range(1, 51):
		entries.append(_entry(model_id, index))
	return entries


static func resolve(model_id: StringName, style_id: StringName) -> SiderionHairDefinition:
	var id: String = String(style_id)
	if SiderionCharacterModelDefinition.IDS.has(model_id) and id.begins_with(String(model_id) + "_"):
		var number: String = id.get_slice("_", 1)
		if number.is_valid_int() and number.to_int() in range(1, 51):
			var entry: SiderionHairDefinition = _entry(model_id, number.to_int())
			if entry.id == style_id and entry.is_available():
				return entry
	return SiderionHairDefinition.new(ORIGINAL, "Cabelo original")


static func _entry(model_id: StringName, index: int) -> SiderionHairDefinition:
	var title: String = MALE_NAMES[index - 1] if model_id == &"male" else "Penteado %02d" % index
	var tile_origin: Vector2 = Vector2((index - 1) % CARD_COLUMNS, floori(float(index - 1) / CARD_COLUMNS)) * CARD
	var style: SiderionHairDefinition = SiderionHairDefinition.new(
		StringName("%s_%02d" % [model_id, index]), title, Rect2(tile_origin, CARD))
	if model_id == &"male" and index in [1, 50]:
		style.body_atlas_path = ART + "/male_scalp.webp"
		if index == 1:
			style.body_atlas_path = ART + "/male_buzz_base.webp"
			style.front_atlas_path = ART + "/male_buzz.webp"
			style.direction_size = Vector2(128, 106)
			style.anchors = PackedVector2Array([
				Vector2(73, 20), Vector2(86, 20), Vector2(100, 22), Vector2(88, 24),
				Vector2(72, 24), Vector2(70, 22), Vector2(60, 24), Vector2(77, 20),
			])
	return style
