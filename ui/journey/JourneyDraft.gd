class_name SiderionJourneyDraft
extends RefCounted

const NAME_LIMIT: int = 24
const GENDERS: PackedStringArray = ["Masculino", "Feminino"]

var given_name: String
var surname: String
var country_index: int = -1
var gender_index: int = -1
var submitted_identity: Dictionary[StringName, String] = {}
var difficulty_id: StringName = SiderionDifficultyDefinition.DEFAULT_ID
var submitted_difficulty_id: StringName
var confirmed_base_model: StringName

var _model_hair: Dictionary[StringName, Dictionary] = {}

var _disallowed: RegEx = RegEx.create_from_string("[^\\p{L}\\p{M} '’\\-‐‑]")
var _letter: RegEx = RegEx.create_from_string("\\p{L}")
var _spaces: RegEx = RegEx.create_from_string(" +")


func filter_name(value: String) -> String:
	return _disallowed.sub(value.replace("\u00a0", " "), "", true).left(NAME_LIMIT)


func clean_name(value: String) -> String:
	return _spaces.sub(filter_name(value), " ", true).strip_edges()


func valid_name(value: String) -> bool:
	var clean: String = clean_name(value)
	return _letter.search(clean) != null and " '’-‐‑".find(clean[0]) == -1 \
		and " '’-‐‑".find(clean[-1]) == -1


func country_name() -> String:
	return SiderionCountryCatalog.COUNTRIES[country_index][1] if _valid_country() else ""


func gender() -> String:
	return GENDERS[gender_index] if gender_index >= 0 and gender_index < GENDERS.size() else ""


func complete() -> bool:
	return valid_name(given_name) and valid_name(surname) and _valid_country() and not gender().is_empty()


func submit() -> bool:
	given_name = clean_name(given_name)
	surname = clean_name(surname)
	submitted_identity.clear()
	if not complete():
		return false
	if confirmed_base_model != base_model_id():
		confirmed_base_model = &""
	submitted_identity = {
		&"given_name": given_name,
		&"surname": surname,
		&"country_code": SiderionCountryCatalog.COUNTRIES[country_index][0],
		&"gender": gender()
	}
	return true


func _valid_country() -> bool:
	return country_index >= 0 and country_index < SiderionCountryCatalog.COUNTRIES.size()


func select_difficulty(id: StringName) -> void:
	if SiderionDifficultyDefinition.IDS.has(id) and difficulty_id != id:
		difficulty_id = id
		submitted_difficulty_id = &""


func submit_difficulty() -> bool:
	if not SiderionDifficultyDefinition.IDS.has(difficulty_id):
		return false
	submitted_difficulty_id = difficulty_id
	return true


func base_model_id() -> StringName:
	return &"female" if gender_index == 1 else &"male"


func select_base_model(id: StringName) -> void:
	var index: int = SiderionCharacterModelDefinition.IDS.find(id)
	if index < 0 or index == gender_index:
		return
	gender_index = index
	confirmed_base_model = &""
	if not submitted_identity.is_empty():
		submitted_identity[&"gender"] = gender()


func confirm_base_model() -> bool:
	if not complete():
		return false
	confirmed_base_model = base_model_id()
	return true

func hair_choice(model_id: StringName) -> Dictionary:
	return _model_hair.get(model_id, {
		&"model_id": model_id,
		&"style_id": SiderionHairCatalog.ORIGINAL,
		&"rgb": Color.BLACK,
		&"hex": "#000000",
		&"edited": false,
		&"confirmed": false,
	}).duplicate()


func update_hair(model_id: StringName, style_id: StringName, tint: Color, edited: bool) -> void:
	if model_id != base_model_id():
		return
	if SiderionHairCatalog.resolve(model_id, style_id).id != style_id:
		return
	var previous: Dictionary = hair_choice(model_id)
	var rgb: Color = Color8(tint.r8, tint.g8, tint.b8, 255)
	var identical: bool = previous[&"style_id"] == style_id and previous[&"rgb"] == rgb
	_model_hair[model_id] = {
		&"model_id": model_id,
		&"style_id": style_id,
		&"rgb": rgb,
		&"hex": "#" + rgb.to_html(false).to_upper(),
		&"edited": edited,
		&"confirmed": identical and bool(previous[&"confirmed"]),
	}


func confirm_hair(model_id: StringName) -> bool:
	if model_id != base_model_id() or confirmed_base_model != model_id or not _model_hair.has(model_id):
		return false
	_model_hair[model_id][&"confirmed"] = true
	return true


func ready_for_launch() -> bool:
	return complete() and confirmed_base_model == base_model_id() and bool(hair_choice(base_model_id()).confirmed) and submitted_difficulty_id == difficulty_id


func flight_profile() -> Dictionary:
	return {"name":clean_name(given_name) + " " + clean_name(surname), "gender":gender(),
		"identity":submitted_identity.duplicate(), "country":country_name(),"model":base_model_id(),
		"hair":hair_choice(base_model_id()), "level":SiderionDifficultyDefinition.IDS.find(difficulty_id),
		"difficulty":SiderionDifficultyDefinition.catalog()[SiderionDifficultyDefinition.IDS.find(difficulty_id)].title}
