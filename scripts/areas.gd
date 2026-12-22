extends RefCounted
## The one table of places, in travel order. Everything that asks "which area?"
## for a name, an entrance, its people or its crowds reads it here, so a new
## area is a row in TABLE, its "<section>" in data/balance.json, a world script
## in area_builder.gd and whatever rule makes it different.

const Balance = preload("res://addons/hatchery/core/balance.gd")

const FIRST: String = "bramblewick"
## Travel order. An area's earned effects carry into every later area, never back.
const IDS: Array[String] = ["bramblewick", "bellmarket", "lantern_fair", "university", "rosecourt", "abbey"]
## title: as used mid-sentence. banner: the HUD's heading. level: the title
## screen's level button. open: how the title screen says the road is open.
## section: its part of balance.json. effects: the prefix of effect keys only its
## own circle may hold. groups / stage_groups: balance lists of its crowds and of
## those who arrive as its bosses are convinced. huddle: how far a crowd stands
## apart. quiet: no text over its people's heads; the HUD line explains them.
const TABLE: Dictionary = {
	"bramblewick": {"title": "Bramblewick", "banner": "BRAMBLEWICK", "level": "Bramblewick", "open": "Bramblewick", "section": "village", "effects": "", "groups": "village.gatherings", "stage_groups": "village.stage_gatherings", "huddle": 1.0, "quiet": false},
	"bellmarket": {"title": "Bellmarket", "banner": "BELLMARKET", "level": "Bellmarket", "open": "Bellmarket", "section": "market", "effects": "market_", "groups": "market.groups", "stage_groups": "", "huddle": 1.0, "quiet": false},
	"lantern_fair": {"title": "the Lantern Fair", "banner": "THE LANTERN FAIR", "level": "Lantern Fair", "open": "The fair", "section": "fair", "effects": "fair_", "groups": "fair.groups", "stage_groups": "fair.fan_groups", "huddle": 1.0, "quiet": false},
	"university": {"title": "Quillmoor", "banner": "QUILLMOOR", "level": "Quillmoor", "open": "Quillmoor", "section": "university", "effects": "uni_", "groups": "university.groups", "stage_groups": "university.follower_groups", "huddle": 1.0, "quiet": false},
	"rosecourt": {"title": "Rosecourt", "banner": "ROSECOURT", "level": "Rosecourt", "open": "Rosecourt", "section": "rosecourt", "effects": "rose_", "groups": "rosecourt.salons", "stage_groups": "", "huddle": 0.7, "quiet": true},
	"abbey": {"title": "the Hilltop Abbey", "banner": "THE HILLTOP ABBEY", "level": "The Abbey", "open": "The abbey", "section": "abbey", "effects": "abbey_", "groups": "abbey.groups", "stage_groups": "", "huddle": 0.7, "quiet": true},
}


static func words(id: String, key: String) -> String:
	return String(TABLE[id][key])


static func title(id: String) -> String:
	return words(id, "title")


static func huddle(id: String) -> float:
	return float(TABLE[id].huddle)


static func is_quiet(id: String) -> bool:
	return bool(TABLE[id].quiet)


## A balance path inside the area's own section.
static func path(id: String, key: String) -> String:
	return words(id, "section") + "." + key


static func start_position(id: String) -> Vector2:
	return Balance.vec(Balance.value(path(id, "start")))


static func zone_title(id: String, zone: String) -> String:
	return String(Balance.dict(path(id, "zones")).get(zone, zone))


static func groups(id: String) -> Array:
	return Balance.list(words(id, "groups"))


## Crowds that arrive once their "stage" of the area's bosses is convinced.
static func stage_groups(id: String) -> Array:
	var list: String = words(id, "stage_groups")
	return Balance.list(list) if not list.is_empty() else []


## One person's listener profile. "<section>.people" names their role (and, at
## Quillmoor, the argument they need); "<section>.roles" sets the numbers.
static func profile(id: String, person: String) -> Dictionary:
	var entry: Variant = Balance.dict(path(id, "people"))[person]
	var role_id: String = String(entry.role) if entry is Dictionary else String(entry)
	var role: Dictionary = Balance.dict(path(id, "roles"))[role_id]
	return {
		"role": person, "npc_type": role_id,
		"conviction_required": float(role.conviction), "donation": int(role.donation),
		"requires": String(role.get("requires", "")),
		"argument": String(entry.argument) if entry is Dictionary else "",
		"reserved": bool(role.get("reserved", false)),
	}


static func profiles(id: String, people: Array) -> Array[Dictionary]:
	var result: Array[Dictionary] = []
	for person in people:
		result.append(profile(id, String(person)))
	return result
