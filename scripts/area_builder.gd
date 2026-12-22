extends RefCounted
## Builds the active area's world, crowds, lone wanderers and the gatherings that
## arrive with inscriptions or as opponents are convinced. The lists themselves
## stay on main; what each area holds is areas.gd and balance data.
const Areas = preload("res://scripts/areas.gd")
const Gathering = preload("res://scripts/gathering.gd")
const Encounter = preload("res://scripts/encounter.gd")
const Wanderers = preload("res://scripts/wanderers.gd")
const Balance = preload("res://addons/hatchery/core/balance.gd")
const Village = preload("res://scripts/village.gd")
const Market = preload("res://scripts/market.gd")
const Fair = preload("res://scripts/fair.gd")
const FairBoss = preload("res://scripts/fair_boss.gd")
const University = preload("res://scripts/university.gd")
const UniBoss = preload("res://scripts/uni_boss.gd")
const Rosecourt = preload("res://scripts/rosecourt.gd")
const RoseCourt = preload("res://scripts/rose_court.gd")
const Abbey = preload("res://scripts/abbey.gd")
const Guildmaster = preload("res://scripts/guildmaster.gd")
const AbbeyProcession = preload("res://scripts/abbey_procession.gd")
const WORLDS: Dictionary = {
	"bramblewick": Village, "bellmarket": Market, "lantern_fair": Fair,
	"university": University, "rosecourt": Rosecourt, "abbey": Abbey,
}
## Nodes on main that belong to the current map and are freed with it.
const MAP_NODES: Array[String] = ["encounter", "guildmaster", "fair_boss", "uni_boss", "rose_court", "rose_king", "pope", "abbey_procession", "helper", "market_helper", "fair_helper", "uni_helper", "rose_helper"]

var game: Node2D


func _init(owner_game: Node2D) -> void:
	game = owner_game


func rebuild() -> void:
	_clear()
	var area: String = game.progression.active_area
	# Only the needed world is built; a discarded spare would leak unfreed.
	var world: Node2D = WORLDS[area].new()
	world.name = "Village"
	game.add_child(world)
	game.move_child(world, 0)
	world.build_props(game.actors())
	_apply_world_size(world.WORLD_SIZE)
	game._footprints = _obstacle_footprints()
	game.atmosphere.dress(area, world, _village_props())
	if area == Abbey.AREA_ID:
		# The procession needs the props' footprints, and every guest needs the procession.
		game.abbey_procession = AbbeyProcession.new()
		game.abbey_procession.name = "Procession"
		world.add_child(game.abbey_procession)
		game.abbey_procession.bind(game.progression, game.actors(), world.WORLD_SIZE)
	for entry in Areas.groups(area):
		game.groups.append(_new_group(entry))
	add_unlocked_gatherings()
	if area == Rosecourt.AREA_ID:
		_open_court(world)
	_seed_wanderers()
	_add_wanderers()
	scatter_wanderers()
	if area == Fair.AREA_ID:
		game.fair_director.reset_round()
	game.player.clear_walk_target()
	game.player.position = game.area_start_position()
	game.player.get_node("Camera2D").reset_smoothing()


func _clear() -> void:
	game.nearest_group = null
	game.groups.clear()
	game.wanderers.clear()
	game.added_gatherings.clear()
	for actor in game.actors().get_children():
		if actor != game.player:
			game.actors().remove_child(actor)
			actor.queue_free()
	for key in MAP_NODES:
		game.set(key, null)
	var previous: Node = game.get_node_or_null("Village")
	if previous:
		game.remove_child(previous)
		previous.queue_free()


## The court sits on the garden's floor so its threads run under the guests.
func _open_court(world: Node2D) -> void:
	var salons: Dictionary = {}
	var entries: Array = Areas.groups(Rosecourt.AREA_ID)
	for index in range(entries.size()):
		salons[String(entries[index].id)] = game.groups[index]
	game.rose_court = RoseCourt.new()
	game.rose_court.name = "Whispers"
	world.add_child(game.rose_court)
	game.rose_court.bind(salons, game.progression)


