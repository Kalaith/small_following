extends Node2D
## The Lantern Fair: radial lanes around the big top. Ground, stages and the
## ring's hoop markers are floor drawing; carousel, tent and stalls are Y-sorted
## props with real layer-2 footprints. Artwork is original procedural geometry.
## People, Distraction and shows are balance data ("fair.*").

const Village = preload("res://scripts/village.gd")
const Fonts = preload("res://scripts/fonts.gd")
const DrawShapes = preload("res://addons/hatchery/draw/shapes.gd")
const Painted = preload("res://scripts/painted.gd")
const Masonry = preload("res://scripts/masonry.gd")
const Sketch = preload("res://scripts/sketch.gd")
const Ground = preload("res://scripts/ground_detail.gd")
const Balance = preload("res://addons/hatchery/core/balance.gd")
## Room round a prop's art for its soft shadow, eaves and finials.
const MARGIN: float = 48.0
const WORLD_SIZE := Vector2(1560, 1100)
const AREA_ID: String = "lantern_fair"

const PROP_LAYOUT = [
	{"kind": "carousel", "at": Vector2(390, 300)},
	{"kind": "bigtop", "at": Vector2(780, 268)},
	{"kind": "stall", "at": Vector2(330, 735), "tint": Color("c9705a")},
	{"kind": "stall", "at": Vector2(95, 700), "tint": Color("b9934b")},
	{"kind": "stall", "at": Vector2(1165, 700), "tint": Color("5f8db0")},
	{"kind": "stall", "at": Vector2(1460, 560), "tint": Color("a46aa0")},
	{"kind": "post", "at": Vector2(668, 1012)},
	{"kind": "post", "at": Vector2(892, 1012)},
	{"kind": "post", "at": Vector2(1040, 470)},
	{"kind": "post", "at": Vector2(520, 610)},
	{"kind": "tree", "at": Vector2(85, 175), "variant": 0},
	{"kind": "tree", "at": Vector2(1480, 175), "variant": 1},
	{"kind": "tree", "at": Vector2(95, 925), "variant": 1},
	{"kind": "tree", "at": Vector2(1480, 960), "variant": 0},
	{"kind": "flowers", "at": Vector2(1290, 980), "variant": 1},
	{"kind": "flowers", "at": Vector2(250, 1010), "variant": 0},
	{"kind": "bench", "at": Vector2(1000, 990)},
]

## Ground points under each string of lanterns.
const LANTERN_STRINGS: Array = [
	[Vector2(668, 980), Vector2(780, 940), Vector2(892, 980)],
	[Vector2(240, 600), Vector2(470, 640), Vector2(700, 600)],
	[Vector2(860, 600), Vector2(1040, 440), Vector2(1220, 430), Vector2(1420, 470)],
	[Vector2(160, 520), Vector2(380, 470), Vector2(640, 520)],
]
const LANTERN_TINTS: Array[Color] = [Color("f2b84b"), Color("e86f4f"), Color("f6d77a")]

var _props_built: bool = false
## This one is the twin drawing the picture; see sketch.gd.
var sketching: bool = false
var _page: SubViewport


## What changes in a round (the lit stage, shows, hoops) is drawn over the ground
## on its own, so the painted floor is only ever drawn once.
var _marks := Node2D.new()


func _ready() -> void:
	if sketching:
		material = Painted.ground()
	else:
		_page = Sketch.of(self, Rect2(Vector2.ZERO, WORLD_SIZE))
	add_child(_marks)
	_marks.draw.connect(_draw_marks)
## Index of the stage the cultist stands on, or -1; set by the fair director.
var active_stage: int = -1
## Ringmaster's hoops: positions, the lit index (-1 hides them) and a Bravo flash.
var hoops: Array[Vector2] = []
var lit_hoop: int = -1
var bravo_left: float = 0.0
## Active shows: [{at, radius}] so their reach glows on the ground.
var show_rings: Array[Dictionary] = []


