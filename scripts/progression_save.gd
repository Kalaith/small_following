extends RefCounted
## Progression's save file: new game, the validation and migration of older
## schemas, and how saved state reaches progression. Progression owns the
## numbers; the shared toolkit's JsonSave owns the file (staged writes, backup
## recovery, damaged files kept as .corrupt, newer versions left untouched).
const Balance = preload("res://addons/hatchery/core/balance.gd")
const JsonSave = preload("res://addons/hatchery/storage/json_save.gd")

## Weak, because progression holds this helper; a strong pair would never be freed.
var _owner: WeakRef
var progression: RefCounted:
	get:
		return _owner.get_ref()
var _file: JsonSave


func _init(owner_progression: RefCounted) -> void:
	_owner = weakref(owner_progression)
	# Method callables, not lambdas: a lambda would hold this helper strongly
	# from its own file and never be freed.
	_file = JsonSave.new("", owner_progression.SAVE_VERSION, _accepts)
	_file.schema_key = "schema_version"
	_file.noun = "progression"
	_file.migrate = _migrated


func _accepts(data: Dictionary) -> bool:
	return not validated(data).is_empty()


## Every older schema is brought up to date by validation itself; one it
## rejects keeps its old version, so the file reads as damaged.
func _migrated(data: Dictionary) -> Dictionary:
	var current: Dictionary = validated(data)
	return current if not current.is_empty() else data


## The file, following progression's current path and persistence switch.
func file() -> JsonSave:
	_file.path = progression.save_path
	_file.enabled = progression.save_enabled
	return _file


## Replaces progression with a fresh first-round village save. The old save is
## first copied to `.previous`, which ordinary saves never rotate, so it outlives
## the next rounds' writes. A failed copy or write changes nothing.
func start_new_game() -> bool:
	progression.last_error = ""
	if not keep_copy():
		return false
	var fresh: Dictionary = {"schema_version": progression.SAVE_VERSION, "coins": 0, "total_recruits": 0, "available_recruits": 0, "round_number": 1, "purchased": {}, "encounter_stage": 0, "fair_stage": 0, "uni_stage": 0, "uni_loadout": [], "market_guildmaster_won": false, "rose_king_won": false, "abbey_pope_won": false, "ending_leaders": [], "active_area": "bramblewick", "level_select_unlocked": false, "furthest_area": 0}
	if not write(fresh):
		return false
	apply(fresh)
	return true


## Copies the save to `.previous` before something replaces it outright.
func keep_copy() -> bool:
	if not file().writes_blocked and not _file.keep_previous():
		return progression._fail("Cannot keep a copy of the current save, so it was not replaced.")
	return true


func save() -> bool:
	return write(snapshot())


func load_file() -> bool:
	progression.last_error = ""
	var data: Dictionary = file().load_data()
	if not data.is_empty():
		apply(validated(data))
		progression.last_error = _file.last_error
		return true
	if _file.last_error.is_empty():
		return true
	if not _file.writes_blocked:
		# Start clean in memory; the damaged file is kept as .corrupt on the first save.
		apply({"coins": 0, "total_recruits": 0, "available_recruits": 0, "round_number": 1, "purchased": {}})
	return progression._fail(_file.last_error)


func snapshot() -> Dictionary:
	return {"schema_version": progression.SAVE_VERSION, "coins": progression.coins, "total_recruits": progression.total_recruits, "available_recruits": progression.available_recruits, "round_number": progression.round_number, "purchased": progression.purchased.duplicate(true), "encounter_stage": progression.encounter_stage, "fair_stage": progression.fair_stage, "uni_stage": progression.uni_stage, "uni_loadout": progression.uni_loadout.duplicate(), "market_guildmaster_won": progression.market_guildmaster_won, "rose_king_won": progression.rose_king_won, "abbey_pope_won": progression.abbey_pope_won, "ending_leaders": progression.ending_leaders.duplicate(), "active_area": progression.active_area, "level_select_unlocked": progression.level_select_unlocked, "furthest_area": progression.furthest_area}


func apply(state: Dictionary) -> void:
	var next_area: String = str(state.get("active_area", "bramblewick"))
	if next_area != progression.active_area:
		progression.active_area = next_area
		progression.catalog = progression.catalog_for_area(progression.active_area)
	progression.level_select_unlocked = bool(state.get("level_select_unlocked", false))
	progression.furthest_area = int(state.get("furthest_area", 0))
	progression.encounter_stage = int(state.get("encounter_stage", 0))
	progression.fair_stage = int(state.get("fair_stage", 0))
	progression.uni_stage = int(state.get("uni_stage", 0))
	progression.uni_loadout.assign(state.get("uni_loadout", []))
	progression.rose_king_won = bool(state.get("rose_king_won", false))
	progression.abbey_pope_won = bool(state.get("abbey_pope_won", false))
	progression.market_guildmaster_won = bool(state.get("market_guildmaster_won", false))
	progression.ending_leaders.assign(state.get("ending_leaders", []))
	progression.coins = int(state.coins)
	progression.total_recruits = int(state.total_recruits)
	progression.available_recruits = int(state.available_recruits)
	progression.round_number = int(state.round_number)
	progression.purchased = state.purchased.duplicate(true)


