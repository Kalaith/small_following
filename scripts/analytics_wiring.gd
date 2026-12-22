extends Node
## Anonymous play stats for Hatchery Signals (the toolkit's
## telemetry/signals_client.gd) for the whole launch: watches the round in
## main.gd for its start and end (run reports, run_report.gd), turns progress
## into once-per-install milestones, and follows the opt-out setting.
const SignalsClient = preload("res://addons/hatchery/telemetry/signals_client.gd")
const SignalsConfig = preload("res://addons/hatchery/telemetry/signals_config.gd")
const RunReport = preload("res://scripts/run_report.gd")
const POLL_SECONDS: float = 1.0

var game: Node2D
var client: SignalsClient
var _was_active: bool = false
var _poll_left: float = POLL_SECONDS
## The campaign was not yet won when first seen, so winning it is a real finish.
var _campaign_open: bool = false
## Whether the Pope was already won when this round began: only the round that wins him is a win.
var _won_before: bool = false


func _init(owner_game: Node2D) -> void:
	game = owner_game
	name = "AnalyticsWiring"


func _ready() -> void:
	client = SignalsClient.new()
	add_child(client)
	client.is_playing = func() -> bool: return game.round_active and not game.title_active
	# A tools/ script driving the game (a custom SceneTree), or a game with
	# saving switched off (captures), never reports.
	var allowed: bool = SignalsConfig.allowed() and get_tree().get_script() == null and game.persistence_enabled
	client.start("res://data/analytics.json", allowed, share_setting(), false)


func share_setting() -> bool:
	return bool(game.settings.values.get(SignalsClient.SETTING_KEY, true))


## The settings screen's toggle: store, save and follow it.
func set_share(enabled: bool) -> void:
	game.settings.values[SignalsClient.SETTING_KEY] = enabled
	game.settings_wiring.queue_save()
	client.set_enabled(enabled)


func _process(delta: float) -> void:
	if not game.catalog_ready:
		return
	var active: bool = game.round_active
	if active and not _was_active:
		_won_before = game.progression.abbey_pope_won
		client.run_started(RunReport.started(game.progression))
	elif _was_active and not active:
		var outcome: String = "finished"
		if game.title_active:
			outcome = "abandoned"
		elif game.progression.abbey_pope_won and not _won_before:
			outcome = "won"
		client.run_ended(RunReport.ended(game.progression, outcome, game.round_recruits, client.run_seconds()))
		if outcome != "abandoned":
			client.milestone_once("first_round_finished")
	_was_active = active
	_poll_left -= delta
	if _poll_left > 0.0 or not client.is_enabled():
		return
	_poll_left = POLL_SECONDS
	for milestone_name in RunReport.milestones(game.progression):
		client.milestone_once(milestone_name)
	var won: bool = bool(game.progression.abbey_pope_won)
	if won and _campaign_open:
		client.game_completed()
	_campaign_open = not won