## Whether a show with this schedule is running `clock` seconds into the round.
static func show_running(show: Dictionary, clock: float) -> bool:
	var start: float = float(show.start)
	if clock < start:
		return false
	return fmod(clock - start, float(show.period)) < float(show.seconds)


## Seconds until this schedule's next bell, from `clock`.
static func next_bell(show: Dictionary, clock: float) -> float:
	var start: float = float(show.start)
	if clock < start:
		return start - clock
	var period: float = float(show.period)
	return period - fmod(clock - start, period)


func build_props(actors: Node2D) -> void:
	if _props_built:
		return
	_props_built = true
	for entry in PROP_LAYOUT:
		var prop: Node2D
		var kind: String = String(entry["kind"])
		if kind in ["tree", "flowers", "bench"]:
			prop = Village.VillageProp.new()
			prop.kind = kind
			prop.variant = int(entry.get("variant", 0))
		else:
			prop = FairProp.new()
			prop.kind = kind
			prop.tint = entry.get("tint", Color("c9705a"))
		prop.position = entry["at"]
		prop.name = "Fair_%s_%d" % [kind.capitalize(), actors.get_child_count()]
		actors.add_child(prop)
		prop.add_footprint()


func set_stage(index: int) -> void:
	if index != active_stage:
		active_stage = index
		_marks.queue_redraw()


func set_hoops(points: Array[Vector2], lit: int, bravo: float) -> void:
	if lit != lit_hoop or points.size() != hoops.size() or not is_equal_approx(bravo, bravo_left):
		hoops = points
		lit_hoop = lit
		bravo_left = bravo
		_marks.queue_redraw()


func set_show_rings(rings: Array[Dictionary]) -> void:
	if rings != show_rings:
		show_rings = rings
		_marks.queue_redraw()


func _draw() -> void:
	if _page != null:
		_page.show_on(self)
		return
	draw_rect(Rect2(Vector2.ZERO, WORLD_SIZE), Color("8f9f6c"))
	DrawShapes.oval(self, Vector2(300, 200), Vector2(360, 230), Color("98a874"))
	DrawShapes.oval(self, Vector2(1260, 900), Vector2(380, 260), Color("879863"))
	Ground.meadow(self, Rect2(Vector2.ZERO, WORLD_SIZE), 620, 130, Color("728a4d"), [Color("f3e9bf"), Color("e9a9b0"), Color("c9b4e4")], _is_lane)
	# Trodden lanes radiate from the gate to every attraction.
	var lanes: Array[PackedVector2Array] = [
		PackedVector2Array([Vector2(780, 1100), Vector2(780, 860), Vector2(780, 600)]),
		PackedVector2Array([Vector2(780, 820), Vector2(520, 760), Vector2(240, 680)]),
		PackedVector2Array([Vector2(780, 820), Vector2(1040, 760), Vector2(1350, 650)]),
		PackedVector2Array([Vector2(700, 560), Vector2(470, 450), Vector2(260, 420)]),
		PackedVector2Array([Vector2(860, 560), Vector2(1080, 380), Vector2(1280, 300)]),
		PackedVector2Array([Vector2(240, 680), Vector2(350, 900), Vector2(500, 1000)]),
	]
	for lane in lanes:
		draw_polyline(lane, Color("ad9c72"), 96.0, true)
		draw_polyline(lane, Color("c8b88d"), 84.0, true)
		for point in lane:
			draw_circle(point, 42.0, Color("c8b88d"))
	_strew_lanes(lanes)
	# Sawdust ring of the big top, open to the lanes in front of the tent.
	DrawShapes.oval(self, Vector2(780, 440), Vector2(176, 120), Color("a98a5d"))
	DrawShapes.oval(self, Vector2(780, 440), Vector2(164, 110), Color("d8bf8a"))
	DrawShapes.oval(self, Vector2(780, 440), Vector2(150, 100), Color("e2cd9c"))
	Masonry.gravel(self, Rect2(690, 380, 180, 120), Color("dcc48e"), 170, 131)
	for star in range(5):
		var at := Vector2(780, 440) + Vector2.from_angle(star * TAU / 5.0 - PI * 0.5) * Vector2(104, 66)
		draw_colored_polygon(DrawShapes.polygon_points(at, 13, 5, 0.42), Color("c26a4a", 0.6))
	var kerb := PackedVector2Array()
	for index in range(73):
		kerb.append(Vector2(780, 440) + Vector2.from_angle(index * TAU / 72.0) * Vector2(158, 106))
	draw_polyline(kerb, Color("b04a45"), 3.0, true)
	_draw_juggling_boards(Vector2(1275, 255))
	for stage in Balance.list("fair.stages"):
		_draw_stage(stage)
	for points in LANTERN_STRINGS:
		_draw_lanterns(points)
	draw_string(Fonts.DISPLAY, Vector2(706, 1080), "LANTERN FAIR", HORIZONTAL_ALIGNMENT_LEFT, -1, 26, Color("5f5a3e"))


