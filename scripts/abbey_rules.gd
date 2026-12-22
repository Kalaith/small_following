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
		"bellmarket":
			bosses = [{"title": "The Guildmaster"}]
			won = 1 if p.market_guildmaster_won else 0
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


## The leaders of the earlier maps ("abbey.leaders"), each its last boss, who are won
## or, with `won` false, still missing. The won walk to the Pope's throne each
## round, and he is moved only by the share of all the leaders standing there.
static func leaders(p: RefCounted, won: bool = true) -> Array[Dictionary]:
	var result: Array[Dictionary] = []
	for leader in Balance.list("abbey.leaders"):
		if bosses_left_in(p, String(leader.area)).is_empty() == won:
			result.append(leader)
	return result


static func leader_count() -> int:
	return Balance.list("abbey.leaders").size()


## The Pope has nothing more to hear: he was won, and by every leader won so far.
## One won since then means he can be faced again, for a fuller ending.
static func pope_settled(p: RefCounted) -> bool:
	return p.abbey_pope_won and leaders(p).all(func(leader: Dictionary) -> bool: return String(leader.id) in p.ending_leaders)


## The ending for the leaders who stood by when he was last won: its heading,
## its paragraphs and how many stood there. Each one missing adds their chapter,
## and the first of them on the road names it. Text is "abbey.endings".
static func ending(p: RefCounted) -> Dictionary:
	var text: Dictionary = Balance.dict("abbey.endings")
	var lines: Array = text.opening.duplicate()
	var title: String = ""
	for leader in Balance.list("abbey.leaders"):
		if String(leader.id) in p.ending_leaders:
			continue
		var chapter: Dictionary = text.missing[leader.id]
		title = String(chapter.title) if title.is_empty() else title
		lines.append(chapter.line)
	var complete: bool = title.is_empty()
	if complete:
		title = String(text.full.title)
		lines.append_array(text.full.lines)
	else:
		lines.append(text.partial_close)
	return {"title": title, "lines": lines, "complete": complete, "stood": p.ending_leaders.size(), "leaders": p.ending_leaders.duplicate()}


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