## Why this area's authored people cannot gather, or "" when they all can.
## Asked before travelling, so a bad data entry never strands the player.
func validate(area: String) -> String:
	for entry in Areas.groups(area) + Areas.stage_groups(area):
		if not entry.has("people"):
			continue
		var probe := Gathering.new()
		probe.listener_profiles.assign(Areas.profiles(area, entry.people))
		var error: String = probe.validate_profiles()
		probe.free()
		if not error.is_empty():
			return error
	return ""


## One audience from balance data. `people` names individuals with their own
## thresholds; `count` makes alike villagers instead. The fair's entries also
## carry their Distraction, any show and their habits. `lone` is a wanderer.
func _new_group(entry: Dictionary, coat_offset: int = 0, lone: bool = false) -> Node2D:
	var area: String = game.progression.active_area
	var gathering := Gathering.new()
	gathering.group_name = String(entry.title)
	gathering.position = Balance.vec(entry.at) if entry.has("at") else Vector2.ZERO
	gathering.coat_offset = coat_offset
	gathering.show_caption = not lone and not Areas.is_quiet(area)
	gathering.spread = Areas.huddle(area)
	gathering.zone = String(entry.get("zone", ""))
	gathering.procession = game.abbey_procession
	if entry.has("people"):
		gathering.listener_profiles.assign(Areas.profiles(area, entry.people))
	else:
		gathering.listener_count = int(entry.count)
	if entry.has("type"):
		gathering.configure_village_type(String(entry.type))
	if entry.has("base_donation"):
		gathering.npc_type = "merchant"
		gathering.conviction_required = float(entry.conviction)
		gathering.donation = game.progression.merchant_donation()
	if entry.has("distraction"):
		gathering.distraction = int(entry.distraction)
		gathering.act_show = entry.get("show", {})
		gathering.still_only = bool(entry.get("still_only", false))
		gathering.rebuttals_per_visit = int(entry.get("rebuttals", 0))
		gathering.rebuttals_left = gathering.rebuttals_per_visit
	gathering.configure_market(game.progression)
	gathering.recruited.connect(game._on_recruited)
	gathering.phrase_spoken.connect(game.game_audio.on_phrase)
	game.actors().add_child(gathering)
	return gathering


## Adds every gathering earned so far and not yet present: Bramblewick's
## invitations and merchants, then the people each convinced boss sends. Returns
## whether any arrived.
func add_unlocked_gatherings() -> bool:
	var area: String = game.progression.active_area
	var before: int = game.groups.size()
	if area == Areas.FIRST:
		for entry in Balance.list("village.invited_gatherings"):
			_add_once(String(entry.key), entry, game.progression.has_unlock(entry.key))
		_add_once("merchant_unlock", Balance.dict("village.merchants"), game.progression.has_unlock("merchant_unlock"))
	for entry in Areas.stage_groups(area):
		_add_once("stage_%d" % int(entry.stage), entry, game.progression.area_stage() >= int(entry.stage))
	return game.groups.size() != before


func _add_once(key: String, entry: Dictionary, earned: bool) -> void:
	if earned and not game.added_gatherings.has(key):
		game.groups.append(_new_group(entry))
		game.added_gatherings[key] = true


## Brings the map up to date with inscriptions bought between rounds, when
## moving wanderers off a new group is safe.
func apply_upgrades() -> void:
	var grown: bool = add_unlocked_gatherings()
	if _add_wanderers() or grown:
		scatter_wanderers()
	configure_audiences()
	if is_instance_valid(game.rose_court):
		game.rose_court.reset_round()
	if is_instance_valid(game.abbey_procession):
		game.abbey_procession.refresh()


## Re-reads who will listen (introductions, prepared arguments, trust) and what
## merchants give, after a purchase or a change of arguments.
func configure_audiences() -> void:
	for group in game.audiences():
		group.configure_market(game.progression)
		if group.npc_type == "merchant":
			group.donation = game.progression.merchant_donation()
	if is_instance_valid(game.uni_boss):
		game.uni_boss.prepared_from(game.progression)
		game.uni_boss.queue_redraw()


func _seed_wanderers() -> void:
	if game.wanderer_seed != 0:
		game._wanderer_rng.seed = game.wanderer_seed
	else:
		game._wanderer_rng.randomize()


## Adds lone wanderers up to the area's current count (Busy Stalls raises
## Bellmarket's). Returns whether any joined; the caller scatters them.
func _add_wanderers() -> bool:
	var entries: Array[Dictionary] = _wanderer_entries()
	var before: int = game.wanderers.size()
	for index in range(before, entries.size()):
		game.wanderers.append(_new_group(entries[index], index, true))
	return game.wanderers.size() != before


