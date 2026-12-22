extends RefCounted
## The abbey's reading of progression: the Fellowship the Pope asks for and the
## numbers the abbey circle changes. Static, so progression and this never hold
## each other. Callers cache the numbers per round rather than asking per frame.
const Balance = preload("res://addons/hatchery/core/balance.gd")
const AREA_ID: String = "abbey"


## Every inscription that raises a follower: whole branches plus named nodes.
static func follower_ids(p: RefCounted) -> Array[String]:
	var fellowship: Dictionary = Balance.dict("abbey.fellowship")
	var ids: Array[String] = []
	for entry in p.all_catalog:
		if str(entry.branch) in fellowship.branches or str(entry.id) in fellowship.ids:
			ids.append(str(entry.id))
	return ids


## Follower inscriptions at full rank, and how many exist.
static func fellowship(p: RefCounted) -> Vector2i:
	var ids: Array[String] = follower_ids(p)
	var mastered: int = 0
	for id in ids:
		if p.rank(id) >= p.max_rank(id):
			mastered += 1
	return Vector2i(mastered, ids.size())


static func fellowship_complete(p: RefCounted) -> bool:
	var counts: Vector2i = fellowship(p)
	return counts.y > 0 and counts.x == counts.y


## The bosses of one area still to convince, by title, in the order they come.
static func bosses_left_in(p: RefCounted, area: String) -> Array[String]:
	var bosses: Array = []
	var won: int = 0
	match area:
		"bramblewick":
			bosses = Balance.list("encounters.opponents")
			won = p.encounter_stage
		"lantern_fair":
			bosses = Balance.list("fair.bosses")
			won = p.fair_stage
		"university":
			bosses = Balance.list("university.bosses")
			won = p.uni_stage
		"rosecourt":
			bosses = [{"title": "The King"}]
			won = 1 if p.rose_king_won else 0
	var titles: Array[String] = []
	for boss in bosses.slice(won):
		titles.append(String(boss.title))
	return titles


## Whether an area's leader, its last boss, will speak for the cultist. Bellmarket
## has no boss: its Guildmaster comes once the market's circle is complete.
static func leader_won(p: RefCounted, area: String) -> bool:
	if area == "bellmarket":
		return p.is_circle_complete(area)
	return bosses_left_in(p, area).is_empty()


## The leaders of the earlier maps ("abbey.leaders"), in travel order, who are won
## or, with `won` false, still missing. The won walk to the Pope's throne each
## round, and he is moved only by the share of all the leaders standing there.
static func leaders(p: RefCounted, won: bool = true) -> Array[Dictionary]:
	var result: Array[Dictionary] = []
	for leader in Balance.list("abbey.leaders"):
		if leader_won(p, String(leader.area)) == won:
			result.append(leader)
	return result


static func leader_count() -> int:
	return Balance.list("abbey.leaders").size()


## The Pope takes his seat for a pilgrim who brings every follower. Leaders left
## behind never keep him away; they only leave him hard to move.
static func pope_present(p: RefCounted) -> bool:
	return p.abbey_pope_won or fellowship_complete(p)


## Why the throne is empty, for the HUD; empty when he is seated.
static func throne_reason(p: RefCounted) -> String:
	if pope_present(p):
		return ""
	var counts: Vector2i = fellowship(p)
	return "The throne is empty: the Pope will not see a pilgrim who walks alone (%d/%d follower inscriptions mastered)" % [counts.x, counts.y]


## How much harder each follower pleads: 1.0 plus Voices at His Feet.
static func plea_multiplier(p: RefCounted) -> float:
	return 1.0 + p.effect_total("abbey_plea_add")


static func plea_walk_multiplier(p: RefCounted) -> float:
	return 1.0 + p.effect_total("abbey_plea_walk_add")


## Advocates the Pope needs before he hears the cultist: the base less Open Doors.
static func pleaders_needed(p: RefCounted) -> int:
	return maxi(1, Balance.integer("abbey.pope.open_pleaders") - int(p.effect_total("abbey_heed_add")))


static func helper_power(p: RefCounted) -> float:
	return 1.0 + p.effect_total("abbey_helper_power_add")


static func helper_speed(p: RefCounted) -> float:
	return 1.0 + p.effect_total("abbey_helper_speed_add")


static func helper_walk(p: RefCounted) -> float:
	return 1.0 + p.effect_total("abbey_helper_walk_add")
