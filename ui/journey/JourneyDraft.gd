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
