extends RefCounted
## What an inscription would change: every stat it can touch now, and after its
## next rank. Read by the ritual screen's detail panel; progression owns the ranks.

const Balance = preload("res://addons/hatchery/core/balance.gd")


## {"current": stats, "next": stats after one more rank, or {} at full rank}.
static func build(p: RefCounted, id: String) -> Dictionary:
	# Composed from one catalog pass: progression's per-key accessors answer the
	# same questions, but asking each separately swept every rank thirty times here.
	var totals: Dictionary = _totals(p)
	var base_conviction: float = 1.0 + float(totals.conviction_add)
	var current: Dictionary = {
		"speech_frequency": 1.0 + float(totals.speech_speed_add),
		"conviction": base_conviction,
		"run_multiplier": minf(1.0 + float(totals.run_speed_add), Balance.number("round.max_run_multiplier")),
		"gatherings": Balance.list("village.gatherings").size() + int(_unlocked(totals, "meadow_unlock")) + int(_unlocked(totals, "east_unlock")),
		"merchant_unlock": int(_unlocked(totals, "merchant_unlock")),
		"merchant_conviction_add": base_conviction + float(totals.merchant_conviction_add),
		"merchant_donation_add": Balance.integer("village.merchants.base_donation") + int(float(totals.merchant_donation_add)),
		"helpers": int(_unlocked(totals, "helper_unlock")),
		"beckon_reach": Balance.number("village.wanderers.beckon_pixels_per_point") * float(totals.beckon_add),
		"market_beckon_reach": Balance.number("village.wanderers.beckon_pixels_per_point") * float(totals.market_beckon_add),
		"market_wanderers": Balance.integer("market.wanderers.count") + int(float(totals.market_wanderer_add)),
		"market_helper_unlock": int(_unlocked(totals, "market_helper_unlock")),
		"market_teal_conviction": Balance.number("market.helper.teal.conviction_per_phrase") + float(totals.market_teal_conviction_add),
		"market_amber_phrases": (1.0 + float(totals.market_amber_speed_add)) / Balance.number("market.helper.amber.phrase_seconds"),
		"village_helper_conviction": Balance.number("helper.conviction_per_phrase") + float(totals.village_helper_conviction_add),
		"village_helper_phrases": (1.0 + float(totals.village_helper_speed_add)) / Balance.number("helper.phrase_seconds"),
		"opponent_follower_conviction_add": base_conviction + float(totals.opponent_follower_conviction_add),
	}
	current.encounter_unlock = int(_unlocked(totals, "encounter_unlock"))
	for kind in ["skeptic", "guard", "zealot", "priest"]:
		current[kind + "_conviction_add"] = base_conviction + float(totals[kind + "_conviction_add"])
	for kind in ["guild", "patron"]:
		current["market_" + kind + "_unlock"] = int(_unlocked(totals, "market_" + kind + "_unlock"))
		current["market_" + kind + "_donation_add"] = float(totals["market_" + kind + "_donation_add"])
	var result: Dictionary = {"current": current, "next": {}}
	var upgrade: Dictionary = p.find_upgrade(id)
	if upgrade.is_empty() or p.rank(id) >= p.max_rank(id):
		return result
	result.next = current.duplicate()
	var effect: Dictionary = p._rank_effect(upgrade, p.rank(id))
	result.next.speech_frequency += float(effect.get("speech_speed_add", 0.0))
	result.next.conviction += float(effect.get("conviction_add", 0.0))
	result.next.run_multiplier = minf(result.next.run_multiplier + float(effect.get("run_speed_add", 0.0)), Balance.number("round.max_run_multiplier"))
	result.next.gatherings += int(effect.get("meadow_unlock", 0)) + int(effect.get("east_unlock", 0))
	for key in ["merchant_unlock", "merchant_conviction_add", "merchant_donation_add", "encounter_unlock", "opponent_follower_conviction_add", "skeptic_conviction_add", "guard_conviction_add", "zealot_conviction_add", "priest_conviction_add"]:
		result.next[key] += float(effect.get(key, 0.0))
	for kind in ["guild", "patron"]:
		for suffix in ["_unlock", "_donation_add"]:
			var key: String = "market_" + kind + suffix
			result.next[key] += float(effect.get(key, 0.0))
	result.next.helpers += int(effect.get("helper_unlock", 0))
	result.next.beckon_reach += Balance.number("village.wanderers.beckon_pixels_per_point") * float(effect.get("beckon_add", 0.0))
	result.next.market_beckon_reach += Balance.number("village.wanderers.beckon_pixels_per_point") * float(effect.get("market_beckon_add", 0.0))
	result.next.market_wanderers += int(effect.get("market_wanderer_add", 0))
	result.next.market_helper_unlock += int(effect.get("market_helper_unlock", 0))
	result.next.market_teal_conviction += float(effect.get("market_teal_conviction_add", 0.0))
	result.next.village_helper_conviction += float(effect.get("village_helper_conviction_add", 0.0))
	result.next.village_helper_phrases += float(effect.get("village_helper_speed_add", 0.0)) / Balance.number("helper.phrase_seconds")
	result.next.market_amber_phrases += float(effect.get("market_amber_speed_add", 0.0)) / Balance.number("market.helper.amber.phrase_seconds")
	return result


## Every supported effect from one pass over the ranks progression's
## `_sum_effect` reads, using the same area rule and the same catalog and rank order, so the totals match it.
static func _totals(p: RefCounted) -> Dictionary:
	var totals: Dictionary = {}
	for key in p.EFFECT_KEYS:
		totals[key] = 0.0
	var definitions: Array[Dictionary] = p.all_catalog if not p.all_catalog.is_empty() else p.catalog
	for entry in definitions:
		if not p._carries_here(entry):
			continue
		for index in range(p.rank(entry.id)):
			var effect: Dictionary = p._rank_effect(entry, index)
			for key in effect:
				if totals.has(key):
					totals[key] += float(effect[key])
	return totals


static func _unlocked(totals: Dictionary, key: String) -> bool:
	return float(totals.get(key, 0.0)) >= 1.0
