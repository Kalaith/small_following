extends RefCounted
## Wording for the ritual's detail panel: branch headings and effect previews.

const Progression = preload("res://scripts/progression.gd")
const Balance = preload("res://addons/hatchery/core/balance.gd")
const Preview = preload("res://scripts/progression_preview.gd")
const SpeechCap = preload("res://scripts/speech_cap.gd")
const RoseText = preload("res://scripts/ritual_rose_text.gd")
const AbbeyText = preload("res://scripts/ritual_abbey_text.gd")
const BRANCH_NAMES: Dictionary = {"talk": "THE VOICE", "persuade": "THE CONVICTION", "run": "THE PILGRIM", "gather": "THE VILLAGE", "helper": "THE COMPANION", "merchant": "THE MERCHANT", "trial": "THE TRIALS", "faith": "THE FAITH", "market_run": "THE MARKET ROUTES", "market_talk": "THE MARKET VOICE", "market_persuade": "THE COMMON CAUSE", "market_guild": "THE GUILD", "market_patron": "THE PATRONS", "market_follower": "THE FOLLOWERS", "fair_show": "THE SHOWMANSHIP", "fair_stage": "THE STAGECRAFT", "fair_captivate": "THE CAPTIVATION", "fair_follower": "THE FAIR FOLLOWERS", "fair_steal": "THE SHOWSTOPPER", "fair_run": "THE FAIRGROUND PATHS", "fair_talk": "THE PATTER", "fair_persuade": "THE SPELLBINDING", "uni_book": "THE COMMONPLACE BOOK", "uni_mastery": "THE MASTERY", "uni_assistant": "THE TEACHING ASSISTANT", "uni_run": "THE CLOISTERS", "uni_talk": "THE CADENCE", "uni_persuade": "THE LEARNED CREED", "rose_talk": "THE SMALL TALK", "rose_wide": "THE WIDE CIRCLES", "rose_persuade": "THE COURT MANNERS", "rose_linger": "THE LINGERING WHISPERS", "rose_run": "THE GARDEN STROLL", "rose_trusted": "THE TRUSTED NAME", "abbey_talk": "THE PLAINSONG", "abbey_plea": "THE ADVOCATES", "abbey_persuade": "THE HOLY RESOLVE", "abbey_follower": "THE COMPANY", "abbey_run": "THE PILGRIM'S ROAD", "abbey_alms": "THE ALMS BOX"}


static func branch_name(branch: String) -> String:
	return BRANCH_NAMES.get(branch, "THE CIRCLE")


