extends Node2D
## Quillmoor University: a gatehouse lawn below, Old Court to the west, New Court
## to the east, the Library Walk between them and the observatory above. Courts,
## lawns and the walk are floor drawing; the observatory, chapel, debating
## chamber, bookcases and lamps are Y-sorted props with real layer-2 footprints.
## Artwork is original procedural geometry. People and bosses are balance data
## ("university.*"); academics hear only a prepared argument.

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
const AREA_ID: String = "university"

const PROP_LAYOUT = [
	{"kind": "observatory", "at": Vector2(780, 190)},
	{"kind": "chapel", "at": Vector2(1330, 330)},
	{"kind": "hall", "at": Vector2(260, 245)},
	{"kind": "shelf", "at": Vector2(620, 535)},
	{"kind": "shelf", "at": Vector2(940, 535)},
	{"kind": "shelf", "at": Vector2(620, 790)},
	{"kind": "shelf", "at": Vector2(940, 790)},
	{"kind": "sundial", "at": Vector2(1140, 590)},
	{"kind": "lamp", "at": Vector2(668, 1010)},
	{"kind": "lamp", "at": Vector2(892, 1010)},
	{"kind": "lamp", "at": Vector2(420, 460)},
	{"kind": "tree", "at": Vector2(70, 620), "variant": 0},
	{"kind": "tree", "at": Vector2(560, 140), "variant": 1},
	{"kind": "tree", "at": Vector2(1480, 560), "variant": 0},
	{"kind": "tree", "at": Vector2(300, 1040), "variant": 1},
	{"kind": "flowers", "at": Vector2(1180, 990), "variant": 1},
	{"kind": "flowers", "at": Vector2(980, 160), "variant": 0},
	{"kind": "bench", "at": Vector2(1460, 950)},
]

var _props_built: bool = false
## This one is the twin drawing the picture; see sketch.gd.
var sketching: bool = false
var _page: SubViewport


func _ready() -> void:
	if sketching:
		material = Painted.ground()
	else:
		_page = Sketch.of(self, Rect2(Vector2.ZERO, WORLD_SIZE))


## Academics in the university's groups who need `argument`, counting the
## followers of every boss convinced so far; shown on the ritual screen's cards.
static func academics_needing(argument: String, stage: int) -> int:
	var count: int = 0
	var groups: Array = Balance.list("university.groups").duplicate()
	for entry in Balance.list("university.follower_groups"):
		if stage >= int(entry.stage):
			groups.append(entry)
	for group in groups:
		for person in group.people:
			if String(Balance.dict("university.people")[String(person)].argument) == argument:
				count += 1
	return count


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
			prop = UniversityProp.new()
			prop.kind = kind
		prop.position = entry["at"]
		prop.name = "University_%s_%d" % [kind.capitalize(), actors.get_child_count()]
		actors.add_child(prop)
		prop.add_footprint()


