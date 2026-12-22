extends Control
## The picture behind the campaign's ending page: the abbey on its hill, the road
## full of lantern-bearers, and the cultist beside the Pope with the leaders who
## stood by. Golden morning when all of them did; otherwise dusk, with an unlit
## lantern where each missing one would be.

const Painted = preload("res://scripts/painted.gd")
const Masonry = preload("res://scripts/masonry.gd")
const Ground = preload("res://scripts/ground_detail.gd")
const Abbey = preload("res://scripts/abbey.gd")
const Leader = preload("res://scripts/leader.gd")
const Pope = preload("res://scripts/pope.gd")
const Player = preload("res://scripts/player.gd")
const Listener = preload("res://scripts/listener.gd")
const DonationPopup = preload("res://scripts/donation_popup.gd")

const STAGE := Vector2(1920, 1080)
const CHURCH := Vector2(610, 566)
const CHURCH_SCALE: float = 1.08
## Where each leader stands on the near hill, about the two in the middle.
const PLACES: Dictionary[String, Vector2] = {
	"priest": Vector2(400, 936), "guildmaster": Vector2(262, 954), "ringmaster": Vector2(124, 976),
	"rector": Vector2(858, 942), "king": Vector2(996, 962),
}
const CULTIST_AT := Vector2(560, 954)
const POPE_AT := Vector2(706, 940)
const FIGURE_SCALE: float = 2.7
## The road from the abbey's steps down to the near hill, and its half width.
const ROAD: Array = [[Vector2(610, 572), 34.0], [Vector2(660, 630), 40.0], [Vector2(770, 690), 50.0], [Vector2(800, 750), 62.0], [Vector2(700, 820), 80.0], [Vector2(620, 900), 110.0]]
const ROLES: Array = [["Baker", ""], ["", "ordinary"], ["", "guild"], ["Maid", "servant"], ["", "pilgrim"], ["", "student"], ["Monk", "brother"], ["", "noble"]]
const COATS: Array[Color] = [Color("b99b55"), Color("c07a62"), Color("5f8f8c"), Color("7a5a8a"), Color("a8905c"), Color("7a86b0")]
const MORNING: Dictionary = {"high": Color("4c5f9e"), "low": Color("ffd08a"), "sun": Color("fff0c0"), "cloud": Color("ffdcae"), "far": Color("a58aa8"), "mid": Color("8d9468"), "near": Color("7c9450"), "light": Color(1.0, 0.95, 0.86)}
const DUSK: Dictionary = {"high": Color("171636"), "low": Color("a0607c"), "sun": Color("f3e2ff"), "cloud": Color("7a5684"), "far": Color("463c68"), "mid": Color("3d4458"), "near": Color("39494a"), "light": Color(0.66, 0.60, 0.80)}

var time: float = 0.0
var complete: bool = false
var _palette: Dictionary = DUSK
var _missing: Array[String] = []
var _walkers: Array[Node2D] = []
var _stage := Node2D.new()
## Drawn once each time the page opens; only the light over it moves.
var _land := Node2D.new()
var _crowd := Node2D.new()
var _cast := Node2D.new()
var _light := Node2D.new()
var _pope: Pope


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	clip_contents = true
	add_child(_stage)
	_stage.add_child(_land)
	_land.draw.connect(_draw_land)
	for at in [[Vector2(-330, 6), "tower"], [Vector2(330, 6), "tower"], [Vector2(-420, 22), "cypress"], [Vector2(424, 24), "cypress"], [Vector2(0, 0), "church"]]:
		var building := Abbey.AbbeyProp.new()
		building.kind = at[1]
		building.position = CHURCH + at[0] * CHURCH_SCALE
		building.scale = Vector2.ONE * CHURCH_SCALE
		_stage.add_child(building)
	_crowd.y_sort_enabled = true
	_cast.y_sort_enabled = true
	for layer in [_crowd, _light, _cast]:
		_stage.add_child(layer)
	_light.material = Painted.additive()
	_light.draw.connect(_draw_light)
	resized.connect(_fit)
	_fit()