func _draw_marks() -> void:
	for ring in show_rings:
		Painted.glow(_marks, ring.at, float(ring.radius) * 1.05, Color(1.0, 0.82, 0.42, 0.16))
		_marks.draw_arc(ring.at, float(ring.radius), 0, TAU, 72, Color(1.0, 0.82, 0.38, 0.5), 2.0, true)
	if active_stage >= 0:
		var stage: Dictionary = Balance.list("fair.stages")[active_stage]
		Painted.glow(_marks, Balance.vec(stage.at), float(stage.radius) * 2.0, Color(1.0, 0.85, 0.45, 0.4))
		_marks.draw_arc(Balance.vec(stage.at), float(stage.radius) + 10, 0, TAU, 48, Color("ffe08a"), 3.0, true)
		_draw_stage_name(_marks, stage, Color("fff1c9"))
	_draw_hoops()


func _draw_stage_name(canvas: Node2D, stage: Dictionary, tint: Color) -> void:
	var font := ThemeDB.fallback_font
	var caption: String = String(stage.title).to_upper() + " / STAGE"
	var width: float = font.get_string_size(caption, HORIZONTAL_ALIGNMENT_LEFT, -1, 11).x
	canvas.draw_string(font, Balance.vec(stage.at) + Vector2(-width * 0.5, float(stage.radius) * 0.6 + 20), caption, HORIZONTAL_ALIGNMENT_LEFT, -1, 11, tint)


## Lanes, the ring and the boards, where no grass grows.
func _is_lane(at: Vector2) -> bool:
	if ((at - Vector2(780, 440)) / Vector2(185, 128)).length() < 1.0 or Rect2(1170, 200, 210, 110).has_point(at):
		return true
	for link in [[Vector2(780, 1100), Vector2(780, 600)], [Vector2(780, 820), Vector2(520, 760)], [Vector2(520, 760), Vector2(240, 680)], [Vector2(780, 820), Vector2(1040, 760)], [Vector2(1040, 760), Vector2(1350, 650)], [Vector2(700, 560), Vector2(470, 450)], [Vector2(470, 450), Vector2(260, 420)], [Vector2(860, 560), Vector2(1080, 380)], [Vector2(1080, 380), Vector2(1280, 300)], [Vector2(240, 680), Vector2(350, 900)], [Vector2(350, 900), Vector2(500, 1000)]]:
		if at.distance_to(Geometry2D.get_closest_point_to_segment(at, link[0], link[1])) < 54.0:
			return true
	return false


## Pebbles, straw and dropped confetti along every lane.
func _strew_lanes(lanes: Array[PackedVector2Array]) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 132
	for lane in lanes:
		for index in range(90):
			var leg: int = rng.randi() % (lane.size() - 1)
			var at: Vector2 = lane[leg].lerp(lane[leg + 1], rng.randf()) + Vector2.from_angle(rng.randf() * TAU) * rng.randf_range(0, 36)
			match index % 4:
				0, 1: DrawShapes.oval(self, at, Vector2(rng.randf_range(2, 4.5), 1.8), Color("b3a175") if index % 8 < 4 else Color("dccda4"))
				2: draw_line(at, at + Vector2(rng.randf_range(-8, 8), rng.randf_range(-3, 3)), Color("e0c878"), 1.4, true)
				_: draw_rect(Rect2(at, Vector2(3.6, 2.6)), [Color("d65a4a"), Color("f0d27a"), Color("6f9fc8"), Color("b98ad0")][rng.randi() % 4])