func _draw() -> void:
	if _page != null:
		_page.show_on(self)
		return
	draw_rect(Rect2(Vector2.ZERO, WORLD_SIZE), Color("93a573"))
	# Gatehouse Lawn: a striped, mown lawn and the gravel drive from the gate.
	draw_rect(Rect2(0, 840, 1560, 260), Color("9db37a"))
	for stripe in range(0, 1560, 120):
		draw_rect(Rect2(stripe, 840, 60, 260), Color("a5bb82"))
	Ground.meadow(self, Rect2(Vector2.ZERO, WORLD_SIZE), 520, 110, Color("7d9958"), [Color("f1ead8"), Color("f0d27a"), Color("d98a4a")], _is_floor)
	_draw_paving(Rect2(130, 400, 520, 420), Color("b9ad93"), Color("c9bea6"))
	_draw_paving(Rect2(920, 380, 540, 440), Color("b4ab95"), Color("c5bda9"))
	# The Library Walk: a long covered colonnade linking the two courts.
	draw_rect(Rect2(560, 560, 440, 200), Color("8a7a62"))
	draw_rect(Rect2(570, 570, 420, 180), Color("a8977a"))
	# Polished boards under a long reading carpet.
	for board in range(18):
		var tint: Color = Color("a07a52").lightened(0.04 * (board * 7 % 5))
		draw_rect(Rect2(570, 570 + board * 10, 420, 9), tint)
		for joint in range(5):
			draw_line(Vector2(600 + joint * 88 + (board % 3) * 27, 570 + board * 10), Vector2(600 + joint * 88 + (board % 3) * 27, 579 + board * 10), Color(0.25, 0.15, 0.1, 0.35), 1.2)
	draw_rect(Rect2(660, 590, 240, 140), Color("c9a24f"))
	draw_rect(Rect2(665, 595, 230, 130), Color("7a2f3a"))
	draw_rect(Rect2(676, 606, 208, 108), Color("c9a24f"), false, 2.0)
	for medallion in [720, 780, 840]:
		draw_colored_polygon(PackedVector2Array([Vector2(medallion, 630), Vector2(medallion + 20, 660), Vector2(medallion, 690), Vector2(medallion - 20, 660)]), Color("a34a50"))
		draw_circle(Vector2(medallion, 660), 6, Color("e0c06a"))
	var walks: Array[PackedVector2Array] = [
		PackedVector2Array([Vector2(780, 1100), Vector2(780, 860), Vector2(780, 760)]),
		PackedVector2Array([Vector2(780, 560), Vector2(780, 300)]),
		PackedVector2Array([Vector2(640, 870), Vector2(400, 820)]),
		PackedVector2Array([Vector2(920, 870), Vector2(1180, 820)]),
		PackedVector2Array([Vector2(390, 400), Vector2(390, 300), Vector2(330, 260)]),
	]
	for walk in walks:
		draw_polyline(walk, Color("b5a685"), 70.0, true)
		draw_polyline(walk, Color("d2c4a2"), 60.0, true)
		for point in walk:
			draw_circle(point, 30.0, Color("d2c4a2"))
	# The observatory's round terrace and its brass meridian line.
	DrawShapes.oval(self, Vector2(780, 290), Vector2(150, 70), Color("a89c86"))
	Masonry.flagged_oval(self, Vector2(780, 290), Vector2(138, 62), Color("c9bea6"), 111)
	draw_line(Vector2(650, 290), Vector2(910, 290), Color("b8913f"), 3.0, true)
	# Quillmoor's gate: two stone piers at the bottom of the drive.
	for x in [700.0, 860.0]:
		draw_rect(Rect2(x - 18, 1040, 36, 60), Color("8d826e"))
		draw_rect(Rect2(x - 22, 1032, 44, 12), Color("a69a83"))
	var font := ThemeDB.fallback_font
	draw_string(Fonts.DISPLAY, Vector2(683, 1088), "QUILLMOOR", HORIZONTAL_ALIGNMENT_LEFT, -1, 26, Color("4d4a3a"))
	for zone in [["OLD COURT", Vector2(150, 395)], ["NEW COURT", Vector2(1290, 375)], ["LIBRARY WALK", Vector2(718, 553)]]:
		draw_string(font, zone[1], zone[0], HORIZONTAL_ALIGNMENT_LEFT, -1, 14, Color("5d5644"))


## A quadrangle of flagstones with a lighter cross path through its middle.
func _draw_paving(area: Rect2, edge: Color, stone: Color) -> void:
	draw_rect(area.grow(8), edge)
	draw_rect(area, stone)
	Masonry.paving(self, area, stone, Vector2(48, 32), int(area.position.x))
	Masonry.paving(self, Rect2(area.position.x, area.get_center().y - 22, area.size.x, 44), stone.lightened(0.2), Vector2(44, 22), 112)
	Masonry.paving(self, Rect2(area.get_center().x - 22, area.position.y, 44, area.size.y), stone.lightened(0.2), Vector2(22, 44), 113)
	# A brass star set where the paths cross.
	draw_circle(area.get_center(), 34, stone.darkened(0.22))
	draw_circle(area.get_center(), 31, stone.lightened(0.24))
	draw_colored_polygon(DrawShapes.polygon_points(area.get_center(), 27, 8, 0.45), Color("b8913f"))
	draw_circle(area.get_center(), 6, stone.lightened(0.3))


## Courts, walks and terraces, where no grass grows.
func _is_floor(at: Vector2) -> bool:
	if absf(at.x - 780) < 48 or ((at - Vector2(780, 290)) / Vector2(160, 80)).length() < 1.0:
		return true
	for area in [Rect2(115, 385, 550, 450), Rect2(905, 365, 570, 470), Rect2(550, 550, 460, 220), Rect2(340, 240, 100, 170), Rect2(370, 780, 300, 130), Rect2(890, 780, 320, 130)]:
		if area.has_point(at):
			return true
	return false


