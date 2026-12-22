extends Node2D
## Rosecourt, the King's garden: the Lower Lawn at the gate, the Rose Walk up
## between clipped hedges, the Fountain Terrace with the Orangery on its west
## flank and the King's Pavilion on the top terrace. Lawns, gravel and terraces
## are floor drawing; hedges, the fountain, the orangery, the pavilion, arches
## and topiary are Y-sorted props with real layer-2 footprints. Artwork is
## original procedural geometry. Guests are balance data ("rosecourt.*").

const Village = preload("res://scripts/village.gd")
const Fonts = preload("res://scripts/fonts.gd")
const DrawShapes = preload("res://addons/hatchery/draw/shapes.gd")
const Painted = preload("res://scripts/painted.gd")
const Masonry = preload("res://scripts/masonry.gd")
const Sketch = preload("res://scripts/sketch.gd")
const Ground = preload("res://scripts/ground_detail.gd")
## Larger than the other maps, so the salons stand well apart.
## Room round a prop's art for its soft shadow, eaves and finials.
const MARGIN: float = 48.0
const WORLD_SIZE := Vector2(2240, 1560)
const AREA_ID: String = "rosecourt"

## Hedges are long rows; the gaps between them are the routes up the garden,
## each wide enough for the helper's grid.
const PROP_LAYOUT = [
	{"kind": "pavilion", "at": Vector2(1120, 240)},
	{"kind": "fountain", "at": Vector2(1120, 830)},
	{"kind": "orangery", "at": Vector2(290, 740)},
	{"kind": "arch", "at": Vector2(1850, 795)},
	{"kind": "hedge", "at": Vector2(565, 1150), "length": 670},
	{"kind": "hedge", "at": Vector2(1675, 1150), "length": 670},
	{"kind": "hedge", "at": Vector2(675, 580), "length": 430},
	{"kind": "hedge", "at": Vector2(1565, 580), "length": 430},
	{"kind": "topiary", "at": Vector2(1020, 1120)},
	{"kind": "topiary", "at": Vector2(1220, 1120)},
	{"kind": "topiary", "at": Vector2(1000, 567)},
	{"kind": "topiary", "at": Vector2(1240, 567)},
	{"kind": "topiary", "at": Vector2(380, 1420)},
	{"kind": "roses", "at": Vector2(1030, 1276)},
	{"kind": "roses", "at": Vector2(1210, 1276)},
	{"kind": "roses", "at": Vector2(1867, 993)},
	{"kind": "roses", "at": Vector2(230, 425)},
	{"kind": "roses", "at": Vector2(1900, 1420)},
	{"kind": "roses", "at": Vector2(2080, 425)},
	{"kind": "statue", "at": Vector2(2010, 510)},
	{"kind": "statue", "at": Vector2(300, 1040)},
	{"kind": "topiary", "at": Vector2(262, 210)},
	{"kind": "topiary", "at": Vector2(830, 110)},
	{"kind": "topiary", "at": Vector2(1410, 110)},
	{"kind": "topiary", "at": Vector2(1978, 210)},
	{"kind": "roses", "at": Vector2(560, 1010)},
	{"kind": "roses", "at": Vector2(720, 1060)},
	{"kind": "roses", "at": Vector2(1480, 1060)},
	{"kind": "roses", "at": Vector2(1700, 700)},
	{"kind": "tree", "at": Vector2(115, 200), "variant": 0},
	{"kind": "tree", "at": Vector2(2125, 213), "variant": 1},
	{"kind": "tree", "at": Vector2(100, 1432), "variant": 1},
	{"kind": "tree", "at": Vector2(2140, 1418), "variant": 0},
	{"kind": "tree", "at": Vector2(2110, 908), "variant": 1},
	{"kind": "tree", "at": Vector2(110, 1020), "variant": 0},
	{"kind": "bench", "at": Vector2(1752, 1078)},
	{"kind": "bench", "at": Vector2(300, 1260)},
	{"kind": "flowers", "at": Vector2(804, 1475), "variant": 0},
	{"kind": "flowers", "at": Vector2(1436, 1475), "variant": 1},
	{"kind": "flowers", "at": Vector2(550, 292), "variant": 1},
	{"kind": "flowers", "at": Vector2(1690, 292), "variant": 0},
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
			prop = GardenProp.new()
			prop.kind = kind
			prop.length = float(entry.get("length", 0.0))
		prop.position = entry["at"]
		prop.name = "Rosecourt_%s_%d" % [kind.capitalize(), actors.get_child_count()]
		actors.add_child(prop)
		prop.add_footprint()


func _draw() -> void:
	if _page != null:
		_page.show_on(self)
		return
	# The top terrace is pale gravel; the middle terrace and the Lower Lawn are mown grass.
	draw_rect(Rect2(Vector2.ZERO, WORLD_SIZE), Color("8fa66c"))
	draw_rect(Rect2(0, 0, WORLD_SIZE.x, 570), Color("cfc4a8"))
	Masonry.gravel(self, Rect2(0, 0, WORLD_SIZE.x, 566), Color("cfc4a8"), 1500, 100)
	draw_rect(Rect2(0, 570, WORLD_SIZE.x, 580), Color("94ad70"))
	draw_rect(Rect2(0, 1150, WORLD_SIZE.x, 410), Color("9ab575"))
	for stripe in range(0, int(WORLD_SIZE.x), 130):
		draw_rect(Rect2(stripe, 1150, 65, 410), Color("a3bd7e"))
	# Two formal lawns flank the pavilion's stair; petals and daisies soften the grass.
	for lawn in [Rect2(300, 90, 500, 390), Rect2(1440, 90, 500, 390)]:
		Ground.formal_lawn(self, lawn, Color("94ad70"), Color("9db879"), Color("b4a88c"), Color("d9cfb6"))
	Ground.tufts(self, Rect2(20, 600, 2200, 530), 210, 11, Color("7c9659"), Color("f1ead8"))
	Ground.tufts(self, Rect2(20, 1190, 2200, 350), 150, 12, Color("83a061"), Color("e8a9b8"))
	Ground.meadow(self, Rect2(0, 600, WORLD_SIZE.x, 540), 560, 101, Color("7c9a58"), [Color("f1ead8"), Color("e8a9b8"), Color("c9b4e4")], _is_floor)
	Ground.meadow(self, Rect2(0, 1180, WORLD_SIZE.x, 370), 380, 102, Color("84a45f"), [Color("e8a9b8"), Color("f7e3e8")], _is_floor)
	Ground.stepping_stones(self, Vector2(290, 790), Vector2(460, 915), Color("cfc4a8"))
	Ground.stepping_stones(self, Vector2(1850, 830), Vector2(1960, 1090), Color("cfc4a8"))
	Ground.stepping_stones(self, Vector2(430, 1340), Vector2(1030, 1390), Color("cfc4a8"))
	Ground.stepping_stones(self, Vector2(1210, 1390), Vector2(1810, 1340), Color("cfc4a8"))
	# The Rose Walk: a gravel path from the gate to the fountain and on up to the pavilion.
	draw_rect(Rect2(1050, 570, 140, 990), Color("b8a98a"))
	draw_rect(Rect2(1060, 570, 120, 990), Color("d6c9a8"))
	Masonry.gravel(self, Rect2(1066, 580, 108, 970), Color("d6c9a8"), 520, 103)
	# Low box hedging in rose down both sides of the walk.
	for y in range(580, 1560, 9):
		for x in [1051, 1189]:
			draw_circle(Vector2(x + (y % 4) - 2, y), 7.5, Color("4c7841") if y % 2 else Color("5e8f4d"))
	for y in range(588, 1560, 23):
		for x in [1051, 1189]:
			var rose := Vector2(x + (y % 5) - 2, y + (6 if x > 1100 else 0))
			draw_circle(rose, 5.6, Color("9c2f50"))
			draw_circle(rose + Vector2(-0.8, -0.8), 4.2, Color("d0587c"))
			draw_circle(rose + Vector2(-1, -1), 1.8, Color("f3a9bd"))
	# The Fountain Terrace: a round of flagstones.
	DrawShapes.oval(self, Vector2(1120, 830), Vector2(270, 160), Color("b4a88c"))
	Masonry.flagged_oval(self, Vector2(1120, 830), Vector2(258, 150), Color("d2c7ac"), 104)
	# Paths out to the Orangery and the Rose arbour.
	draw_rect(Rect2(450, 890, 420, 60), Color("d6c9a8"))
	draw_rect(Rect2(1370, 870, 470, 60), Color("d6c9a8"))
	Masonry.gravel(self, Rect2(454, 894, 400, 52), Color("d6c9a8"), 110, 105)
	Masonry.gravel(self, Rect2(1384, 874, 450, 52), Color("d6c9a8"), 120, 106)
	# The pavilion's stair and the red carpet up to the throne.
	draw_rect(Rect2(1030, 280, 180, 290), Color("e2d9c2"))
	for step in range(5):
		draw_line(Vector2(1030, 310 + step * 52), Vector2(1210, 310 + step * 52), Color("c9bea4"), 2.0)
	draw_rect(Rect2(1090, 280, 60, 290), Color("c9a24f"))
	draw_rect(Rect2(1094, 280, 52, 290), Color("8a2840"))
	draw_rect(Rect2(1099, 280, 42, 290), Color("a83a52"))
	for y in range(300, 570, 34):
		draw_colored_polygon(PackedVector2Array([Vector2(1120, y - 8), Vector2(1126, y), Vector2(1120, y + 8), Vector2(1114, y)]), Color("e0c06a"))
	# The garden gate.
	for x in [1020.0, 1220.0]:
		draw_rect(Rect2(x - 16, 1500, 32, 60), Color("8d826e"))
		DrawShapes.oval(self, Vector2(x, 1496), Vector2(20, 8), Color("c9a24f"))
	var font := ThemeDB.fallback_font
	draw_string(Fonts.DISPLAY, Vector2(1040, 1552), "ROSECOURT", HORIZONTAL_ALIGNMENT_LEFT, -1, 26, Color("5a2a3a"))
	for zone in [["LOWER LAWN", Vector2(80, 1200)], ["ORANGERY", Vector2(80, 850)], ["FOUNTAIN TERRACE", Vector2(1420, 680)], ["THE KING'S PAVILION", Vector2(200, 50)]]:
		draw_string(font, zone[1], zone[0], HORIZONTAL_ALIGNMENT_LEFT, -1, 14, Color("5d4a44"))


## Paths and the fountain's court, where no grass grows.
func _is_floor(at: Vector2) -> bool:
	if absf(at.x - 1120) < 82 or ((at - Vector2(1120, 830)) / Vector2(280, 170)).length() < 1.0:
		return true
	return Rect2(440, 880, 440, 80).has_point(at) or Rect2(1360, 860, 490, 80).has_point(at)


class GardenProp extends Node2D:
	const DrawShapes = preload("res://addons/hatchery/draw/shapes.gd")
	var kind: String = "hedge"
	## A hedge row's width in pixels; other props ignore it.
	var length: float = 0.0

	## This one is the twin drawing the picture; see sketch.gd.
	var sketching: bool = false
	var _page: SubViewport

	func _ready() -> void:
		if sketching:
			Painted.dress(self)
		else:
			_page = Sketch.of(self, visual_rect().grow(MARGIN), ["kind", "length"])

	func lights() -> Array[Array]:
		match kind:
			"fountain": return [[Vector2(0, -50), 90.0, Color("bfe8ff", 0.24)]]
			"orangery": return [[Vector2(0, -80), 150.0, Color("ffe6a0", 0.22)]]
			"pavilion": return [[Vector2(0, -80), 130.0, Color("ffd58a", 0.32)]]
		return []

	func visual_rect() -> Rect2:
		match kind:
			"pavilion": return Rect2(-150, -165, 300, 180)
			"fountain": return Rect2(-95, -95, 190, 130)
			"orangery": return Rect2(-140, -170, 280, 185)
			"arch": return Rect2(-50, -110, 100, 118)
			"hedge": return Rect2(-length * 0.5, -46, length, 56)
			"topiary": return Rect2(-22, -70, 44, 76)
			"roses": return Rect2(-24, -26, 48, 32)
			"statue": return Rect2(-22, -96, 44, 104)
		return Rect2()

	func add_footprint() -> void:
		var body := StaticBody2D.new()
		body.collision_layer = 2
		body.collision_mask = 1
		var collision := CollisionShape2D.new()
		collision.name = "Shape"
		collision.add_to_group("helper_obstacle_shape")
		match kind:
			"fountain", "topiary", "roses", "statue":
				var circle := CircleShape2D.new()
				circle.radius = {"fountain": 82.0, "topiary": 16.0, "roses": 18.0, "statue": 16.0}[kind]
				collision.shape = circle
				collision.position = Vector2(0, -18) if kind == "fountain" else Vector2.ZERO
			_:
				var box := RectangleShape2D.new()
				var sizes: Dictionary = {"pavilion": Vector2(260, 60), "orangery": Vector2(250, 56), "arch": Vector2(90, 16), "hedge": Vector2(length, 26)}
				box.size = sizes[kind]
				collision.shape = box
				collision.position = Vector2(0, -24) if kind in ["pavilion", "orangery"] else Vector2(0, -8)
		body.add_child(collision)
		add_child(body)

	func _draw() -> void:
		if _page != null:
			_page.show_on(self)
			return
		match kind:
			"pavilion": _draw_pavilion()
			"fountain": _draw_fountain()
			"orangery": _draw_orangery()
			"arch": _draw_arch()
			"hedge": _draw_hedge()
			"topiary": _draw_topiary()
			"roses": _draw_roses(Vector2.ZERO)
			"statue": _draw_statue()

	func _draw_pavilion() -> void:
		var marble := Color("f2ecdc")
		Painted.shadow(self, Vector2(10, 3), Vector2(170, 30), Color(0.2, 0.18, 0.12, 0.26))
		# Deep shade and velvet hangings within.
		Painted.fade_rect(self, Rect2(-132, -124, 264, 102), Color("3f2338"), Color("7a4a52"))
		Painted.fade_rect(self, Rect2(-44, -122, 88, 100), Color("6e1c30"), Color("b0405a"))
		for fold in range(9):
			draw_line(Vector2(-40 + fold * 10, -120), Vector2(-40 + fold * 10, -24), Color(0.25, 0.04, 0.12, 0.35), 3.0)
		for x in [-120, -72, 72, 120]:
			Painted.fade_rect(self, Rect2(x - 9, -122, 18, 100), marble, marble.darkened(0.08))
			draw_rect(Rect2(x + 3, -122, 6, 100), Color(0.4, 0.34, 0.42, 0.25))
			for flute in [-5, -1]:
				draw_line(Vector2(x + flute, -116), Vector2(x + flute, -28), Color(0.5, 0.45, 0.4, 0.3), 1.2)
			draw_rect(Rect2(x - 13, -126, 26, 7), Color("d9b45a"))
			draw_rect(Rect2(x - 12, -30, 24, 7), Color("d8cfb8"))
		draw_rect(Rect2(-146, -140, 292, 16), Color("cfc5ab"))
		draw_rect(Rect2(-146, -140, 292, 5), Color("fbf6e9"))
		for dentil in range(24):
			draw_rect(Rect2(-140 + dentil * 12, -129, 6, 5), Color("a99d86"))
		# The dome, its ribs gilded.
		var dome := PackedVector2Array()
		var lit := PackedVector2Array()
		for step in range(25):
			var angle: float = PI + PI * step / 24.0
			dome.append(Vector2(cos(angle) * 126, -140 + sin(angle) * 40))
			lit.append(Vector2(cos(angle) * 92 - 18, -142 + sin(angle) * 31))
		draw_colored_polygon(dome, Color("d9cfbc"))
		draw_colored_polygon(lit, Color(1.0, 0.98, 0.92, 0.55))
		for rib in [-0.75, -0.4, 0.0, 0.4, 0.75]:
			var line := PackedVector2Array()
			for step in range(11):
				line.append(Vector2(rib * 126 * cos(step * PI * 0.05), -140 - 40 * sin(step * PI * 0.05)))
			draw_polyline(line, Color("d9b45a"), 2.0, true)
		draw_line(Vector2(0, -178), Vector2(0, -196), Color("c9a24f"), 5.0)
		draw_circle(Vector2(0, -199), 6, Color("f0d27a"))
		for x in [-96, 96]:
			for step in range(15):
				var at := Vector2(x - 22 + step * 3.2, -118 + sin(step * PI / 14.0) * 20)
				draw_circle(at, 4.2, Color("5f8a4a") if step % 2 else Color("76a35a"))
				if step % 3 == 1:
					draw_circle(at, 3.6, Color("d0587c"))
					draw_circle(at + Vector2(-0.6, -0.6), 1.5, Color("f3a9bd"))
		for step in range(3):
			draw_rect(Rect2(-142 - step * 3, -24 + step * 8, 284 + step * 6, 9), Color("e4dbc6").darkened(step * 0.05))
			draw_rect(Rect2(-142 - step * 3, -24 + step * 8, 284 + step * 6, 2), Color("fffaf0"))

	func _draw_fountain() -> void:
		Painted.shadow(self, Vector2(8, 3), Vector2(106, 38), Color(0.2, 0.18, 0.12, 0.26))
		DrawShapes.oval(self, Vector2(0, -4), Vector2(92, 36), Color("8a7f6b"))
		draw_rect(Rect2(-92, -18, 184, 14), Color("a2967f"))
		DrawShapes.oval(self, Vector2(0, -18), Vector2(92, 35), Color("ddd3bd"))
		DrawShapes.oval(self, Vector2(0, -17), Vector2(80, 28), Color("356c88"))
		DrawShapes.oval(self, Vector2(-3, -16), Vector2(70, 22), Color("5b9cb6"))
		for ripple in [[60, 18], [44, 13], [28, 8]]:
			var ring := PackedVector2Array()
			for step in range(33):
				ring.append(Vector2(0, -17) + Vector2.from_angle(step * TAU / 32.0) * Vector2(ripple[0], ripple[1]))
			draw_polyline(ring, Color(0.9, 0.98, 1.0, 0.45), 1.6, true)
		for lily in [Vector2(-48, -12), Vector2(-38, -7), Vector2(46, -10)]:
			DrawShapes.oval(self, lily, Vector2(8, 4), Color("5f8f56"))
			draw_circle(lily + Vector2(1, -2), 2.4, Color("f3c4d2"))
		draw_colored_polygon(PackedVector2Array([Vector2(-14, -18), Vector2(-6, -40), Vector2(-8, -62), Vector2(8, -62), Vector2(6, -40), Vector2(14, -18)]), Color("d5cab2"))
		draw_colored_polygon(PackedVector2Array([Vector2(2, -18), Vector2(2, -62), Vector2(8, -62), Vector2(6, -40), Vector2(14, -18)]), Color(0.35, 0.3, 0.38, 0.25))
		DrawShapes.oval(self, Vector2(0, -60), Vector2(36, 12), Color("a99d86"))
		DrawShapes.oval(self, Vector2(0, -64), Vector2(36, 12), Color("e9e0cc"))
		DrawShapes.oval(self, Vector2(0, -64), Vector2(29, 8), Color("6fb0c8"))
		for jet in range(9):
			var side: float = (jet - 4) / 4.0
			var arc := PackedVector2Array()
			for step in range(13):
				var along: float = step / 12.0
				arc.append(Vector2(side * 58 * along, -72 - sin(along * PI) * (34 - absf(side) * 12) + along * 50))
			draw_polyline(arc, Color(0.88, 0.97, 1.0, 0.55), 2.2, true)
		draw_line(Vector2(0, -66), Vector2(0, -98), Color(0.92, 0.98, 1.0, 0.85), 4.0, true)
		draw_circle(Vector2(0, -99), 4.5, Color(0.95, 1.0, 1.0, 0.8))

	func _draw_orangery() -> void:
		var frame := Color("f6f1e4")
		Painted.shadow(self, Vector2(10, 3), Vector2(156, 30), Color(0.2, 0.18, 0.12, 0.26))
		Painted.fade_rect(self, Rect2(-124, -132, 248, 108), Color("8fc0bd"), Color("dcefd9"))
		for x in [-82, 0, 82]:
			draw_rect(Rect2(x - 12, -40, 24, 16), Color("b0643f"))
			draw_rect(Rect2(x - 14, -43, 28, 5), Color("d08a5c"))
			draw_line(Vector2(x, -42), Vector2(x, -62), Color("6d5238"), 4.0)
			draw_circle(Vector2(x, -76), 24, Color("3f6b3a"))
			Masonry.foliage(self, Rect2(x - 20, -96, 40, 38), Color("5f8f4a"), 46, x + 200, 6.0)
			for fruit in range(7):
				var at := Vector2(x, -77) + Vector2.from_angle(fruit * 2.4) * (6.0 + fruit * 2.2)
				draw_circle(at, 3.8, Color("e88a2a"))
				draw_circle(at + Vector2(-1, -1), 1.3, Color("ffd08a"))
		for pane in range(8):
			var x: float = -124 + pane * 31
			draw_colored_polygon(PackedVector2Array([Vector2(x + 5, -28), Vector2(x + 13, -28), Vector2(x + 26, -128), Vector2(x + 18, -128)]), Color(1, 1, 1, 0.16))
		for x in range(-124, 128, 31):
			draw_line(Vector2(x, -132), Vector2(x, -24), Color("b9ae99"), 5.0)
			draw_line(Vector2(x - 0.6, -132), Vector2(x - 0.6, -24), frame, 3.6)
		for y in [-96, -60]:
			draw_line(Vector2(-124, y), Vector2(124, y), frame, 2.4)
		draw_colored_polygon(PackedVector2Array([Vector2(-134, -130), Vector2(-90, -170), Vector2(90, -170), Vector2(134, -130)]), Color("9fc9c6"))
		draw_colored_polygon(PackedVector2Array([Vector2(-134, -130), Vector2(-90, -170), Vector2(-30, -170), Vector2(-60, -130)]), Color(1, 1, 1, 0.28))
		for rib in range(9):
			draw_line(Vector2(-134 + rib * 33.5, -130), Vector2(-90 + rib * 22.5, -170), frame, 2.6, true)
		draw_line(Vector2(-92, -170), Vector2(92, -170), Color("d9b45a"), 4.0, true)
		draw_line(Vector2(-138, -130), Vector2(138, -130), frame, 6.0, true)
		Masonry.courses(self, Rect2(-130, -26, 260, 26), Color("cabfa7"), 13.0, 32.0, 107)

	func _draw_arch() -> void:
		Painted.shadow(self, Vector2(4, 2), Vector2(58, 14), Color(0.2, 0.18, 0.12, 0.26))
		for x in [-44, -36, 36, 44]:
			draw_line(Vector2(x, 0), Vector2(x, -70), Color("e9e0cc"), 3.0)
		for rung in range(6):
			for x in [-44, 36]:
				draw_line(Vector2(x, -10 - rung * 12), Vector2(x + 8, -10 - rung * 12), Color("d2c6ac"), 2.0)
		draw_arc(Vector2(0, -70), 40, PI, TAU, 24, Color("3f6b3a"), 15.0, true)
		var rng := RandomNumberGenerator.new()
		rng.seed = 108
		for index in range(90):
			var angle: float = PI + rng.randf() * PI
			var at: Vector2 = Vector2(0, -70) + Vector2.from_angle(angle) * rng.randf_range(31, 50)
			if index % 3 == 0:
				at = Vector2((-40.0 if index % 2 else 40.0) + rng.randf_range(-9, 9), rng.randf_range(-74, -26))
			draw_circle(at, rng.randf_range(2.6, 5.0), Color("5f8f4a").lightened(rng.randf_range(-0.1, 0.2)))
			if index % 4 == 1:
				draw_circle(at, 4.4, Color("b83c60"))
				draw_circle(at + Vector2(-0.8, -0.8), 2.6, Color("ea8aa4"))
		for x in [-40, 40]:
			_draw_roses(Vector2(x, -4))

	func _draw_hedge() -> void:
		var half: float = length * 0.5
		Painted.shadow(self, Vector2(0, 6), Vector2(half + 8, 17), Color(0.2, 0.18, 0.12, 0.28))
		Painted.fade_rect(self, Rect2(-half, -44, length, 46), Color("4b7a42"), Color("2b4c30"))
		var rng := RandomNumberGenerator.new()
		rng.seed = int(position.x)
		for index in range(int(length * 0.9)):
			var high: float = rng.randf()
			var at := Vector2(rng.randf_range(-half + 3, half - 3), lerpf(-2, -40, high))
			draw_circle(at, rng.randf_range(2.2, 4.4), Color("35603a").lerp(Color("5f9450"), clampf(high + rng.randf_range(-0.3, 0.3), 0.0, 1.0)))
		for x in range(int(-half) + 5, int(half), 9):
			draw_circle(Vector2(x, -44 + rng.randf_range(-1.5, 1.5)), 6.6, Color("6fa35a"))
			draw_circle(Vector2(x - 1.5, -47), 3.2, Color("93c274"))
		for index in range(int(length / 42.0)):
			var at := Vector2(rng.randf_range(-half + 12, half - 12), rng.randf_range(-36, -10))
			draw_circle(at, 4.4, Color("b83c60"))
			draw_circle(at + Vector2(-0.8, -0.9), 2.7, Color("ea8aa4"))

	func _draw_topiary() -> void:
		Painted.shadow(self, Vector2(5, 2), Vector2(27, 10), Color(0.2, 0.18, 0.12, 0.26))
		draw_colored_polygon(PackedVector2Array([Vector2(-15, -15), Vector2(15, -15), Vector2(11, 2), Vector2(-11, 2)]), Color("a55b3d"))
		draw_colored_polygon(PackedVector2Array([Vector2(4, -15), Vector2(15, -15), Vector2(11, 2), Vector2(4, 2)]), Color(0.25, 0.1, 0.15, 0.3))
		draw_rect(Rect2(-17, -18, 34, 6), Color("c87a54"))
		draw_line(Vector2(0, -16), Vector2(0, -60), Color("5a4430"), 4.0)
		for ball in [[-33, 18.0], [-59, 12.5]]:
			var centre := Vector2(0, ball[0])
			draw_circle(centre, ball[1], Color("2f5534"))
			var rng := RandomNumberGenerator.new()
			rng.seed = int(position.x) + int(ball[0])
			for index in range(int(ball[1] * 3.4)):
				var out: Vector2 = Vector2.from_angle(rng.randf() * TAU) * sqrt(rng.randf()) * (float(ball[1]) - 2.0)
				draw_circle(centre + out, rng.randf_range(1.8, 3.4), Color("3f7040").lerp(Color("85b868"), clampf(0.5 - (out.x + out.y) / (ball[1] * 2.0), 0.0, 1.0)))

	func _draw_roses(at: Vector2) -> void:
		Painted.shadow(self, at + Vector2(3, 2), Vector2(29, 10), Color(0.2, 0.18, 0.12, 0.26))
		DrawShapes.oval(self, at + Vector2(0, -10), Vector2(24, 15), Color("2f5534"))
		Masonry.ivy(self, at + Vector2(0, -12), Vector2(21, 12), int(at.x + position.x), Color("5a8a48"))
		for offset in [Vector2(-14, -12), Vector2(-5, -21), Vector2(7, -19), Vector2(15, -11), Vector2(1, -10), Vector2(-8, -4), Vector2(9, -3)]:
			draw_circle(at + offset, 5.0, Color("9c2f50"))
			draw_circle(at + offset + Vector2(-0.7, -0.7), 3.8, Color("cf5478"))
			draw_arc(at + offset + Vector2(-0.6, -0.6), 2.2, 0.4, 4.6, 8, Color("f3a9bd"), 1.3, true)

	func _draw_statue() -> void:
		var marble := Color("e6e0d2")
		Painted.shadow(self, Vector2(5, 2), Vector2(28, 10), Color(0.2, 0.18, 0.12, 0.26))
		Masonry.courses(self, Rect2(-18, -24, 36, 24), Color("b9ae99"), 12.0, 18.0, 99)
		draw_rect(Rect2(-21, -27, 42, 5), Color("d9d0bc"))
		draw_rect(Rect2(-21, -4, 42, 5), Color("a3977f"))
		draw_colored_polygon(PackedVector2Array([Vector2(-12, -27), Vector2(12, -27), Vector2(8, -72), Vector2(-8, -72)]), marble)
		draw_colored_polygon(PackedVector2Array([Vector2(3, -27), Vector2(12, -27), Vector2(8, -72), Vector2(3, -72)]), Color(0.35, 0.32, 0.42, 0.3))
		for fold in [-7, -2, 5]:
			draw_line(Vector2(fold, -28), Vector2(fold * 0.6, -58), Color(0.35, 0.32, 0.42, 0.35), 1.3, true)
		draw_circle(Vector2(0, -80), 9, marble)
		draw_arc(Vector2(0, -80), 8, -PI * 0.3, PI * 0.5, 12, Color(0.35, 0.32, 0.42, 0.3), 2.0, true)
		draw_line(Vector2(7, -66), Vector2(19, -90), marble, 4.6, true)
		draw_line(Vector2(-7, -64), Vector2(-14, -48), marble.darkened(0.12), 4.4, true)
		draw_circle(Vector2(20, -93), 4.4, Color("cf5478"))
