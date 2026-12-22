extends Node2D
## One visible, nonblocking recruiter. Main supplies only active-round time.
## A conservative grid uses the actual prop footprints, not decorative artwork.
const Balance = preload("res://addons/hatchery/core/balance.gd")
const NavGrid = preload("res://scripts/nav_grid.gd")
const Painted = preload("res://scripts/painted.gd")
const FigureArt = preload("res://scripts/figure_art.gd")
const CELL: float = NavGrid.CELL
const START_OFFSET := Vector2(-24, 24)
## Each helper's robe and where they stand beside the cultist at a round's start.
const ROBES: Dictionary = {
	"teal": {"robe": "528c83", "hood": "69a699", "sash": "dac5ee", "start": START_OFFSET},
	"amber": {"robe": "b5793a", "hood": "d49a4c", "sash": "f3e2b0", "start": Vector2(24, 24)},
	"moss": {"robe": "5f7a3a", "hood": "7f9a4c", "sash": "e6e0a8", "start": Vector2(0, 40)},
	"white": {"robe": "e9e6ee", "hood": "f6f4f8", "sash": "8a7fb0", "start": Vector2(-48, 24)},
	"purple": {"robe": "5a2a8c", "hood": "7a4ab0", "sash": "e0c06a", "start": Vector2(48, 24)},
}
const STAND_OFFSET := Vector2(0, 28)
const MAX_STEP: float = 1.0 / 60.0
## Floating-point slack when comparing accumulated per-frame time to a fixed interval.
const TIME_EPSILON: float = 0.000001

## Where people carry no text (areas.gd `quiet`) a ring shows the listener's conviction instead.
var show_caption: bool = true
## Tuning (main retunes it per area and upgrades) and robe colours (wear()).
var walk_speed: float = Balance.number("helper.walk_speed")
var phrase_seconds: float = Balance.number("helper.phrase_seconds")
var conviction_per_phrase: float = Balance.number("helper.conviction_per_phrase")
var title: String = "Helper"
## A short line about who they are; shown when the cultist stands beside them.
var story: String = ""
var role: String = ""
var robe := Color("528c83")
var hood := Color("69a699")
var sash := Color("dac5ee")
var start_offset := START_OFFSET
## Fair hearing: a negative `interest` means outside the fair (always heard).
## The Barker's `distraction_cut` lowers the group it speaks to, for everyone.
var interest: int = -1
var distraction_cut: int = 0
## Other helpers; a listener one of them is walking to is never chosen twice.
var rivals: Array[Node2D] = []
var target_group: Node2D = null
var target_index: int = -1
var phrase_elapsed: float = 0.0
var conviction: float = 0.0
var completed_recruits: int = 0
var active: bool = false
var speaking: bool = false
var path: PackedVector2Array = []
var _target_spot := Vector2.ZERO
## The listener node _target_spot belongs to; targets assigned elsewhere skip the check.
var _spot_listener: Node2D = null
var navigation := AStarGrid2D.new()
var _cloth_trail := Vector2.ZERO
# Bounds repeated full sweeps within one advance() call once a search finds
# no reachable eligible listener; advance() clears it for the next call.
var _search_exhausted: bool = false
## Counts full _choose_target sweeps; diagnostic and test-observable only.
var search_attempts: int = 0


func _init() -> void:
	material = Painted.figure()


## Dress as one of ROBES; teal is the default look.
func wear(colour: String) -> void:
	var look: Dictionary = ROBES[colour]
	robe = Color(String(look.robe))
	hood = Color(String(look.hood))
	sash = Color(String(look.sash))
	start_offset = look.start


## The cut this helper would add to `group`, beyond what it already brings there.
func extra_cut(group: Node2D) -> int:
	return maxi(0, distraction_cut - group.barker_cut)


func can_hear_me(group: Node2D) -> bool:
	return interest < 0 or group.hears(interest, extra_cut(group))


func configure_navigation(actors: Node2D, world_size: Vector2) -> void:
	navigation = NavGrid.build(actors, world_size)