## The save in today's shape, or {} when it is damaged. Content may change
## between versions, so an inscription that no longer exists is dropped, a rank
## past today's limit is lowered, and areas already reached are never re-checked.
func validated(raw: Variant) -> Dictionary:
	if not raw is Dictionary or not progression._integer_between(raw.get("schema_version"), 1, progression.SAVE_VERSION):
		return {}
	var schema: int = int(raw.schema_version)
	for key in ["coins", "total_recruits"]:
		if not progression._integer_between(raw.get(key), 0, progression.MAX_COUNTER):
			return {}
	if schema >= 3 and not progression._integer_between(raw.get("available_recruits"), 0, int(raw.total_recruits)):
		return {}
	if not progression._integer_between(raw.get("round_number"), 1, progression.MAX_COUNTER) or not raw.get("purchased") is Dictionary:
		return {}
	var stages: Dictionary = {"encounter_stage": 4, "fair_stage": progression.FAIR_BOSS_COUNT, "uni_stage": progression.UNI_BOSS_COUNT}
	for key in stages:
		if not progression._integer_between(raw.get(key, 0), 0, stages[key]):
			return {}
	for key in ["market_guildmaster_won", "rose_king_won", "abbey_pope_won", "level_select_unlocked"]:
		if not raw.get(key, false) is bool:
			return {}
	var area: Variant = raw.get("active_area", "bramblewick")
	if not area is String or not area in progression.AREA_IDS:
		return {}
	var normalized: Dictionary = raw.duplicate(true)
	normalized.schema_version = progression.SAVE_VERSION
	# Old saves never spent recruits. Preserve all prior ranks without charging them.
	normalized.available_recruits = int(raw.available_recruits) if schema >= 3 else int(raw.total_recruits)
	for key in stages:
		normalized[key] = int(raw.get(key, 0))
	for key in ["market_guildmaster_won", "rose_king_won", "abbey_pope_won", "level_select_unlocked"]:
		normalized[key] = raw.get(key, false)
	normalized.active_area = area
	var furthest: int = progression.AREA_IDS.find(area)
	if progression._integer_between(raw.get("furthest_area"), 0, progression.AREA_IDS.size() - 1):
		furthest = maxi(furthest, int(raw.furthest_area))
	normalized.purchased = {}
	for id in raw.purchased:
		# The first schema stored a plain true for each inscription.
		var owned: Variant = 1 if schema == 1 and raw.purchased[id] is bool and raw.purchased[id] else raw.purchased[id]
		if not id is String or not progression._integer_between(owned, 1, progression.MAX_COUNTER):
			return {}
		if not progression.find_upgrade(id).is_empty():
			normalized.purchased[id] = mini(int(owned), progression.max_rank(id))
			furthest = maxi(furthest, progression.AREA_IDS.find(str(progression.find_upgrade(id).get("area", "bramblewick"))))
	normalized.furthest_area = furthest
	# Unknown or repeated leaders are dropped, as with the loadout below.
	var stood: Array[String] = []
	var saved_leaders: Variant = raw.get("ending_leaders", [])
	if saved_leaders is Array:
		for leader in Balance.list("abbey.leaders"):
			if leader.id in saved_leaders:
				stood.append(String(leader.id))
	normalized.ending_leaders = stood
	# The loadout is trimmed, never a reason to reject a save: unknown or repeated
	# arguments are dropped, then any beyond the owned slots.
	var loadout: Array[String] = []
	var saved_loadout: Variant = raw.get("uni_loadout", [])
	if saved_loadout is Array:
		var known: Array[String] = progression.argument_ids()
		for id in saved_loadout:
			if id is String and id in known and not id in loadout:
				loadout.append(id)
	normalized.uni_loadout = loadout.slice(0, progression._slots_for(normalized.purchased))
	return normalized


func write(state: Dictionary) -> bool:
	progression.last_error = ""
	if validated(state).is_empty():
		return progression._fail("Progression is invalid; it was not saved.")
	if not file().save_data(state):
		return progression._fail(_file.last_error + " Earnings remain in memory.")
	return true
