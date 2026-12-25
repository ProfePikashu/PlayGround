extends RefCounted
## Immutable reference definitions; player discoveries live separately in the native save.
const DATA_PATH := "res://data/catalogue/felids.json"
const STARTER_ID := "domestic_unknown"
const KINDS := ["domestic", "wild", "rare", "appearance"]
var entries: Array[Dictionary] = []
var by_id: Dictionary = {}
var sources: Dictionary = {}
var errors: PackedStringArray = []
var reference_wild_count := 0

func load_definitions() -> bool:
	entries.clear()
	by_id.clear()
	sources.clear()
	errors.clear()
	reference_wild_count = 0
	if not FileAccess.file_exists(DATA_PATH):
		errors.append("Catalogue JSON is unavailable.")
		return false
	var decoded = JSON.parse_string(FileAccess.get_file_as_string(DATA_PATH))
	if not decoded is Dictionary or int(decoded.get("schema_version", -1)) != 1:
		errors.append("Catalogue schema not recognized.")
		return false
	if not decoded.get("sources", {}) is Dictionary or not decoded.get("entries", []) is Array:
		errors.append("Invalid source or entry collection.")
		return false
	sources = decoded["sources"]
	for item in decoded["entries"]:
		if not item is Dictionary:
			errors.append("Non-object entry.")
			continue
		var id: String = str(item.get("id", ""))
		var kind: String = str(item.get("kind", ""))
		if id.is_empty() or by_id.has(id) or not KINDS.has(kind):
			errors.append("Duplicate/invalid ID or kind: " + id)
			continue
		if str(item.get("name", "")).is_empty() or str(item.get("name_es", "")).is_empty():
			errors.append("Missing display names: " + id)
			continue
		var refs = item.get("source_ids", [])
		if not refs is Array or refs.is_empty():
			errors.append("Missing source: " + id)
			continue
		var good := true
		for ref in refs:
			if not sources.has(ref):
				good = false
		if not good:
			errors.append("Unknown source: " + id)
			continue
		if kind == "wild" and str(item.get("scientific", "")).is_empty():
			errors.append("Missing wild scientific name: " + id)
			continue
		if item.get("availability", "reference") == "resident" and id != STARTER_ID:
			errors.append("Unsupported playable resident: " + id)
			continue
		if item.get("taxonomy", "") == "iucn2017":
			reference_wild_count += 1
		entries.append(item)
		by_id[id] = item
	if reference_wild_count != 40:
		errors.append("IUCN reference must have exactly 40 wild taxa.")
	if not by_id.has(STARTER_ID):
		errors.append("Starter domestic entry missing.")
	entries.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
		if str(a.id) == STARTER_ID: return str(b.id) != STARTER_ID
		if str(b.id) == STARTER_ID: return false
		var ak: int = KINDS.find(str(a.kind))
		var bk: int = KINDS.find(str(b.kind))
		if ak != bk: return ak < bk
		return str(a.name).nocasecmp_to(str(b.name)) < 0)
	return errors.is_empty()

func lookup(id: String) -> Dictionary:
	return by_id.get(id, {})

func normalize(text: String) -> String:
	var result := text.to_lower().strip_edges()
	for pair in [["á","a"],["é","e"],["í","i"],["ó","o"],["ú","u"],["ü","u"],["ñ","n"],["’","'"]]:
		result = result.replace(pair[0], pair[1])
	return result

func filtered(category: String, query: String, discovered: Dictionary) -> Array[Dictionary]:
	var result: Array[Dictionary] = []
	var words := normalize(query).split(" ", false)
	for entry in entries:
		var id: String = entry.id
		if category == "found" and not discovered.has(id):
			continue
		if category != "all" and category != "found" and entry.kind != category:
			continue
		var searchable := normalize("%s %s %s %s %s %s" % [entry.name, entry.name_es, entry.get("scientific",""), entry.group, entry.get("biome",""), " ".join(PackedStringArray(entry.get("aliases",[])))])
		var matches := true
		for word in words:
			if not searchable.contains(word):
				matches = false
				break
		if matches:
			result.append(entry)
	return result

func discovery_count(discovered: Dictionary) -> int:
	var count := 0
	for id in discovered:
		if by_id.has(id):
			count += 1
	return count
