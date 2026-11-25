extends RefCounted
## What goes to Hatchery Signals (the toolkit's telemetry/signals_client.gd,
## run by analytics_wiring.gd): each round is a run, reported when it starts
## and when it ends, plus once-per-install milestones. Catalogue ids, counts
## and flags only (the portal rejects free text). Pure: same progression,
## same report.

## Rounds worth a milestone.
const ROUNDS: Array[int] = [3, 5, 10, 20]


## Sent when a round begins: its number, area and the ranks bought in this
## area's circle (all six circles together pass the portal's 160-key limit, so
## a late-game report would be dropped); `upgrades` counts every bought upgrade.
static func started(progression: RefCounted) -> Dictionary:
	var ranks: Dictionary = {}
	for entry in progression.catalog_for_area(str(progression.active_area)):
		var id: String = str(entry.id)
		if int(progression.purchased.get(id, 0)) > 0:
			ranks[id] = int(progression.purchased[id])
	return {
		"area": str(progression.active_area), "round": int(progression.round_number),
		"upgrade_ranks": ranks, "upgrades": progression.purchased.size(), "coins": int(progression.coins),
		"followers_total": int(progression.total_recruits),
	}


## Sent when the round stops: `outcome` is "finished" (the timer ran out),
## "won" (the Pope heard the cultist) or "abandoned" (left for the title).
## `recruits` are this round's new followers; `seconds` its active play time.
static func ended(progression: RefCounted, outcome: String, recruits: int, seconds: int) -> Dictionary:
	var report: Dictionary = started(progression)
	report["outcome"] = outcome
	report["followers"] = recruits
	report["seconds"] = maxi(seconds, 0)
	return report


## Milestones the progression has reached. Pure: same progression, same names.
## Areas count only when earned, not when the level select opens them all.
static func milestones(progression: RefCounted) -> Array[String]:
	var names: Array[String] = []
	if int(progression.total_recruits) > 0:
		names.append("first_follower")
	if not progression.purchased.is_empty():
		names.append("first_upgrade")
	for count in ROUNDS:
		if int(progression.round_number) >= count:
			names.append(round_name(count))
	if not progression.level_select_unlocked:
		for id in progression.AREA_IDS.slice(1):
			if progression.is_area_unlocked(id):
				names.append(area_name(id))
	if bool(progression.abbey_pope_won):
		names.append("campaign_won")
	return names


static func round_name(count: int) -> String:
	return "round_%d_reached" % count


static func area_name(id: String) -> String:
	return "area_%s_unlocked" % id


## Every name the game can send, for tools/analytics_check.gd.
static func milestone_names(area_ids: Array[String]) -> Array[String]:
	var names: Array[String] = ["first_follower", "first_upgrade", "first_round_finished", "campaign_won"]
	for count in ROUNDS:
		names.append(round_name(count))
	for id in area_ids.slice(1):
		names.append(area_name(id))
	return names