## Paints the scene for the leaders named in `stood`.
func present(stood: Array, whole: bool) -> void:
	complete = whole
	_palette = MORNING if whole else DUSK
	for layer in [_crowd, _cast]:
		for old in layer.get_children():
			layer.remove_child(old)
			old.queue_free()
	_missing.clear()
	for id in PLACES:
		if id in stood:
			var figure := Leader.Figure.new()
			figure.id = id
			_place(figure, PLACES[id])
		else:
			_missing.append(id)
	_pope = Pope.new()
	_pope.defeated = true
	_pope.at_table = true
	_place(_pope, POPE_AT)
	var cultist := Player.new()
	cultist.show_aura = false
	_place(cultist, CULTIST_AT)
	cultist.set_physics_process(false)
	_fill_road(10 + stood.size() * 4)
	for building in _stage.get_children():
		if building is Abbey.AbbeyProp:
			building.modulate = _palette.light
	_crowd.modulate = _palette.light
	_cast.modulate = Color.WHITE.lerp(_palette.light, 0.45)
	_land.queue_redraw()


func _place(figure: Node2D, at: Vector2) -> void:
	_cast.add_child(figure)
	# Only now: the Pope takes his place before the throne as he enters the tree.
	figure.position = at
	figure.scale = Vector2.ONE * FIGURE_SCALE


func _fill_road(count: int) -> void:
	_walkers.clear()
	for index in range(count):
		var along: float = 0.10 + 0.72 * index / maxf(1.0, count - 1.0)
		var spot: Array = _road_at(along)
		var person := Listener.new()
		person.role = ROLES[index % ROLES.size()][0]
		person.profile_type = ROLES[index % ROLES.size()][1]
		person.coat = COATS[index % COATS.size()]
		person.look = index * 37 + 5
		person.sharpness = 3.0
		person.phase = index * 1.3
		person.position = spot[0] + Vector2(float(spot[1]) * 0.62 * (-1.0 if index % 2 else 1.0) * (0.55 + 0.45 * (index % 3) / 2.0), 0)
		person.scale = Vector2.ONE * lerpf(0.55, 1.35, along)
		_crowd.add_child(person)
		_walkers.append(person)


## A point `along` the road, 0 at the abbey, and the road's half width there.
func _road_at(along: float) -> Array:
	var leg: float = clampf(along, 0.0, 0.999) * (ROAD.size() - 1)
	var index: int = int(leg)
	var from: Array = ROAD[index]
	var to: Array = ROAD[index + 1]
	var before: Vector2 = ROAD[maxi(index - 1, 0)][0]
	var after: Vector2 = ROAD[mini(index + 2, ROAD.size() - 1)][0]
	return [from[0].cubic_interpolate(to[0], before, after, fposmod(leg, 1.0)), lerpf(from[1], to[1], fposmod(leg, 1.0))]


func _process(delta: float) -> void:
	if not is_visible_in_tree():
		return
	if not DonationPopup.reduce_motion:
		time += delta
	if _pope != null:
		_pope.advance(delta, false, 1.0, 0.0)
	_light.queue_redraw()


## Fills the window, keeping the scene's left side, where everyone stands.
func _fit() -> void:
	var fit: float = maxf(size.x / STAGE.x, size.y / STAGE.y)
	_stage.scale = Vector2.ONE * fit
	_stage.position = Vector2(minf(0.0, (size.x - STAGE.x * fit) * 0.3), size.y - STAGE.y * fit)