static func effect_text(progression: Progression, by_id: Dictionary, id: String, branch: String, complete: bool) -> String:
	if not is_instance_valid(progression):
		return ""
	var preview: Dictionary = Preview.build(progression, id)
	var current: Dictionary = preview.get("current", {})
	var next: Dictionary = preview.get("next", {})
	if branch.ends_with("_run") and branch != "market_run":
		return dash_effect_text(progression, by_id, id, complete)
	if branch.begins_with("fair_"):
		return fair_effect_text(progression, by_id, id, current, complete)
	if branch.begins_with("uni_"):
		return uni_effect_text(progression, by_id, id, current, complete)
	if branch.begins_with("rose_"):
		return RoseText.effect_text(progression, by_id, id, current, complete)
	if branch.begins_with("abbey_"):
		return AbbeyText.effect_text(progression, by_id, id, current, complete)
	if branch.begins_with("market_"):
		var market_item: Dictionary = by_id[id]
		var lines: PackedStringArray = []
		var labels: Dictionary = {"speech_frequency": "Phrases / second", "conviction": "Conviction / phrase", "run_multiplier": "Running / base speed", "market_guild_unlock": "GUILD TRADERS", "market_guild_donation_add": "Extra donations / guild trader", "market_patron_unlock": "WEALTHY PATRONS", "market_patron_donation_add": "Extra donations / patron", "market_beckon_reach": "Wanderers walk to you within (px)", "market_wanderers": "Lone wanderers / round", "market_helper_unlock": "MARKET HAND", "market_teal_conviction": "Teal helper / conviction per phrase", "market_amber_phrases": "Market hand / phrases per second"}
		var keys: Dictionary = {"speech_speed_add": "speech_frequency", "conviction_add": "conviction", "run_speed_add": "run_multiplier", "market_beckon_add": "market_beckon_reach", "market_wanderer_add": "market_wanderers", "market_teal_conviction_add": "market_teal_conviction", "market_amber_speed_add": "market_amber_phrases"}
		for effect_key in market_item.get("effect", {}):
			var key: String = str(keys.get(effect_key, effect_key))
			if not current.has(key):
				continue
			var label: String = str(labels.get(key, key.replace("_", " ").capitalize()))
			if key.ends_with("_unlock"):
				var ready: String = "Recruits beside you" if key == "market_helper_unlock" else "Ready to listen"
				lines.append(label + ("\n" + ready if complete else "\nSealed -> " + ready.to_lower()))
				continue
			# Reach and head counts are whole numbers; rates keep two decimals.
			var shown: String = "%d" if key in ["market_beckon_reach", "market_wanderers"] else "%.2f"
			lines.append("%s\n%s%s" % [label, shown % float(current[key]), "" if complete or not next.has(key) else " -> " + shown % float(next[key])])
		return "\n".join(lines)
	if branch in ["merchant", "trial", "faith"]:
		var item: Dictionary = by_id[id]
		var key: String = str(item.effect.keys()[0])
		if not current.has(key):
			return ""
		var labels: Dictionary = {"merchant_unlock": "MERCHANT PAIR", "merchant_conviction_add": "MERCHANT CONVICTION", "merchant_donation_add": "GOLD PER MERCHANT", "encounter_unlock": "TOWN DEBATE", "opponent_follower_conviction_add": "OPPONENTS' FOLLOWERS / CONVICTION", "skeptic_conviction_add": "SKEPTIC / CONVICTION", "guard_conviction_add": "GUARD / CONVICTION", "zealot_conviction_add": "ZEALOT / CONVICTION", "priest_conviction_add": "PRIEST / CONVICTION"}
		var label: String = str(labels.get(key, key.replace("_", " ").capitalize()))
		return "%s\n%.1f%s" % [label, current[key], "" if complete or not next.has(key) else " -> %.1f" % next[key]]
	if by_id.has(id) and by_id[id].get("effect", {}).has("beckon_add") and current.has("beckon_reach"):
		var reach: float = float(current.beckon_reach)
		if complete or not next.has("beckon_reach"):
			return "BECKONING REACH\nwanderers within %d px" % int(reach)
		return "BECKONING REACH\n%d -> %d px" % [int(reach), int(next.beckon_reach)]
	var stat_key: String = {"talk": "speech_frequency", "persuade": "conviction", "run": "run_multiplier", "gather": "gatherings", "helper": "helpers"}.get(branch, "")
	var heading: String = {"talk": "TALKING FREQUENCY", "persuade": "CONVICTION PER PHRASE", "run": "RUNNING SPEED", "gather": "VILLAGE GATHERINGS", "helper": "HELPERS"}.get(branch, "")
	var units: String = {"talk": "phrases/s", "persuade": "conviction", "run": "x base", "gather": "groups", "helper": "helpers"}.get(branch, "")
	if stat_key.is_empty() or not current.has(stat_key):
		return ""
	var current_value: float = float(current[stat_key])
	if branch == "helper":
		var helper_effect: Dictionary = by_id[id].get("effect", {})
		var helper_key: String = "village_helper_conviction" if helper_effect.has("village_helper_conviction_add") else "village_helper_phrases" if helper_effect.has("village_helper_speed_add") else ""
		if not helper_key.is_empty():
			var helper_label: String = "HELPER / CONVICTION PER PHRASE" if helper_key == "village_helper_conviction" else "HELPER / PHRASES PER SECOND"
			return "%s
%.2f%s" % [helper_label, current[helper_key], "" if complete or not next.has(helper_key) else " -> %.2f" % next[helper_key]]
		return "ONE LISTENER AT A TIME\n1 helper / 150 px per second" if complete else "HELPERS\n0 -> 1 / one listener at a time"
	if branch == "gather":
		if complete or not next.has(stat_key):
			return "%s\n%d groups of three or four" % [heading, int(current_value)]
		return "%s\n%d -> %d groups" % [heading, int(current_value), int(next[stat_key])]
	if complete or not next.has(stat_key):
		return "%s\n%.2f %s" % [heading, current_value, units]
	return "%s\n%.2f -> %.2f %s" % [heading, current_value, float(next[stat_key]), units]


## The run branches after Bellmarket: the dash, then how soon it is ready again.
static func dash_effect_text(progression: Progression, by_id: Dictionary, id: String, complete: bool) -> String:
	var effect: Dictionary = by_id[id].effect
	if effect.has("dash_unlock"):
		return "THE DASH\n" + ("Ready: a quick burst" if complete else "Sealed -> a quick burst")
	var text: String = "Dash ready again after (s)\n%.2f" % progression.dash_cooldown()
	return text if complete else text + " -> %.2f" % progression.dash_cooldown(float(effect.dash_recharge_add))


