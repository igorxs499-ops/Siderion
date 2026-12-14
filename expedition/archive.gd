class_name ExpeditionArchive
extends RefCounted
## Um arquivo por jornada. Nunca sobrescreve uma versão do futuro.
const VERSION := 1
const PREFIX := "user://flight_"
const MAX_SIZE := 8388608

static func slots() -> Array[int]:
	var result: Array[int] = []
	for file: String in DirAccess.get_files_at("user://"):
		if file.begins_with("flight_") and file.get_extension() in ["sav", "bak", "tmp"]:
			var id := file.trim_prefix("flight_").get_basename().to_int()
			if id > 0 and not result.has(id):
				result.append(id)
	result.sort()
	result.reverse()
	return result

static func next_slot() -> int:
	var ids := slots()
	return 1 if ids.is_empty() else ids.front() + 1

static func digest(bytes: PackedByteArray) -> PackedByteArray:
	var h := HashingContext.new()
	h.start(HashingContext.HASH_SHA256)
	h.update(bytes)
	return h.finish()

static func read_file(path: String, slot: int) -> Dictionary:
	var f := FileAccess.open(path, FileAccess.READ)
	if not f or f.get_length() < 40 or f.get_length() > MAX_SIZE:
		return {}
	if f.get_32() != VERSION:
		return {}
	var expected := f.get_buffer(32)
	var body := f.get_buffer(f.get_length() - 36)
	if digest(body) != expected:
		return {}
	var data: Variant = bytes_to_var(body)
	if not data is Dictionary or data.get("slot") != slot or not data.get("pos") is Vector2:
		return {}
	for k: String in ["profile","vitals","bag","sites","log","crew","skills","bases","choices","ship"]:
		if not data.get(k) is Dictionary:
			return {}
	if not data.has_all(["time","stamp","seed","world","room","step","level","credits","xp","mode","elapsed","reputation","region"]):
		return {}
	if not data.profile.has_all(["name","gender","country","hair","difficulty","model"]) or not data.bag.has_all(["food","water","patch","ore","sample"]):
		return {}
	return data

static func recover(slot: int) -> Dictionary:
	var base := PREFIX + str(slot)
	for ext: String in [".sav",".tmp",".bak"]:
		var data := read_file(base + ext, slot)
		if not data.is_empty():
			return data
	return {}

static func save(data: Dictionary) -> bool:
	var slot: int = data.slot
	var base := PREFIX + str(slot)
	var current := base + ".sav"
	var tmp := base + ".tmp"
	var old := FileAccess.open(current, FileAccess.READ)
	if old and old.get_length() >= 4 and old.get_32() > VERSION:
		return false
	old = null
	data.stamp = Time.get_datetime_string_from_system(false, true)
	var bytes := var_to_bytes(data)
	if bytes.size() + 36 > MAX_SIZE:
		return false
	var out := FileAccess.open(tmp, FileAccess.WRITE)
	if not out:
		return false
	out.store_32(VERSION)
	out.store_buffer(digest(bytes))
	out.store_buffer(bytes)
	out.flush()
	out.close()
	if read_file(tmp, slot).is_empty():
		return false
	# Preserva o último arquivo íntegro mesmo depois de recuperar um backup.
	if not read_file(current,slot).is_empty():
		if DirAccess.copy_absolute(current, base + ".previous") != OK or DirAccess.rename_absolute(base + ".previous",base + ".bak") != OK:
			return false
	return DirAccess.rename_absolute(tmp, current) == OK