func _draw_land() -> void:
	var sky := _land
	var middle: Color = _palette.high.lerp(_palette.low, 0.55)
	Painted.fade_rect(sky, Rect2(0, 0, 1920, 330), _palette.high, middle)
	Painted.fade_rect(sky, Rect2(0, 330, 1920, 330), middle, _palette.low)
	var rng := RandomNumberGenerator.new()
	rng.seed = 21
	if not complete:
		for star in range(150):
			sky.draw_circle(Vector2(rng.randf() * 1920, rng.randf() * 400), rng.randf_range(0.6, 1.8), Color(1, 0.96, 0.88, rng.randf_range(0.25, 0.85)))
		Painted.glow(sky, Vector2(1010, 150), 170, Color(0.86, 0.8, 1.0, 0.35))
		sky.draw_circle(Vector2(1010, 150), 38, Color("f4ecd8"))
		for mark in [Vector3(-10, -8, 8), Vector3(12, 6, 6), Vector3(-4, 14, 5)]:
			sky.draw_circle(Vector2(1010 + mark.x, 150 + mark.y), mark.z, Color("ddd0c4"))
	Painted.glow(sky, Vector2(610, 470), 620, Color(_palette.sun, 0.75 if complete else 0.22))
	for bank in range(26):
		var at := Vector2(rng.randf_range(-60, 1980), rng.randf_range(90, 470))
		for puff in range(4):
			Painted.shadow(sky, at + Vector2(puff * 58 - 90, rng.randf_range(-9, 9)), Vector2(rng.randf_range(60, 120), rng.randf_range(7, 17)), Color(_palette.cloud, 0.11))
	_draw_hills(rng)
	_draw_road()
	# The near hill, where the leaders stand.
	_draw_ridge(884, 26, 0.0042, 0.9, _palette.near.lightened(0.10), _palette.near.darkened(0.45), 1080)
	for blade in range(620):
		var x: float = rng.randf() * 1920
		var y: float = rng.randf_range(_ridge(x, 884, 26, 0.0042, 0.9) + 4, 1076)
		var tall: float = lerpf(7, 20, (y - 880) / 200.0)
		_land.draw_line(Vector2(x, y), Vector2(x + rng.randf_range(-5, 5), y - tall), _palette.near.lightened(rng.randf_range(-0.12, 0.24)), 2.2, true)
		if blade % 7 == 0:
			_land.draw_circle(Vector2(x, y - tall), 3.2, [Color("f1ead8"), Color("d9a0c0"), Color("f0d27a")][blade % 3].lerp(_palette.near, 0.0 if complete else 0.45))
	for id in _missing:
		_draw_unlit_lantern(PLACES[id])


func _draw_hills(rng: RandomNumberGenerator) -> void:
	_draw_ridge(520, 44, 0.0031, 0.4, _palette.far.lerp(_palette.low, 0.35), _palette.far, 700)
	_draw_ridge(580, 34, 0.0047, 2.1, _palette.far, _palette.far.lerp(_palette.mid, 0.6), 780)
	# The abbey's own hill rises under it.
	var hill := PackedVector2Array([Vector2(0, 1080)])
	var tints := PackedColorArray([_palette.mid.darkened(0.3)])
	for step in range(49):
		var x: float = step * 40.0
		var rise: float = exp(-pow((x - CHURCH.x) / 620.0, 4.0))
		hill.append(Vector2(x, lerpf(706, 560, rise) + sin(x * 0.02) * 4.0))
		tints.append(_palette.mid.lightened(0.16))
	hill.append(Vector2(1920, 1080))
	tints.append(_palette.mid.darkened(0.3))
	_land.draw_polygon(hill, tints)
	for clump in range(46):
		var x: float = rng.randf() * 1920
		if absf(x - 700) < 210:
			continue
		var at := Vector2(x, rng.randf_range(730, 850))
		var size: float = lerpf(13, 32, (at.y - 730) / 120.0)
		Painted.shadow(_land, at + Vector2(5, 3), Vector2(size * 1.2, size * 0.4), Color(0.1, 0.05, 0.15, 0.25))
		for leaf in range(16):
			var out: Vector2 = Vector2.from_angle(rng.randf() * TAU) * sqrt(rng.randf()) * size
			_land.draw_circle(at + out * Vector2(1, 0.8) - Vector2(0, size * 0.75), size * 0.36, _palette.mid.darkened(0.28).lerp(_palette.mid.lightened(0.12), clampf(0.5 - out.y / size * 0.6, 0.0, 1.0)))


static func _ridge(x: float, base: float, swell: float, rate: float, phase: float) -> float:
	return base + sin(x * rate + phase) * swell + sin(x * rate * 2.7 + phase * 3.0) * swell * 0.3


func _draw_ridge(base: float, swell: float, rate: float, phase: float, crest: Color, foot: Color, bottom: float) -> void:
	for step in range(48):
		var left: float = step * 40.0
		_land.draw_polygon(
			PackedVector2Array([Vector2(left, _ridge(left, base, swell, rate, phase)), Vector2(left + 40.5, _ridge(left + 40.0, base, swell, rate, phase)), Vector2(left + 40.5, bottom), Vector2(left, bottom)]),
			PackedColorArray([crest, crest, foot, foot]))