class UniversityProp extends Node2D:
	const DrawShapes = preload("res://addons/hatchery/draw/shapes.gd")
	var kind: String = "shelf"

	## This one is the twin drawing the picture; see sketch.gd.
	var sketching: bool = false
	var _page: SubViewport

	func _ready() -> void:
		if sketching:
			Painted.dress(self)
		else:
			_page = Sketch.of(self, visual_rect().grow(MARGIN), ["kind"])

	func lights() -> Array[Array]:
		match kind:
			"lamp": return [[Vector2(0, -124), 74.0, Color("ffd27a", 0.62)]]
			"observatory": return [[Vector2(0, -30), 60.0, Color("ffc873", 0.36)]]
			"chapel": return [[Vector2(0, -70), 120.0, Color("ffc27a", 0.28)]]
			"hall": return [[Vector2(0, -40), 80.0, Color("ffb45a", 0.32)]]
		return []

	func visual_rect() -> Rect2:
		match kind:
			"observatory": return Rect2(-95, -190, 190, 205)
			"chapel": return Rect2(-120, -215, 240, 230)
			"hall": return Rect2(-125, -175, 250, 190)
			"shelf": return Rect2(-40, -82, 80, 90)
			"sundial": return Rect2(-22, -40, 44, 48)
			"lamp": return Rect2(-12, -130, 24, 136)
		return Rect2()

	func add_footprint() -> void:
		var body := StaticBody2D.new()
		body.collision_layer = 2
		body.collision_mask = 1
		var collision := CollisionShape2D.new()
		collision.name = "Shape"
		collision.add_to_group("helper_obstacle_shape")
		match kind:
			"observatory", "sundial", "lamp":
				var circle := CircleShape2D.new()
				circle.radius = {"observatory": 70.0, "sundial": 14.0, "lamp": 7.0}[kind]
				collision.shape = circle
				collision.position = Vector2(0, -20) if kind == "observatory" else Vector2.ZERO
			_:
				var box := RectangleShape2D.new()
				box.size = {"chapel": Vector2(210, 60), "hall": Vector2(220, 60), "shelf": Vector2(70, 22)}[kind]
				collision.shape = box
				collision.position = Vector2(0, -24) if kind != "shelf" else Vector2(0, -8)
		body.add_child(collision)
		add_child(body)

	func _draw() -> void:
		if _page != null:
			_page.show_on(self)
			return
		match kind:
			"observatory": _draw_observatory()
			"chapel": _draw_chapel()
			"hall": _draw_hall()
			"shelf": _draw_shelf()
			"sundial": _draw_sundial()
			"lamp": _draw_lamp()

	func _draw_observatory() -> void:
		var stone := Color("bdb199")
		Painted.shadow(self, Vector2(10, 3), Vector2(106, 30), Color(0.2, 0.18, 0.12, 0.26))
		Masonry.courses(self, Rect2(-68, -110, 136, 110), stone, 13.0, 26.0, 114)
		Painted.fade_rect(self, Rect2(20, -110, 48, 110), Color(0.2, 0.15, 0.28, 0.24), Color(0.2, 0.15, 0.28, 0.18))
		for x in [-68, 60]:
			draw_rect(Rect2(x, -110, 9, 110), stone.lightened(0.16))
		for x in [-42, 42]:
			Masonry.window(self, Vector2(x, -44), 9.0, 42.0, Color("9a8d74"), Color("4a5270"), Color("f0b05e"))
		Masonry.door(self, Vector2(0, -2), 16.0, 62.0, Color("9a8d74"), Color("6d4a30"))
		for step in range(2):
			draw_rect(Rect2(-26 - step * 5, -4 + step * 5, 52 + step * 10, 6), Color("d8cdb4").darkened(step * 0.08))
		draw_rect(Rect2(-80, -118, 160, 10), Color("8a7d64"))
		draw_rect(Rect2(-80, -118, 160, 3), Color("d9cfb8"))
		# The copper dome, ribbed and streaked, with its shutter open to the sky.
		var dome := PackedVector2Array()
		for step in range(33):
			dome.append(Vector2(0, -116) + Vector2.from_angle(PI + PI * step / 32.0) * Vector2(78, 72))
		draw_colored_polygon(dome, Color("4f857c"))
		var lit := PackedVector2Array()
		for step in range(25):
			lit.append(Vector2(-14, -118) + Vector2.from_angle(PI + PI * step / 24.0) * Vector2(54, 58))
		draw_colored_polygon(lit, Color(0.72, 0.92, 0.84, 0.34))
		for rib in [-0.85, -0.55, -0.25, 0.25, 0.55, 0.85]:
			var line := PackedVector2Array()
			for step in range(13):
				line.append(Vector2(rib * 78 * cos(step * PI / 24.0), -116 - 72 * sin(step * PI / 24.0)))
			draw_polyline(line, Color(0.14, 0.3, 0.3, 0.6), 1.8, true)
		draw_colored_polygon(PackedVector2Array([Vector2(-11, -117), Vector2(11, -117), Vector2(8, -187), Vector2(-8, -187)]), Color("1d2438"))
		for star in [Vector2(-4, -134), Vector2(3, -170), Vector2(-2, -156)]:
			draw_circle(star, 1.3, Color("fff2c4"))
		draw_line(Vector2(-2, -144), Vector2(38, -190), Color("6d5220"), 11.0, true)
		draw_line(Vector2(-2, -145), Vector2(37, -190), Color("d9b45a"), 7.0, true)
		draw_line(Vector2(30, -183), Vector2(40, -194), Color("f0d38a"), 11.0, true)

	func _draw_chapel() -> void:
		var stone := Color("cfc4ac")
		var glass: Array[Color] = [Color("b04a6a"), Color("4f7ec0"), Color("e0a85a")]
		Painted.shadow(self, Vector2(10, 3), Vector2(132, 30), Color(0.2, 0.18, 0.12, 0.26))
		Masonry.courses(self, Rect2(-100, -120, 200, 120), stone, 13.0, 28.0, 115)
		Painted.fade_rect(self, Rect2(-100, -120, 200, 24), Color(0.18, 0.12, 0.22, 0.45), Color(0.18, 0.12, 0.22, 0.0))
		for x in [-98, -53, 53, 98]:
			draw_rect(Rect2(x - 7, -104, 14, 104), stone.darkened(0.18))
			draw_rect(Rect2(x - 6, -104, 10, 104), stone.lightened(0.12))
		for x in [-75, -34, 34, 75]:
			Masonry.window(self, Vector2(x, -42), 10.0, 60.0, Color("a89b80"), Color("4a4a8c"), Color("e0b07a"), glass)
		Masonry.tiles(self, Vector2(-114, -112), Vector2(114, -112), Vector2(-70, -166), Vector2(70, -166), Color("67587a"), 5, 116)
		Masonry.courses(self, Rect2(-25, -204, 50, 96), stone.lightened(0.05), 13.0, 20.0, 117)
		Masonry.window(self, Vector2(0, -140), 9.0, 44.0, Color("a89b80"), Color("2f2a48"), Color("e8a85c"))
		Masonry.tiles(self, Vector2(-32, -200), Vector2(32, -200), Vector2(-1, -238), Vector2(1, -238), Color("574a6a"), 4, 118)
		draw_line(Vector2(0, -238), Vector2(0, -256), Color("d9b45a"), 3.0)
		draw_line(Vector2(-6, -249), Vector2(6, -249), Color("d9b45a"), 3.0)
		Masonry.door(self, Vector2(0, -2), 17.0, 62.0, Color("a89b80"), Color("6d4a30"))
		Masonry.ivy(self, Vector2(-94, -46), Vector2(12, 40), 119)

	func _draw_hall() -> void:
		var brick := Color("a9694f")
		Painted.shadow(self, Vector2(10, 3), Vector2(136, 30), Color(0.2, 0.18, 0.12, 0.26))
		Masonry.courses(self, Rect2(-110, -112, 220, 112), brick, 7.0, 16.0, 120)
		for x in [-104, -62, 62, 104]:
			Painted.fade_rect(self, Rect2(x - 7, -106, 14, 104), Color("f0e6cf"), Color("d6c8aa"))
			draw_rect(Rect2(x - 10, -110, 20, 6), Color("f6eedb"))
			draw_rect(Rect2(x - 10, -6, 20, 7), Color("cabb9b"))
		for x in [-83, -38, 38, 83]:
			Masonry.window(self, Vector2(x, -34), 9.0, 56.0, Color("e0d3b6"), Color("5a4a5e"), Color("ffc06a"))
		Masonry.door(self, Vector2(0, -2), 19.0, 74.0, Color("e0d3b6"), Color("5f3e2a"))
		draw_colored_polygon(PackedVector2Array([Vector2(-126, -106), Vector2(0, -174), Vector2(126, -106)]), Color("6a2f3a"))
		Masonry.tiles(self, Vector2(-126, -106), Vector2(126, -106), Vector2(-2, -174), Vector2(2, -174), Color("8a3b46"), 6, 121)
		draw_colored_polygon(PackedVector2Array([Vector2(-84, -112), Vector2(0, -157), Vector2(84, -112)]), Color("efe4cb"))
		draw_circle(Vector2(0, -128), 13, Color("b8913f"))
		draw_circle(Vector2(0, -128), 10.5, Color("fbf6e6"))
		draw_line(Vector2(0, -128), Vector2(0, -136), Color("3a2a2a"), 1.8, true)
		draw_line(Vector2(0, -128), Vector2(5, -125), Color("3a2a2a"), 1.8, true)

	func _draw_shelf() -> void:
		Painted.shadow(self, Vector2(6, 3), Vector2(48, 13), Color(0.2, 0.18, 0.12, 0.28))
		draw_rect(Rect2(-39, -84, 78, 86), Color("3f2a1c"))
		draw_rect(Rect2(-36, -78, 72, 78), Color("2a1a14"))
		var tints: Array[Color] = [Color("a3444f"), Color("44688c"), Color("74863f"), Color("c39a45"), Color("6a4a86")]
		var rng := RandomNumberGenerator.new()
		rng.seed = int(position.x + position.y)
		for row in range(4):
			var floor_y: float = -60.0 + row * 19.5
			var x: float = -33.0
			while x < 28.0:
				var width: float = rng.randf_range(4.5, 8.0)
				var tall: float = rng.randf_range(11.0, 16.0)
				var tint: Color = tints[rng.randi() % tints.size()]
				draw_rect(Rect2(x, floor_y - tall, width - 0.8, tall), tint)
				draw_rect(Rect2(x, floor_y - tall, 1.4, tall), tint.lightened(0.3))
				draw_line(Vector2(x, floor_y - tall + 3), Vector2(x + width - 1, floor_y - tall + 3), Color("e8d08a"), 1.0)
				x += width
			draw_rect(Rect2(-36, floor_y, 72, 3.5), Color("8d6644"))
			draw_rect(Rect2(-36, floor_y, 72, 1.2), Color("c0956a"))
		for x in [-39, 35]:
			draw_rect(Rect2(x, -84, 4, 86), Color("7d5638"))
		draw_rect(Rect2(-42, -89, 84, 7), Color("8d6644"))
		draw_rect(Rect2(-42, -89, 84, 2), Color("c79f72"))

	func _draw_sundial() -> void:
		Painted.shadow(self, Vector2(2, 2), Vector2(20, 7), Color(0.2, 0.18, 0.12, 0.22))
		draw_rect(Rect2(-8, -26, 16, 26), Color("a69a83"))
		DrawShapes.oval(self, Vector2(0, -28), Vector2(20, 8), Color("c9bea6"))
		draw_colored_polygon(PackedVector2Array([Vector2(-2, -28), Vector2(10, -28), Vector2(-2, -40)]), Color("b8913f"))

	func _draw_lamp() -> void:
		var iron := Color("34313d")
		Painted.shadow(self, Vector2(4, 1), Vector2(14, 6), Color(0.2, 0.18, 0.12, 0.28))
		draw_colored_polygon(PackedVector2Array([Vector2(-7, 2), Vector2(-3, -14), Vector2(3, -14), Vector2(7, 2)]), iron)
		draw_line(Vector2.ZERO, Vector2(0, -116), iron, 5, true)
		draw_line(Vector2(-1.4, -14), Vector2(-1.4, -114), Color("6a6678"), 1.2, true)
		draw_line(Vector2(-9, -108), Vector2(9, -108), iron, 3, true)
		draw_colored_polygon(PackedVector2Array([Vector2(-6, -114), Vector2(6, -114), Vector2(9, -132), Vector2(-9, -132)]), Color("ffe9a8"))
		draw_circle(Vector2(0, -122), 4.0, Color("fffbe6"))
		for x in [-1.0, 1.0]:
			draw_line(Vector2(x * 6, -114), Vector2(x * 9, -132), iron, 1.8, true)
		draw_colored_polygon(PackedVector2Array([Vector2(-11, -132), Vector2(11, -132), Vector2(0, -143)]), iron)
