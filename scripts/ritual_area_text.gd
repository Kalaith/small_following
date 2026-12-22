extends RefCounted
## The ritual screen's wording for each area's circle: its title, the road back
## to the visible place, the round subtitle and the completion message.

const AbbeyRules = preload("res://scripts/abbey_rules.gd")
const AREA_WORDS: Dictionary = {
	"bramblewick": {"title": "The circle grows.", "back": "Return to the village", "complete": "Bramblewick's circle is complete", "after": "Every inscription is yours. You can keep playing in this village."},
	"bellmarket": {"title": "Bellmarket's circle.", "back": "Return to the market", "complete": "Bellmarket's circle is complete", "after": "Every inscription is yours. Keep exploring the market or return to Bramblewick."},
	"lantern_fair": {"title": "The fair's circle.", "back": "Return to the fair", "complete": "The fair's circle is complete", "after": "Every inscription is yours. Keep enjoying the fair or return to Bellmarket."},
	"university": {"title": "Quillmoor's circle.", "back": "Return to the university", "complete": "Quillmoor's circle is complete", "after": "Every inscription is yours. Keep debating at Quillmoor or return to the fair."},
	"rosecourt": {"title": "The rose circle.", "back": "Return to the garden", "complete": "The rose circle is complete", "after": "Every inscription is yours. Win the King's approval, or return to Quillmoor."},
	"abbey": {"title": "The abbey's circle.", "back": "Return to the abbey", "complete": "The abbey's circle is complete", "after": "Every inscription is yours. Bring every follower before the Pope, or return to Rosecourt."},
}


static func words(area: String, key: String) -> String:
	return String(AREA_WORDS.get(area, AREA_WORDS["bramblewick"])[key])


## The completion panel's two lines. The road on is open whoever is left behind,
## but the Pope receives only a pilgrim who convinced every boss, so it warns.
static func completion(area: String, progression: RefCounted, destination: String) -> Dictionary:
	var here: Array[String] = []
	var left: int = 0
	if is_instance_valid(progression):
		here = AbbeyRules.bosses_left_in(progression, area)
		left = AbbeyRules.bosses_left(progression).size()
	if not here.is_empty() and not destination.is_empty():
		return {"title": "The road to %s is open" % destination, "body": "Still unconvinced here: %s. You can travel on and come back, but the Pope will not receive you until every boss is convinced." % ", ".join(here)}
	if area == "rosecourt" and not destination.is_empty():
		if left == 0:
			return {"title": "The road to %s is open" % destination, "body": "The King has given his approval: the Pope will receive you. Bring every follower."}
		return {"title": "The road to %s is open" % destination, "body": "The King has given his approval, but the Pope will not receive you until every boss behind you is convinced (%d left)." % left}
	if not destination.is_empty():
		return {"title": "The road to %s is open" % destination, "body": "Visit its separate circle and new listeners. Your progress in both towns is kept."}
	return {"title": words(area, "complete"), "body": words(area, "after")}


## The line under the title: the round's followers plus the area's own goal.
static func subtitle(area: String, progression: RefCounted, round_recruits: int) -> String:
	var text: String = "ROUND COMPLETE  /  %d NEW FOLLOWERS" % round_recruits
	if not is_instance_valid(progression):
		return text
	match area:
		"bramblewick":
			var opponents: Array[String] = ["Skeptic", "Town Guard", "Zealot", "Priest"]
			if progression.map_complete():
				text = "BRAMBLEWICK COMPLETE  /  PRIEST CONVINCED"
			elif progression.has_unlock("encounter_unlock"):
				text = "TOWN DEBATE %d/4  /  Next: %s" % [progression.encounter_stage, opponents[progression.encounter_stage]]
				if progression.encounter_stage > 0:
					text += " / Town resistance: prices +%d%%" % roundi((progression.resistance_price_multiplier() - 1.0) * 100.0)
		"bellmarket":
			text = "BELLMARKET  /  %d NEW FOLLOWERS  /  FIVE PATHS, YOUR CHOICE" % round_recruits
		"university":
			var debaters: Array[String] = ["Debate Captain", "Logician", "Astronomer", "Rector"]
			text = "QUILLMOOR  /  %d NEW FOLLOWERS  /  " % round_recruits
			if progression.uni_complete():
				text += "RECTOR CONVINCED"
			else:
				text += "DEBATES %d/4 / Next: %s" % [progression.uni_stage, debaters[progression.uni_stage]]
		"lantern_fair":
			var headliners: Array[String] = ["Performer", "Head Clown", "Mime", "Ringmaster"]
			text = "THE LANTERN FAIR  /  %d NEW FOLLOWERS  /  " % round_recruits
			if progression.fair_complete():
				text += "RINGMASTER CONVINCED"
			else:
				text += "HEADLINERS %d/4 / Next: %s / Interest %d" % [progression.fair_stage, headliners[progression.fair_stage], progression.fair_interest()]
		"rosecourt":
			text = "ROSECOURT  /  %d NEW FOLLOWERS  /  " % round_recruits
			text += "THE KING'S APPROVAL IS YOURS" if progression.rose_king_won else "Win the high nobles, then the King"
		"abbey":
			var fellowship: Vector2i = AbbeyRules.fellowship(progression)
			text = "THE HILLTOP ABBEY  /  %d NEW FOLLOWERS  /  " % round_recruits
			if progression.abbey_pope_won:
				text += "THE POPE HAS HEARD YOU"
			elif not AbbeyRules.bosses_left(progression).is_empty():
				var next: Dictionary = AbbeyRules.bosses_left(progression)[0]
				text += "BOSSES LEFT %d / Next: %s" % [AbbeyRules.bosses_left(progression).size(), next.title]
			else:
				text += "FOLLOWERS %d/%d / %s" % [fellowship.x, fellowship.y, "The Pope will receive you" if fellowship.x == fellowship.y else "Master every follower inscription"]
	return text