func reset_round(at: Vector2) -> void:
	position = at + start_offset
	completed_recruits = 0
	_cloth_trail = Vector2.ZERO
	_clear_target()
	set_active(false)


func set_active(value: bool) -> void:
	active = value
	if not active:
		speaking = false
		_cloth_trail = Vector2.ZERO
	queue_redraw()


func advance(delta: float, groups: Array[Node2D]) -> void:
	if not active:
		return
	_search_exhausted = false
	search_attempts = 0
	# Bounded steps also handle a long render frame or the final clamped slice.
	var remaining: float = maxf(delta, 0.0)
	while remaining > TIME_EPSILON:
		var step: float = minf(remaining, MAX_STEP)
		_advance_step(step, groups)
		remaining -= step
	queue_redraw()


func _advance_step(delta: float, groups: Array[Node2D]) -> void:
	if not is_instance_valid(target_group) or target_index < 0 or not target_group.is_listener_eligible(target_index) or target_group.listeners[target_index].following or _target_moved():
		_clear_target()
		if not _search_exhausted:
			_choose_target(groups)
			_search_exhausted = target_index < 0
	if target_index < 0:
		_cloth_trail = _cloth_trail.move_toward(Vector2.ZERO, delta * 25.0)
		return
	var remaining: float = delta
	while not path.is_empty() and remaining > 0.0:
		var distance: float = global_position.distance_to(path[0])
		var movement: Vector2 = global_position.direction_to(path[0])
		var used: float = minf(remaining, distance / walk_speed)
		global_position = global_position.move_toward(path[0], walk_speed * used)
		_cloth_trail = _cloth_trail.lerp(-movement * 5.0, 0.2)
		remaining -= used
		if global_position.distance_to(path[0]) < 0.001:
			path.remove_at(0)
		else:
			break
	speaking = path.is_empty()
	if not speaking:
		return
	_cloth_trail = _cloth_trail.move_toward(Vector2.ZERO, remaining * 25.0)
	phrase_elapsed += remaining
	var heard: bool = can_hear_me(target_group)
	if not heard:
		# The same fast drain as the cultist's; once nothing is left, try elsewhere.
		conviction = maxf(0.0, conviction - target_group.drain_rate(target_index) * remaining)
		if conviction <= 0.0:
			_clear_target()
			return
	if phrase_elapsed + TIME_EPSILON >= phrase_seconds:
		phrase_elapsed = maxf(0.0, phrase_elapsed - phrase_seconds)
		if not heard:
			return
		conviction += conviction_per_phrase
		if conviction >= target_group.listener_conviction_required(target_index):
			if target_group.recruit_listener(target_index, maxi(interest, 0), extra_cut(target_group)):
				completed_recruits += 1
			_clear_target()


## A beckoned wanderer that walked off the spot this helper pathed to needs a fresh path.
func _target_moved() -> bool:
	var listener: Node2D = target_group.listeners[target_index]
	return listener == _spot_listener and listener.global_position.distance_to(_target_spot) > CELL


func _cell(at: Vector2) -> Vector2i:
	return Vector2i((at / CELL).floor())


func _choose_target(groups: Array[Node2D]) -> void:
	search_attempts += 1
	var from: Vector2i = _cell(global_position)
	if not navigation.is_in_boundsv(from) or navigation.is_point_solid(from):
		return
	var best_distance: float = INF
	for group in groups:
		for index in range(group.listeners.size()):
			if group.listeners[index].following or not group.is_listener_eligible(index) or _claimed(group, index):
				continue
			if not can_hear_me(group):
				break
			var destination: Vector2 = group.listeners[index].global_position + STAND_OFFSET
			var to: Vector2i = _cell(destination)
			if not navigation.is_in_boundsv(to) or navigation.is_point_solid(to):
				continue
			var candidate: PackedVector2Array = navigation.get_point_path(from, to)
			if candidate.is_empty():
				continue
			var distance: float = global_position.distance_to(candidate[0])
			for point in range(1, candidate.size()):
				distance += candidate[point - 1].distance_to(candidate[point])
			if distance < best_distance:
				best_distance = distance
				target_group = group
				target_index = index
				_target_spot = group.listeners[index].global_position
				_spot_listener = group.listeners[index]
				path = candidate