## Every lantern on the strings over the lanes; the props light themselves.
func lights() -> Array[Array]:
	var found: Array[Array] = []
	for points in LANTERN_STRINGS:
		for index in range(points.size() - 1):
			for step in range(2, 12, 2):
				found.append([_hang(points[index], points[index + 1], step / 12.0) + Vector2(0, 8), 30.0, Color(LANTERN_TINTS[step % 3], 0.62)])
	return found


## Where a string hangs `t` of the way between two poles.
func _hang(from: Vector2, to: Vector2, t: float) -> Vector2:
	return from.lerp(to, t) + Vector2(0, -150 + sin(t * PI) * 34.0)


func _draw_juggling_boards(at: Vector2) -> void:
	draw_rect(Rect2(at + Vector2(-95, -40), Vector2(190, 80)), Color("6f5338"))
	draw_rect(Rect2(at + Vector2(-90, -36), Vector2(180, 70)), Color("a37c52"))
	for row in range(4):
		draw_line(at + Vector2(-90, -36 + row * 18), at + Vector2(90, -36 + row * 18), Color("8c6a45"), 2.0)
	_draw_bunting(at + Vector2(-95, -44), at + Vector2(95, -44))


func _draw_stage(stage: Dictionary) -> void:
	var at: Vector2 = Balance.vec(stage.at)
	var radius: float = float(stage.radius)
	DrawShapes.oval(self, at + Vector2(0, 5), Vector2(radius + 6, (radius + 6) * 0.55), Color(0.2, 0.16, 0.1, 0.25))
	match String(stage.title):
		"Crate":
			for offset in [Vector2(-22, -6), Vector2(16, -10), Vector2(-2, 10)]:
				draw_rect(Rect2(at + offset - Vector2(18, 12), Vector2(36, 24)), Color("8a6a43"))
				draw_rect(Rect2(at + offset - Vector2(15, 9), Vector2(30, 18)), Color("b48c5a"))
				draw_line(at + offset - Vector2(15, 0), at + offset + Vector2(15, 0), Color("8a6a43"), 2.0)
		"Bandstand":
			DrawShapes.oval(self, at, Vector2(radius, radius * 0.6), Color("7a5a3c"))
			DrawShapes.oval(self, at + Vector2(0, -4), Vector2(radius - 4, (radius - 4) * 0.6), Color("c39a64"))
			for spoke in range(8):
				var direction := Vector2.from_angle(spoke * TAU / 8.0)
				draw_line(at + Vector2(0, -4), at + Vector2(0, -4) + Vector2(direction.x * (radius - 6), direction.y * (radius - 6) * 0.6), Color("a07a4c"), 2.0)
		_:
			DrawShapes.oval(self, at, Vector2(radius, radius * 0.6), Color("8c3e4a"))
			DrawShapes.oval(self, at, Vector2(radius - 7, (radius - 7) * 0.6), Color("c96a63"))
			draw_arc(at, radius * 0.45, 0, TAU, 24, Color("efc77b"), 2.0, true)
	_draw_stage_name(self, stage, Color("5f4a33"))


