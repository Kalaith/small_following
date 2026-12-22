extends RefCounted
## Places the active area's boss each round (Bramblewick's debate opponent, the
## Guildmaster, a fair headliner, a Quillmoor boss, Rosecourt's King or the Pope) and pays out when one
## is convinced. The bosses themselves stay on main, where area travel clears them.
const Areas = preload("res://scripts/areas.gd")
const DonationPopup = preload("res://scripts/donation_popup.gd")
const Encounter = preload("res://scripts/encounter.gd")
const Guildmaster = preload("res://scripts/guildmaster.gd")
const Market = preload("res://scripts/market.gd")
const FairBoss = preload("res://scripts/fair_boss.gd")
const UniBoss = preload("res://scripts/uni_boss.gd")
const RoseKing = preload("res://scripts/rose_king.gd")
const Fair = preload("res://scripts/fair.gd")
const University = preload("res://scripts/university.gd")
const Rosecourt = preload("res://scripts/rosecourt.gd")
const Pope = preload("res://scripts/pope.gd")
const Abbey = preload("res://scripts/abbey.gd")
const AbbeyRules = preload("res://scripts/abbey_rules.gd")
## Where each area's boss is kept on main. Each area fills one.
const SLOTS: Array[String] = ["encounter", "guildmaster", "fair_boss", "uni_boss", "rose_king", "pope"]

var game: Node2D


func _init(owner_game: Node2D) -> void:
	game = owner_game


func reset() -> void:
	for key in SLOTS:
		var boss: Node2D = game.get(key)
		if is_instance_valid(boss):
			boss.get_parent().remove_child(boss)
			boss.queue_free()
		game.set(key, null)
	var progression = game.progression
	match progression.active_area:
		Areas.FIRST:
			if progression.has_unlock("encounter_unlock") and not progression.map_complete():
				var encounter := Encounter.new()
				encounter.stage = progression.encounter_stage
				_place("encounter", encounter, _on_encounter_convinced)
		Market.AREA_ID:
			if not progression.market_guildmaster_won:
				var guildmaster := Guildmaster.new()
				guildmaster.introduced = Guildmaster.rules().requires.all(func(key: String) -> bool: return progression.has_unlock(key))
				_place("guildmaster", guildmaster, _on_guildmaster_convinced)
		Fair.AREA_ID:
			if not progression.fair_complete():
				var fair_boss := FairBoss.new()
				fair_boss.stage = progression.fair_stage
				_place("fair_boss", fair_boss, _on_fair_boss_convinced)
		University.AREA_ID:
			if not progression.uni_complete():
				var uni_boss := UniBoss.new()
				uni_boss.stage = progression.uni_stage
				uni_boss.prepared_from(progression)
				_place("uni_boss", uni_boss, _on_uni_boss_convinced)
		Rosecourt.AREA_ID:
			var king := RoseKing.new()
			king.present = progression.rose_king_present()
			king.defeated = progression.rose_king_won
			if is_instance_valid(game.rose_court):
				game.rose_court.king_whispered.connect(king.hear_whisper)
				game.rose_court.king_present = king.present and not king.defeated
				game.rose_court.queue_redraw()
			_place("rose_king", king, _on_king_convinced)
		Abbey.AREA_ID:
			var pope := Pope.new()
			pope.present = AbbeyRules.pope_present(progression)
			pope.defeated = AbbeyRules.pope_settled(progression)
			pope.procession = game.abbey_procession
			_place("pope", pope, _on_pope_convinced)


## Puts a prepared boss on the map; its _ready reads the state set above.
func _place(slot: String, boss: Node2D, on_convinced: Callable) -> void:
	boss.convinced.connect(on_convinced)
	boss.phrase_spoken.connect(game.game_audio.on_phrase)
	game.actors().add_child(boss)
	game.set(slot, boss)


func _reward(boss: Node2D, amount: int) -> void:
	game.round_recruits += 1
	var popup := DonationPopup.new()
	popup.amount = amount
	popup.position = Vector2(52, -80)
	boss.add_child(popup)


func _on_encounter_convinced(stage: int) -> void:
	if game.round_active and game.progression.complete_encounter(stage):
		_reward(game.encounter, int(Encounter.profiles()[stage].reward))


func _on_guildmaster_convinced(_stage: int) -> void:
	if game.round_active and game.progression.complete_guildmaster():
		_reward(game.guildmaster, int(Guildmaster.rules().reward))


func _on_fair_boss_convinced(stage: int) -> void:
	if game.round_active and game.progression.complete_fair_boss(stage):
		_reward(game.fair_boss, int(FairBoss.profiles()[stage].reward))


func _on_uni_boss_convinced(stage: int) -> void:
	if game.round_active and game.progression.complete_uni_boss(stage):
		_reward(game.uni_boss, int(UniBoss.profiles()[stage].reward))


func _on_king_convinced(_stage: int) -> void:
	if game.round_active and game.progression.complete_rose_king():
		_reward(game.rose_king, int(RoseKing.rules().reward))


## The campaign's end: the Pope's reward once, the round closes and the ending plays.
func _on_pope_convinced(_stage: int) -> void:
	var first: bool = not game.progression.abbey_pope_won
	var stood: Array[String] = []
	for leader in AbbeyRules.leaders(game.progression):
		stood.append(String(leader.id))
	if game.round_active and game.progression.complete_pope(stood):
		if first:
			_reward(game.pope, int(Pope.rules().reward))
		game.finish_campaign()