func _claimed(group: Node2D, index: int) -> bool:
	for rival in rivals:
		if is_instance_valid(rival) and rival.target_group == group and rival.target_index == index:
			return true
	return false


func _clear_target() -> void:
	target_group = null
	target_index = -1
	_spot_listener = null
	phrase_elapsed = 0.0
	conviction = 0.0
	speaking = false
	path.clear()


func _draw() -> void:
	FigureArt.shadow(self, 14)
	# A small coloured hood and sash distinguish each helper from the cultist.
	var ink: Color = robe.darkened(0.6)
	var cloth := PackedVector2Array([Vector2(-7, -24), Vector2(7, -24), Vector2(12, -2) + _cloth_trail, Vector2(0, 0) + _cloth_trail, Vector2(-12, -2) + _cloth_trail])
	draw_colored_polygon(cloth, robe)
	draw_colored_polygon(PackedVector2Array([Vector2(3, -24), Vector2(7, -24), Vector2(12, -2) + _cloth_trail, Vector2(5, -1) + _cloth_trail]), Color(ink, 0.3))
	draw_line(Vector2(-10, -4) + _cloth_trail, Vector2(10, -4) + _cloth_trail, Color(sash, 0.7), 1.2, true)
	FigureArt.outline(self, cloth, ink, 1.4)
	draw_line(Vector2(-7, -21), Vector2(7, -5) + _cloth_trail, sash, 3, true)
	draw_colored_polygon(PackedVector2Array([Vector2(-8, -35), Vector2(4, -46) - _cloth_trail * 0.3, Vector2(9, -34)]), hood)
	draw_circle(Vector2(0, -29), 11.8, ink)
	draw_circle(Vector2(0, -29), 10.8, hood)
	draw_arc(Vector2(0, -29), 9, PI * 1.05, PI * 1.6, 12, Color(hood.lightened(0.45), 0.8), 1.8, true)
	draw_circle(Vector2(0, -28), 7.2, Color("22303a"))
	for x in [-2.5, 2.5]:
		draw_circle(Vector2(x, -28), 2.2, Color(1.0, 0.9, 0.6, 0.22))
		draw_circle(Vector2(x, -28), 1.1, Color("fff1d0"))
	var caption: String = title if active else title + " / resting"
	if speaking and is_instance_valid(target_group):
		var target: Vector2 = to_local(target_group.listeners[target_index].global_position)
		draw_arc(target, 14, 0, TAU, 24, Color("e5d3f5"), 1.5, true)
		if not show_caption:
			var share: float = conviction / maxf(1.0, target_group.listener_conviction_required(target_index))
			draw_arc(target, 14, -PI * 0.5, -PI * 0.5 + TAU * clampf(share, 0.0, 1.0), 24, sash, 3.5, true)
		caption = "%s / %d of %d" % [title, int(conviction), int(target_group.listener_conviction_required(target_index))]
		if not can_hear_me(target_group):
			caption = "%s / not heard..." % title
		draw_line(Vector2(-13, 9), Vector2(13, 9), robe.darkened(0.25), 3)
		draw_line(Vector2(-13, 9), Vector2(-13 + 26 * phrase_elapsed / phrase_seconds, 9), sash, 3)
	if not show_caption:
		return
	var font := ThemeDB.fallback_font
	var width: float = font.get_string_size(caption, HORIZONTAL_ALIGNMENT_LEFT, -1, 12).x
	draw_rect(Rect2(-width * 0.5 - 5, -60, width + 10, 19), Color(0.17, 0.13, 0.24, 0.9))
	draw_string(font, Vector2(-width * 0.5, -46), caption, HORIZONTAL_ALIGNMENT_LEFT, -1, 12, Color("fff1d0"))