func _draw_hoops() -> void:
	if lit_hoop < 0:
		return
	for index in range(hoops.size()):
		var at: Vector2 = hoops[index]
		var lit: bool = index == lit_hoop
		var tint := Color("ffcf5a") if lit else Color("8d6a4b")
		Painted.shadow(_marks, at, Vector2(26, 13), Color(0.18, 0.12, 0.06, 0.25))
		_marks.draw_arc(at + Vector2(0, -26), 24.0, 0, TAU, 36, tint, 5.0 if lit else 3.0, true)
		if lit:
			_marks.draw_arc(at + Vector2(0, -26), 31.0, 0, TAU, 36, Color(1.0, 0.86, 0.4, 0.45), 2.0, true)
	if bravo_left > 0.0:
		_marks.draw_string(Fonts.DISPLAY, Vector2(735, 330), "Bravo!", HORIZONTAL_ALIGNMENT_LEFT, -1, 28, Color("fff0b0"))


func _draw_lanterns(points: Array) -> void:
	# Strings of lanterns drape between poles; drawn as ground-plane decoration.
	for index in range(points.size() - 1):
		var previous: Vector2 = _hang(points[index], points[index + 1], 0.0)
		for step in range(1, 13):
			var at: Vector2 = _hang(points[index], points[index + 1], step / 12.0)
			draw_line(previous, at, Color("3f3830"), 1.8, true)
			previous = at
			if step % 2 == 0 and step < 12:
				var paper: Color = LANTERN_TINTS[step % 3]
				DrawShapes.oval(self, at + Vector2(0, 9), Vector2(7, 8), paper.darkened(0.12))
				DrawShapes.oval(self, at + Vector2(0, 9), Vector2(4.4, 7.4), paper.lightened(0.3))
				draw_rect(Rect2(at + Vector2(-4, 0), Vector2(8, 2.4)), Color("4f3a28"))
				draw_rect(Rect2(at + Vector2(-3, 16), Vector2(6, 2)), Color("4f3a28"))


func _draw_bunting(start: Vector2, end: Vector2) -> void:
	draw_line(start, end, Color("6b5a43"), 2, true)
	for index in range(11):
		var at: Vector2 = start.lerp(end, float(index + 1) / 12.0)
		var tint := Color("d65a4a") if index % 2 == 0 else Color("f0d27a")
		draw_colored_polygon(PackedVector2Array([at + Vector2(-7, 0), at + Vector2(7, 0), at + Vector2(0, 14)]), tint)