func _draw_road() -> void:
	var earth: Color = Color("d9c79c") if complete else Color("7d7088")
	for band in [[9.0, earth.darkened(0.3)], [0.0, earth]]:
		for step in range(60):
			var a: Array = _road_at(step / 60.0)
			var b: Array = _road_at((step + 1) / 60.0)
			_land.draw_colored_polygon(PackedVector2Array([a[0] - Vector2(a[1] + band[0], 0), a[0] + Vector2(a[1] + band[0], 0), b[0] + Vector2(b[1] + band[0], 1), b[0] - Vector2(b[1] + band[0], -1)]), band[1])


## A lantern no one came to light, set down where a leader would have stood.
func _draw_unlit_lantern(at: Vector2) -> void:
	Painted.shadow(_land, at, Vector2(38, 10), Color(0.05, 0.02, 0.1, 0.4))
	var ring := PackedVector2Array()
	for step in range(41):
		ring.append(at + Vector2.from_angle(step * TAU / 40.0) * Vector2(52, 15))
	_land.draw_polyline(ring, Color(0.84, 0.73, 1.0, 0.3), 2.0, true)
	_land.draw_rect(Rect2(at + Vector2(-13, -6), Vector2(26, 6)), Color("241d30"))
	_land.draw_rect(Rect2(at + Vector2(-10, -34), Vector2(20, 28)), Color("4a4560"))
	for x in [-10, 0, 10]:
		_land.draw_line(at + Vector2(x, -34), at + Vector2(x, -6), Color("241d30"), 2.4)
	_land.draw_colored_polygon(PackedVector2Array([at + Vector2(-15, -34), at + Vector2(15, -34), at + Vector2(0, -47)]), Color("241d30"))
	_land.draw_arc(at + Vector2(0, -50), 6, 0, TAU, 16, Color("241d30"), 2.4, true)


func _draw_light() -> void:
	if complete:
		for ray in range(11):
			var angle: float = PI + (ray + 0.5) * PI / 11.0 + sin(time * 0.12 + ray) * 0.04
			var glow: float = 0.07 + 0.04 * sin(time * 0.5 + ray * 1.9)
			var source := Vector2(610, 470)
			_light.draw_polygon(PackedVector2Array([source, source + Vector2.from_angle(angle - 0.055) * 900, source + Vector2.from_angle(angle + 0.055) * 900]), PackedColorArray([Color(1, 0.86, 0.55, glow * 1.3), Color(1, 0.86, 0.55, 0), Color(1, 0.86, 0.55, 0)]))
	for building in _stage.get_children():
		if building is Abbey.AbbeyProp:
			for lamp in building.lights():
				Painted.glow(_light, building.position + lamp[0] * CHURCH_SCALE, lamp[1] * (1.15 if complete else 1.5), Color(lamp[2], lamp[2].a * (0.9 + 0.1 * sin(time * 2.0 + building.position.x))))
	# Each walker carries a light, paler by day.
	var shine_by: float = 0.4 if complete else 1.0
	for index in range(_walkers.size()):
		var person: Node2D = _walkers[index]
		var at: Vector2 = person.position + Vector2(11 * (1 if index % 2 else -1), -15) * person.scale
		var flicker: float = 0.85 + 0.15 * sin(time * 6.0 + index * 2.3)
		Painted.glow(_light, at, 34 * person.scale.x, Color(1.0, 0.68, 0.3, 0.55 * flicker * shine_by))
		Painted.glow(_light, at, 9 * person.scale.x, Color(1.0, 0.86, 0.55, flicker * shine_by))
	# Paper lanterns go up from the hill: a skyful when no one is missing.
	var aloft: int = 34 if complete else 5
	for index in range(aloft):
		var rise: float = fposmod(index * 0.618 + time * 0.012, 1.0)
		var at := Vector2(fposmod(index * 211.0, 1240.0) + sin(time * 0.35 + index) * 16.0, lerpf(690, -30, rise))
		var size: float = 7.0 + index % 4 * 2.5
		var shine: float = minf(1.0, sin(rise * PI) * 2.5)
		Painted.glow(_light, at, size * 4.2, Color(1.0, 0.6, 0.25, 0.4 * shine))
		_light.draw_colored_polygon(PackedVector2Array([at + Vector2(-size * 0.7, -size), at + Vector2(size * 0.7, -size), at + Vector2(size * 0.5, size), at + Vector2(-size * 0.5, size)]), Color(1.0, 0.52, 0.16, (0.55 if complete else 0.8) * shine))
