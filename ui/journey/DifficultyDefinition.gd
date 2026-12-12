class_name SiderionDifficultyDefinition
extends RefCounted

const DEFAULT_ID: StringName = &"astronaut"
const IDS: Array[StringName] = [&"explorer", DEFAULT_ID, &"veteran", &"beyond_limit"]

var id: StringName
var title: String
var summary: String
var description: String
var traits: PackedStringArray
var icon_region: Rect2
var illustration_path: String
var reserved_parameters: Dictionary[StringName, Variant] = {}


func _init(index: int, heading: String, abstract: String, detail: String,
		features: PackedStringArray) -> void:
	id = IDS[index]
	title = heading
	summary = abstract
	description = detail
	traits = features
	icon_region = Rect2((index + 1) * 48, 0, 48, 48)
	illustration_path = "res://art/difficulty/%s.webp" % id


static func catalog() -> Array[SiderionDifficultyDefinition]:
	return [
		SiderionDifficultyDefinition.new(0, "Explorador",
			"Experiência mais acessível, focada na descoberta.",
			"Uma jornada voltada à descoberta. Explore com mais tempo para aprender e planejar o próximo passo.", [
				"Maior disponibilidade de recursos.",
				"Menor consumo de oxigênio e energia.",
				"Missões mais acessíveis.",
				"Maior tolerância a erros.",
				"Exploração menos punitiva.",
			]),
		SiderionDifficultyDefinition.new(1, "Astronauta",
			"Experiência equilibrada e recomendada.",
			"Uma jornada equilibrada, que oferece um desafio autêntico sem comprometer a progressão, ideal para a primeira experiência em SIDÉRION.", [
				"Equilíbrio entre exploração e sobrevivência.",
				"Recursos em quantidade padrão.",
				"Progressão em ritmo natural.",
				"Desafios moderados e consistentes.",
				"Gerenciamento equilibrado dos equipamentos.",
			]),
		SiderionDifficultyDefinition.new(2, "Veterano",
			"Desafios mais exigentes e recursos mais limitados.",
			"Uma expedição mais exigente. O ambiente pressiona suas escolhas e a preparação passa a pesar em cada missão.", [
				"Recursos mais escassos.",
				"Maior consumo de suprimentos.",
				"Condições ambientais mais severas.",
				"Manutenção mais exigente dos equipamentos.",
				"Missões com consequências mais significativas.",
			]),
		SiderionDifficultyDefinition.new(3, "Além do Limite",
			"Experiência extremamente desafiadora.",
			"Uma jornada sob condições extremas, em que a escassez e as falhas exigem planejamento a cada expedição.", [
				"Escassez extrema de recursos.",
				"Sobrevivência altamente exigente.",
				"Fenômenos ambientais mais perigosos.",
				"Falhas críticas de equipamentos.",
				"Necessidade constante de planejamento.",
				"Consequências severas para decisões inadequadas.",
			]),
	]