class FairProp extends Node2D:
	const DrawShapes = preload("res://addons/hatchery/draw/shapes.gd")
	var kind: String = "stall"
	var tint := Color("c9705a")
	var _phase: float = 0.0

	## This one is the twin drawing the picture; see sketch.gd.
	var sketching: bool = false
	var _page: SubViewport

	func _ready() -> void:
		if sketching or kind == "carousel":
			Painted.dress(self)
		else:
			_page = Sketch.of(self, visual_rect().grow(MARGIN), ["kind", "tint"])

	func lights() -> Array[Array]:
		match kind:
			"post": return [[Vector2(0, -150), 105.0, Color("ffb850", 0.75)]]
			"carousel": return [[Vector2(0, -70), 190.0, Color("ffc46a", 0.42)], [Vector2(-90, -140), 40.0, Color("ffdf9a", 0.5)], [Vector2(0, -140), 40.0, Color("ffdf9a", 0.5)], [Vector2(90, -140), 40.0, Color("ffdf9a", 0.5)]]
			"bigtop": return [[Vector2(0, -36), 130.0, Color("ffb25a", 0.6)], [Vector2(0, -205), 60.0, Color("ffdf9a", 0.4)]]
			"stall": return [[Vector2(0, -58), 105.0, Color("ffbe66", 0.46)]]
		return []

	func visual_rect() -> Rect2:
		match kind:
			"carousel": return Rect2(-125, -205, 250, 220)
			"bigtop": return Rect2(-215, -215, 430, 225)
			"stall": return Rect2(-82, -128, 164, 143)
			"post": return Rect2(-12, -160, 24, 166)
		return Rect2()

	func add_footprint() -> void:
		var body := StaticBody2D.new()
		body.collision_layer = 2
		body.collision_mask = 1
		var collision := CollisionShape2D.new()
		collision.name = "Shape"
		collision.add_to_group("helper_obstacle_shape")
		match kind:
			"carousel":
				var circle := CircleShape2D.new()
				circle.radius = 78.0
				collision.shape = circle
				collision.position = Vector2(0, -24)
			"post":
				var circle := CircleShape2D.new()
				circle.radius = 7.0
				collision.shape = circle
			_:
				var box := RectangleShape2D.new()
				box.size = Vector2(390, 40) if kind == "bigtop" else Vector2(132, 40)
				collision.shape = box
				collision.position = Vector2(0, -18)
		body.add_child(collision)
		add_child(body)

	func _process(delta: float) -> void:
		if kind == "carousel":
			_phase += delta
			queue_redraw()

	func _draw() -> void:
		if _page != null:
			_page.show_on(self)
			return
		match kind:
			"carousel": _draw_carousel()
			"bigtop": _draw_bigtop()
			"stall": _draw_stall()
			"post": _draw_post()

	func _draw_carousel() -> void:
		Painted.shadow(self, Vector2(6, 4), Vector2(124, 30), Color(0.2, 0.18, 0.1, 0.2))
		DrawShapes.oval(self, Vector2(0, -10), Vector2(112, 30), Color("6d4a35"))
		DrawShapes.oval(self, Vector2(0, -16), Vector2(108, 28), Color("d9b77d"))
		for bulb in range(22):
			var rim := Vector2.from_angle(bulb * PI / 21.0) * Vector2(108, 28) + Vector2(0, -13)
			draw_circle(rim, 3.0, Color("ffe9a8") if (bulb + int(_phase * 3.0)) % 2 else Color("d9844a"))
		Painted.fade_rect(self, Rect2(-17, -148, 34, 132), Color("8f3f46"), Color("c9695a"))
		for mirror in range(4):
			draw_colored_polygon(PackedVector2Array([Vector2(0, -140 + mirror * 30), Vector2(10, -126 + mirror * 30), Vector2(0, -112 + mirror * 30), Vector2(-10, -126 + mirror * 30)]), Color("bfe0e6"))
		# Horses ride round on their poles, a gentle bob each.
		for index in range(6):
			var angle: float = _phase * 0.9 + index * TAU / 6.0
			var at := Vector2(cos(angle) * 84.0, -24 + sin(angle) * 20.0)
			var bob: float = sin(_phase * 3.0 + index) * 4.0
			draw_line(at + Vector2(0, -122), at + Vector2(0, -10), Color("e8d29a"), 2, true)
			var coat: Color = [Color("f2ece0"), Color("c88b5a"), Color("6f6a7a")][index % 3]
			_draw_horse(at + Vector2(0, -42 + bob), coat, [Color("c2486a"), Color("3f7fa8"), Color("d9a83a")][index % 3])
		var roof := PackedVector2Array([Vector2(-122, -140), Vector2(0, -200), Vector2(122, -140)])
		draw_colored_polygon(roof, Color("9d3b3f"))
		for stripe in range(6):
			var x0: float = -122.0 + stripe * 40.7
			if stripe % 2 == 0:
				draw_colored_polygon(PackedVector2Array([Vector2(x0, -140), Vector2(0, -200), Vector2(x0 + 40.7, -140)]), Color("efe1c0"))
		for scallop in range(8):
			draw_circle(Vector2(-107 + scallop * 30.5, -140), 15.0, Color("9d3b3f") if scallop % 2 else Color("efe1c0"))
		draw_circle(Vector2(0, -204), 7, Color("f0c75e"))

	func _draw_horse(at: Vector2, coat: Color, saddle: Color) -> void:
		for leg in [[-10, -15, 10], [-6, -4, 12], [8, 14, 9], [11, 8, 13]]:
			draw_line(at + Vector2(leg[0], 3), at + Vector2(leg[1], 6 + leg[2]), coat.darkened(0.22), 3.0, true)
		draw_line(at + Vector2(-13, -3), at + Vector2(-20, 7), coat.darkened(0.45), 4.0, true)
		DrawShapes.oval(self, at, Vector2(15, 7.5), coat)
		draw_colored_polygon(PackedVector2Array([at + Vector2(6, 2), at + Vector2(12, -17), at + Vector2(19, -15), at + Vector2(15, 1)]), coat)
		draw_colored_polygon(PackedVector2Array([at + Vector2(11, -19), at + Vector2(16, -21), at + Vector2(26, -12), at + Vector2(23, -8), at + Vector2(13, -11)]), coat.lightened(0.08))
		draw_line(at + Vector2(12, -20), at + Vector2(6, -3), coat.darkened(0.45), 3.6, true)
		draw_circle(at + Vector2(18, -15), 1.1, Color("2a2230"))
		draw_colored_polygon(PackedVector2Array([at + Vector2(-7, -8), at + Vector2(5, -8), at + Vector2(4, 3), at + Vector2(-6, 3)]), saddle)
		draw_line(at + Vector2(-7, -7), at + Vector2(5, -7), Color("f0d27a"), 1.6, true)

	func _draw_bigtop() -> void:
		var red := Color("b23c3c")
		var cream := Color("f3e6c8")
		Painted.shadow(self, Vector2(6, 6), Vector2(236, 28), Color(0.2, 0.15, 0.1, 0.28))
		for side in [-1.0, 1.0]:
			draw_line(Vector2(side * 196, -100), Vector2(side * 238, 6), Color("d9c493"), 1.6, true)
		for stripe in range(20):
			var tint: Color = red if stripe % 2 else cream
			var top: float = -188.0 + stripe * 18.8
			var foot: float = -200.0 + stripe * 20.0
			draw_polygon(PackedVector2Array([Vector2(top, -112), Vector2(top + 18.8, -112), Vector2(foot + 20, 2), Vector2(foot, 2)]), PackedColorArray([tint.darkened(0.3), tint.darkened(0.3), tint, tint]))
		# The entrance: warm light within, flaps tied back.
		draw_polygon(PackedVector2Array([Vector2(-54, 2), Vector2(0, -100), Vector2(54, 2)]), PackedColorArray([Color("ffb45c"), Color("4a2236"), Color("ffb45c")]))
		for side in [-1.0, 1.0]:
			draw_colored_polygon(PackedVector2Array([Vector2(0, -104), Vector2(side * 66, 3), Vector2(side * 42, 3), Vector2(side * 34, -34)]), cream.darkened(0.08))
			draw_line(Vector2(0, -104), Vector2(side * 34, -34), Color("c9a24f"), 3.0, true)
			draw_circle(Vector2(side * 35, -34), 4.5, Color("f0c75e"))
		var peak := Vector2(0, -212)
		for stripe in range(14):
			var tint: Color = red if stripe % 2 else cream
			var left: float = -216.0 + stripe * 30.86
			draw_polygon(PackedVector2Array([Vector2(left, -102), peak, Vector2(left + 30.86, -102)]), PackedColorArray([tint, tint.lightened(0.16), tint]))
		draw_colored_polygon(PackedVector2Array([Vector2(40, -102), peak, Vector2(216, -102)]), Color(0.25, 0.08, 0.2, 0.18))
		for scallop in range(14):
			var tint: Color = red if scallop % 2 else cream
			DrawShapes.oval(self, Vector2(-200.6 + scallop * 30.86, -101), Vector2(15.4, 13), tint)
			draw_arc(Vector2(-200.6 + scallop * 30.86, -102), 12.5, 0.2, PI - 0.2, 10, Color("d9a84a"), 1.8, true)
		draw_line(Vector2(-216, -103), Vector2(216, -103), Color("d9a84a"), 3.0, true)
		draw_line(peak, peak + Vector2(0, -28), Color("6b5a43"), 4)
		draw_colored_polygon(PackedVector2Array([peak + Vector2(1, -28), peak + Vector2(30, -20), peak + Vector2(20, -17), peak + Vector2(30, -12), peak + Vector2(1, -10)]), Color("f0c75e"))

	func _draw_stall() -> void:
		var wood := Color("a77b4c")
		var cream := Color("f3e6c8")
		Painted.shadow(self, Vector2(10, 5), Vector2(98, 22), Color(0.2, 0.18, 0.1, 0.28))
		Painted.fade_rect(self, Rect2(-64, -84, 128, 48), Color("3f2630"), Color("8a5a3c"))
		for x in [-68, 68]:
			draw_line(Vector2(x, 0), Vector2(x, -114), Color("3f3026"), 8, true)
			draw_line(Vector2(x - 1, 0), Vector2(x - 1, -112), Color("8d6a48"), 4.4, true)
		# Prizes hang at the back.
		for index in range(5):
			var at := Vector2(-44 + index * 22, -70 + (index % 2) * 5)
			draw_line(at, at + Vector2(0, -12), Color("d9c493"), 1.0)
			draw_circle(at + Vector2(0, 3), 5.4, [Color("e98aa0"), Color("8ab8e0"), Color("f2c84b")][index % 3])
			draw_circle(at + Vector2(-4, -2), 2.4, [Color("e98aa0"), Color("8ab8e0"), Color("f2c84b")][index % 3])
			draw_circle(at + Vector2(4, -2), 2.4, [Color("e98aa0"), Color("8ab8e0"), Color("f2c84b")][index % 3])
		draw_rect(Rect2(-74, -38, 148, 40), Color("4f3826"))
		for plank in range(7):
			draw_rect(Rect2(-72 + plank * 20.7, -34, 19.4, 34), wood.lightened(0.05 * (plank * 3 % 4)))
		for scallop in range(8):
			DrawShapes.oval(self, Vector2(-63 + scallop * 18, -34), Vector2(9.4, 9), tint if scallop % 2 else cream)
		draw_rect(Rect2(-79, -46, 158, 11), Color("4f3826"))
		draw_rect(Rect2(-78, -46, 156, 7), Color("d9b27a"))
		for index in range(7):
			var at := Vector2(-54 + index * 18, -51)
			draw_circle(at, 6.4, Color("8f3f34") if index % 2 else Color("b07a2a"))
			draw_circle(at + Vector2(-0.8, -0.8), 5.0, Color("dc6f5a") if index % 2 else Color("eec460"))
			draw_circle(at + Vector2(-2, -2.2), 1.5, Color(1, 1, 1, 0.7))
		for index in range(6):
			var x: float = -80.0 + index * 26.7
			var cloth: Color = tint if index % 2 == 0 else cream
			draw_polygon(PackedVector2Array([Vector2(x + 10, -126), Vector2(x + 36.7, -126), Vector2(x + 26.7, -80), Vector2(x, -80)]), PackedColorArray([cloth.lightened(0.16), cloth.lightened(0.16), cloth.darkened(0.14), cloth.darkened(0.14)]))
			DrawShapes.oval(self, Vector2(x + 13.3, -79), Vector2(13.3, 8), cloth.darkened(0.08))
			draw_arc(Vector2(x + 13.3, -80), 11.0, 0.3, PI - 0.3, 10, Color("d9a84a"), 1.6, true)

	func _draw_post() -> void:
		Painted.shadow(self, Vector2(4, 1), Vector2(14, 6), Color(0.2, 0.18, 0.1, 0.28))
		draw_line(Vector2.ZERO, Vector2(0, -150), Color("3f3026"), 7, true)
		draw_line(Vector2(-1, -2), Vector2(-1, -148), Color("8d6a48"), 4, true)
		for turn in range(9):
			draw_line(Vector2(-3, -14 - turn * 15), Vector2(3, -20 - turn * 15), Color("d65a4a"), 2.4, true)
		DrawShapes.oval(self, Vector2(0, -150), Vector2(10, 12), Color("d98f34"))
		DrawShapes.oval(self, Vector2(0, -150), Vector2(6.4, 11), Color("ffe29a"))
		draw_rect(Rect2(-6, -164, 12, 4), Color("4f3a28"))
		draw_rect(Rect2(-5, -140, 10, 3), Color("4f3a28"))