func _wanderer_entries() -> Array[Dictionary]:
	var area: String = game.progression.active_area
	var entries: Array[Dictionary] = []
	if area == Areas.FIRST:
		for index in range(Balance.integer("village.wanderers.count")):
			entries.append({"title": Wanderers.TITLE, "count": 1})
		return entries
	var lone: Dictionary = Balance.dict(Areas.path(area, "wanderers"))
	var people: Array = lone.people
	if area == Market.AREA_ID:
		people = people.slice(0, game.progression.market_wanderer_count())
	for person in people:
		entries.append({"title": Wanderers.TITLE, "people": [person]})
	if area == Fair.AREA_ID:
		for entry in entries:
			entry.merge({"zone": lone.zone, "distraction": lone.distraction})
		for index in range(int(lone.stilts.count)):
			entries.append({"title": Wanderers.TITLE, "people": ["Stilt-walker"], "zone": lone.zone, "distraction": lone.stilts.distraction})
	return entries


## Moves every wanderer to a fresh spot clear of prop art, the groups present
## now, the entrance and wherever a boss stands.
func scatter_wanderers() -> void:
	if game.wanderers.is_empty():
		return
	var avoid: Array[Vector2] = [game.area_start_position()]
	avoid.append_array(_kept_clear())
	for group in game.groups:
		avoid.append(group.position)
	var spots: Array[Vector2] = Wanderers.scatter(game._wanderer_rng, _village_props(), avoid, game.wanderers.size(), Wanderers.area_for(game.world_size))
	for index in range(game.wanderers.size()):
		# A crowded map leaves surplus wanderers out of the round rather than overlapping art.
		game.wanderers[index].visible = index < spots.size()
		game.wanderers[index].position = spots[index] if index < spots.size() else Vector2(-10000, -10000)


## Ground a lone wanderer never starts on: bosses, stages and the Pope's floor.
func _kept_clear() -> Array[Vector2]:
	var spots: Array[Vector2] = []
	match game.progression.active_area:
		Areas.FIRST:
			spots.append(Encounter.CENTER)
		Market.AREA_ID:
			spots.append_array(Guildmaster.stops())
		Fair.AREA_ID:
			for entry in Balance.list("fair.stages") + FairBoss.profiles():
				spots.append(Balance.vec(entry.at))
		University.AREA_ID:
			for boss in UniBoss.profiles():
				spots.append(Balance.vec(boss.at))
		Abbey.AREA_ID:
			spots.append(Balance.vec(Balance.value("abbey.pope.at")))
			spots.append_array([Vector2(1120, 430), Vector2(880, 430), Vector2(1360, 430)])
	return spots


## Fits the camera and the player's walkable area to the map just built.
func _apply_world_size(size: Vector2) -> void:
	game.world_size = size
	game.player.world_bounds = Rect2(Vector2(55, 55), size - Vector2(110, 110))
	var camera: Camera2D = game.player.get_node("Camera2D")
	camera.limit_right = int(size.x)
	camera.limit_bottom = int(size.y)
	fit_camera()


## A wide layout shows more of each place, but never past its edges: the camera
## zooms in only as far as the visible rect needs to stay inside the map.
func fit_camera() -> void:
	if game.world_size.x <= 0.0 or game.world_size.y <= 0.0:
		return
	var camera: Camera2D = game.player.get_node("Camera2D")
	var visible: Vector2 = game.get_viewport().get_visible_rect().size
	var fit: float = maxf(1.0, maxf(visible.x / game.world_size.x, visible.y / game.world_size.y))
	camera.zoom = Vector2(fit, fit)


func _village_props() -> Array[Node]:
	var props: Array[Node] = []
	for child in game.actors().get_children():
		# Village props plus Bellmarket's bell and district signs.
		if child.has_method("visual_rect"):
			props.append(child)
	return props


func _obstacle_footprints() -> Array[Node]:
	var footprints: Array[Node] = []
	for shape_node in game.actors().find_children("*", "CollisionShape2D", true, false):
		if shape_node.is_in_group("helper_obstacle_shape"):
			footprints.append(shape_node)
	return footprints