## Fair inscriptions read their current value from progression and add the
## next rank's own effect, so the preview always matches what a purchase does.
static func fair_effect_text(progression: Progression, by_id: Dictionary, id: String, current: Dictionary, complete: bool) -> String:
	var item: Dictionary = by_id.get(id, {})
	var rank: int = progression.rank(id)
	var next_effect: Dictionary = {} if complete or rank >= int(item.get("max_rank", 1)) else item.rank_effects[rank]
	var lines: PackedStringArray = []
	for key in item.get("effect", {}):
		var step: float = float(next_effect.get(key, 0.0))
		match key:
			"fair_interest_add":
				lines.append(_pair("Interest at the fair", progression.fair_interest(), step, "%d"))
			"fair_stage_bonus_add":
				lines.append(_pair("Interest on a stage (extra)", progression.fair_stage_bonus(), step, "+%d"))
			"fair_stage_reach_add":
				lines.append(_pair("Stage reach bonus (px)", progression.fair_stage_reach_bonus(), step, "+%d"))
			"fair_drain_cut_add":
				var now: float = progression.fair_drain_multiplier() * 100.0
				lines.append("Drain speed (%% of the fair's)\n%d%%%s" % [roundi(now), "" if step <= 0.0 else " -> %d%%" % roundi(maxf(20.0, now - step * 100.0))])
			"fair_barker_unlock":
				lines.append("THE BARKER\n" + ("Works the crowd beside you" if complete else "Sealed -> works the crowd"))
			"fair_barker_speed_add":
				var base: float = 1.0 / Balance.number("fair.helper.moss.phrase_seconds")
				lines.append(_pair("Barker / phrases per second", base * (1.0 + progression.fair_barker_speed_bonus()), base * step, "%.2f"))
			"fair_barker_cut_add":
				lines.append(_pair("Barker's Distraction cut", progression.fair_barker_cut(), step, "%d"))
			"fair_teal_interest_add":
				lines.append(_pair("Teal helper / Interest", progression.fair_teal_interest(), step, "%d"))
			"fair_steal_window_add":
				lines.append(_pair("Stolen audience window (s)", progression.fair_steal_seconds(), step, "%.0f"))
			"fair_crowd_radius_add":
				lines.append(_pair("Show crowd reach bonus (px)", progression.fair_crowd_radius_bonus(), step, "+%d"))
			"speech_speed_add":
				lines.append(_pair("Phrases / second", float(current.get("speech_frequency", 0.0)), step, "%.2f") + SpeechCap.preview_note(float(current.get("speech_frequency", 0.0)), step))
			"conviction_add":
				lines.append(_pair("Conviction / phrase", float(current.get("conviction", 0.0)), step, "%.2f"))
	return "\n".join(lines)


## Quillmoor inscriptions, read the same way as the fair's: the current value
## from progression plus the next rank's own effect.
static func uni_effect_text(progression: Progression, by_id: Dictionary, id: String, current: Dictionary, complete: bool) -> String:
	var item: Dictionary = by_id.get(id, {})
	var rank: int = progression.rank(id)
	var next_effect: Dictionary = {} if complete or rank >= int(item.get("max_rank", 1)) else item.rank_effects[rank]
	var lines: PackedStringArray = []
	var teal: String = "university.helper.white."
	for key in item.get("effect", {}):
		var step: float = float(next_effect.get(key, 0.0))
		match key:
			"uni_slot_add":
				lines.append(_pair("Argument slots", progression.argument_slots(), step, "%d"))
			"uni_academic_conviction_add":
				lines.append(_pair("Faculty bonus / phrase", progression.effect_total(key), step, "+%.0f"))
			"uni_ta_conviction_add":
				lines.append(_pair("Assistant / conviction per phrase", Balance.number(teal + "conviction_per_phrase") + progression.uni_helper_conviction_bonus(), step, "%.0f"))
			"uni_ta_walk_add":
				var walk: float = Balance.number(teal + "walk_speed")
				lines.append(_pair("Assistant / walking (px/s)", walk * (1.0 + progression.uni_helper_walk_bonus()), walk * step, "%.0f"))
			"uni_ta_speed_add":
				var base: float = 1.0 / Balance.number(teal + "phrase_seconds")
				lines.append(_pair("Assistant / phrases per second", base * (1.0 + progression.uni_helper_speed_bonus()), base * step, "%.2f"))
			"speech_speed_add":
				lines.append(_pair("Phrases / second", float(current.get("speech_frequency", 0.0)), step, "%.2f") + SpeechCap.preview_note(float(current.get("speech_frequency", 0.0)), step))
			"conviction_add":
				lines.append(_pair("Conviction / phrase", float(current.get("conviction", 0.0)), step, "%.2f"))
			_:
				# A faculty's Mastery: "uni_<argument>_conviction_add" or "_donation_add".
				var argument: String = String(key).trim_prefix("uni_").get_slice("_", 0)
				var title: String = argument.capitalize()
				if String(key).ends_with("_donation_add"):
					lines.append(_pair("Extra gold / %s listener" % title, progression.uni_argument_donation(argument), step, "+%d"))
				else:
					lines.append(_pair("%s bonus / phrase" % title, progression.effect_total(key), step, "+%.0f"))
	return "\n".join(lines)


static func _pair(label: String, now: float, step: float, shown: String) -> String:
	var text: String = label + "\n" + shown % now
	if step > 0.0:
		text += " -> " + shown % (now + step)
	return text


static func roman(value: int) -> String:
	var numerals: Array[String] = ["I", "II", "III", "IV", "V", "VI", "VII", "VIII", "IX", "X", "XI", "XII"]
	return numerals[value - 1] if value >= 1 and value <= numerals.size() else str(value)
