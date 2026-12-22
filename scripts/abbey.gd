extends Node2D
## The hilltop abbey: the Pilgrim Gate and camp at the foot, the cloister with
## its well, scriptorium and herb garden in the middle, and the Abbey Terrace
## above a processional stair, where the Pope sits before the church doors.
## Lawns, gravel and terraces are floor drawing; walls, arcades, the well, the
## church, towers and cypresses are Y-sorted props with real layer-2 footprints.
## Artwork is original procedural geometry. People are balance data ("abbey.*").

const Village = preload("res://scripts/village.gd")
const Fonts = preload("res://scripts/fonts.gd")
const DrawShapes = preload("res://addons/hatchery/draw/shapes.gd")
const Painted = preload("res://scripts/painted.gd")
const Masonry = preload("res://scripts/masonry.gd")
const Sketch = preload("res://scripts/sketch.gd")
const Ground = preload("res://scripts/ground_detail.gd")
const Balance = preload("res://addons/hatchery/core/balance.gd")
## As large as Rosecourt, so the terrace has room for a whole procession.
## Room round a prop's art for its soft shadow, eaves and finials.
const MARGIN: float = 48.0
const WORLD_SIZE := Vector2(2240, 1560)
const AREA_ID: String = "abbey"

## Walls are long rows; the gaps between them are the gate and the processional
## stair, each wide enough for the helper's grid.
const PROP_LAYOUT = [
	{"kind": "church", "at": Vector2(1120, 250)},
	{"kind": "tower", "at": Vector2(610, 262)},
	{"kind": "tower", "at": Vector2(1630, 262)},
	{"kind": "well", "at": Vector2(1120, 830)},
	{"kind": "hall", "at": Vector2(300, 760), "variant": 0},
	{"kind": "hall", "at": Vector2(1960, 800), "variant": 1},
	{"kind": "wall", "at": Vector2(500, 1150), "length": 760},
	{"kind": "wall", "at": Vector2(1740, 1150), "length": 760},
	{"kind": "wall", "at": Vector2(550, 580), "length": 820},
	{"kind": "wall", "at": Vector2(1690, 580), "length": 820},
	{"kind": "arcade", "at": Vector2(820, 1000), "length": 330},
	{"kind": "arcade", "at": Vector2(1440, 1020), "length": 300},
	{"kind": "cypress", "at": Vector2(1020, 1120)},
	{"kind": "cypress", "at": Vector2(1220, 1120)},
	{"kind": "cypress", "at": Vector2(950, 567)},
	{"kind": "cypress", "at": Vector2(1290, 567)},
	{"kind": "cypress", "at": Vector2(380, 1440)},
	{"kind": "cypress", "at": Vector2(1860, 1440)},
	{"kind": "cross", "at": Vector2(1850, 1250)},
	{"kind": "cross", "at": Vector2(260, 1030)},
	{"kind": "cross", "at": Vector2(2030, 430)},
	{"kind": "statue", "at": Vector2(210, 430)},
	{"kind": "tent", "at": Vector2(380, 1370)},
	{"kind": "tent", "at": Vector2(740, 1420)},
	{"kind": "tent", "at": Vector2(1400, 1420)},
	{"kind": "tent", "at": Vector2(2020, 1310)},
	{"kind": "tree", "at": Vector2(115, 200), "variant": 0},
	{"kind": "tree", "at": Vector2(2125, 213), "variant": 1},
	{"kind": "tree", "at": Vector2(100, 1432), "variant": 1},
	{"kind": "tree", "at": Vector2(2140, 1418), "variant": 0},
	{"kind": "tree", "at": Vector2(2110, 908), "variant": 1},
	{"kind": "tree", "at": Vector2(110, 1020), "variant": 0},
	{"kind": "bench", "at": Vector2(1752, 1078)},
	{"kind": "bench", "at": Vector2(300, 1260)},
	{"kind": "flowers", "at": Vector2(1000, 1475), "variant": 0},
	{"kind": "flowers", "at": Vector2(1250, 1475), "variant": 1},
	{"kind": "flowers", "at": Vector2(1830, 300), "variant": 0},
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


## Where the won stand to plead before the Pope, nearest the throne first: rows
## of "abbey.procession.rows.step" spacing, each row a little wider than the last.
static func plea_slots() -> Array[Vector2]:
	var rows: Dictionary = Balance.dict("abbey.procession.rows")
	var centre: float = Balance.vec(Balance.value("abbey.pope.at")).x
	var slots: Array[Vector2] = []
	for row in range(rows.counts.size()):
		var count: int = int(rows.counts[row])
		for index in range(count):
			slots.append(Vector2(centre + (index - (count - 1) * 0.5) * float(rows.step), float(rows.y) + row * float(rows.gap)))
	var throne: Vector2 = Balance.vec(Balance.value("abbey.pope.at"))
	slots.sort_custom(func(a: Vector2, b: Vector2) -> bool: return a.distance_to(throne) < b.distance_to(throne))
	return slots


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
			prop = AbbeyProp.new()
			prop.kind = kind
			prop.length = float(entry.get("length", 0.0))
			prop.variant = int(entry.get("variant", 0))
		prop.position = entry["at"]
		prop.name = "Abbey_%s_%d" % [kind.capitalize(), actors.get_child_count()]
		actors.add_child(prop)
		prop.add_footprint()


func _draw() -> void:
	if _page != null:
		_page.show_on(self)
		return
	# The terrace is pale paving; the cloister and the pilgrim yard are mown grass.
	draw_rect(Rect2(Vector2.ZERO, WORLD_SIZE), Color("8fa66c"))
	draw_rect(Rect2(0, 0, WORLD_SIZE.x, 570), Color("c9c6bd"))
	Masonry.paving(self, Rect2(0, 0, WORLD_SIZE.x, 570), Color("cbc6ba"), Vector2(82, 42), 61)
	draw_rect(Rect2(0, 570, WORLD_SIZE.x, 580), Color("94ad70"))
	draw_rect(Rect2(0, 1150, WORLD_SIZE.x, 410), Color("a39b6c"))
	for stripe in range(0, int(WORLD_SIZE.x), 130):
		draw_rect(Rect2(stripe, 1150, 65, 410), Color("a9a173"))
	# Weeds in the terrace's joints, garth lawns below it, and a yard worn by camps.
	Ground.tufts(self, Rect2(20, 60, 2200, 500), 70, 21, Color("9aa58a"))
	Ground.tufts(self, Rect2(20, 600, 2200, 530), 210, 22, Color("7c9659"), Color("f1ead8"))
	Ground.tufts(self, Rect2(20, 1190, 2200, 350), 150, 23, Color("8a8455"))
	Ground.meadow(self, Rect2(0, 600, WORLD_SIZE.x, 540), 520, 71, Color("7c9a58"), [Color("f1ead8"), Color("c9b4e4"), Color("f0d27a")], _is_floor)
	Ground.meadow(self, Rect2(0, 1180, WORLD_SIZE.x, 370), 300, 72, Color("8f8a55"), [Color("f1ead8"), Color("d9a45a")], _is_floor)
	for side in [Rect2(60, 330, 300, 190), Rect2(1880, 330, 300, 190)]:
		Ground.formal_lawn(self, side, Color("94ad70"), Color("9db879"), Color("a39c8b"), Color("b9b09a"))
	for bed in [Rect2(1620, 950, 90, 86), Rect2(1730, 950, 90, 86), Rect2(1840, 950, 90, 86)]:
		Ground.herb_bed(self, bed, Color("5f8a4a"))
	for bed in [Rect2(400, 985, 100, 86), Rect2(520, 985, 100, 86)]:
		Ground.herb_bed(self, bed, Color("7a8f45"))
	Ground.stepping_stones(self, Vector2(300, 800), Vector2(460, 915), Color("cfc4a8"))
	Ground.stepping_stones(self, Vector2(1960, 840), Vector2(1840, 905), Color("cfc4a8"))
	for fire in [Vector2(560, 1440), Vector2(1560, 1440), Vector2(1960, 1370)]:
		Ground.camp_fire(self, fire)
	# The Pilgrim Way: a gravel road from the gate to the well and on up the stair.
	draw_rect(Rect2(1050, 570, 140, 990), Color("b8a98a"))
	draw_rect(Rect2(1060, 570, 120, 990), Color("d6c9a8"))
	Masonry.gravel(self, Rect2(1064, 580, 112, 970), Color("d6c9a8"), 520, 73)
	for y in range(590, 1560, 46):
		draw_rect(Rect2(1048, y, 6, 6), Color("8d826e"))
		draw_rect(Rect2(1186, y + 23, 6, 6), Color("8d826e"))
	# The well court: a round of flagstones.
	DrawShapes.oval(self, Vector2(1120, 830), Vector2(270, 160), Color("b4a88c"))
	Masonry.flagged_oval(self, Vector2(1120, 830), Vector2(258, 150), Color("d2c7ac"), 74)
	# Paths out to the scriptorium and the herb garden.
	draw_rect(Rect2(450, 890, 420, 60), Color("d6c9a8"))
	draw_rect(Rect2(1370, 870, 470, 60), Color("d6c9a8"))
	Masonry.gravel(self, Rect2(454, 894, 400, 52), Color("d6c9a8"), 110, 75)
	Masonry.gravel(self, Rect2(1384, 874, 450, 52), Color("d6c9a8"), 120, 76)
	# The processional stair, the violet runner and the floor where the won plead.
	draw_rect(Rect2(1030, 280, 180, 290), Color("e2dccd"))
	for step in range(5):
		draw_line(Vector2(1030, 310 + step * 52), Vector2(1210, 310 + step * 52), Color("c9c2b2"), 2.0)
	DrawShapes.oval(self, Vector2(1120, 430), Vector2(460, 170), Color("a9a395"))
	Masonry.flagged_oval(self, Vector2(1120, 430), Vector2(446, 160), Color("dbd5c6"), 77)
	# An inlaid sun of the order, and the violet runner over it to the stair.
	for ring in [[204.0, 74.0], [190.0, 68.0]]:
		draw_polyline(_oval_points(Vector2(1120, 430), Vector2(ring[0], ring[1])), Color("b8913f"), 3.0, true)
	for ray in range(16):
		var out := Vector2.from_angle(ray * TAU / 16.0)
		draw_line(Vector2(1120, 430) + out * Vector2(60, 22), Vector2(1120, 430) + out * Vector2(186, 66), Color("b8913f", 0.55), 2.0, true)
	draw_rect(Rect2(1090, 280, 60, 310), Color("b8913f"))
	draw_rect(Rect2(1094, 280, 52, 310), Color("5b3f8a"))
	draw_rect(Rect2(1099, 280, 42, 310), Color("6b4c9e"))
	for y in range(300, 590, 34):
		draw_colored_polygon(PackedVector2Array([Vector2(1120, y - 9), Vector2(1127, y), Vector2(1120, y + 9), Vector2(1113, y)]), Color("d9b45a"))
	# The pilgrim gate.
	for x in [1020.0, 1220.0]:
		draw_rect(Rect2(x - 16, 1500, 32, 60), Color("8d826e"))
		draw_rect(Rect2(x - 20, 1494, 40, 8), Color("c9c2b2"))
	var font := ThemeDB.fallback_font
	draw_string(Fonts.DISPLAY, Vector2(1040, 1552), "THE ABBEY", HORIZONTAL_ALIGNMENT_LEFT, -1, 26, Color("4a3a5e"))
	for zone in [["PILGRIM GATE", Vector2(80, 1200)], ["SCRIPTORIUM", Vector2(80, 850)], ["CLOISTER", Vector2(1420, 680)], ["ABBEY TERRACE", Vector2(200, 50)]]:
		draw_string(font, zone[1], zone[0], HORIZONTAL_ALIGNMENT_LEFT, -1, 14, Color("5d4a44"))


## Paths, courts and beds, where no grass grows.
func _is_floor(at: Vector2) -> bool:
	if absf(at.x - 1120) < 82 or ((at - Vector2(1120, 830)) / Vector2(280, 170)).length() < 1.0:
		return true
	for area in [Rect2(440, 880, 440, 80), Rect2(1360, 860, 490, 80), Rect2(1610, 940, 330, 110), Rect2(390, 975, 240, 106)]:
		if area.has_point(at):
			return true
	return false


func _oval_points(centre: Vector2, radii: Vector2) -> PackedVector2Array:
	var points := PackedVector2Array()
	for step in range(65):
		points.append(centre + Vector2.from_angle(step * TAU / 64.0) * radii)
	return points


## Camp fires still burning in the pilgrims' yard.
func lights() -> Array[Array]:
	var fires: Array[Array] = []
	for at in [Vector2(560, 1436), Vector2(1560, 1436), Vector2(1960, 1366)]:
		fires.append([at, 95.0, Color("ff8a3c", 0.62)])
	return fires


func smoke() -> Array[Vector2]:
	return [Vector2(560, 1420), Vector2(1560, 1420), Vector2(1960, 1350)]


class AbbeyProp extends Node2D:
	const DrawShapes = preload("res://addons/hatchery/draw/shapes.gd")
	var kind: String = "wall"
	## A wall's or arcade's width in pixels; other props ignore it.
	var length: float = 0.0
	## Which hall: 0 the scriptorium, 1 the infirmary.
	var variant: int = 0

	## This one is the twin drawing the picture; see sketch.gd.
	var sketching: bool = false
	var _page: SubViewport

	func _ready() -> void:
		if sketching:
			Painted.dress(self)
		else:
			_page = Sketch.of(self, visual_rect().grow(MARGIN), ["kind", "length", "variant"], Painted.TREE_SWAY if kind == "cypress" else 0.0)

	func lights() -> Array[Array]:
		match kind:
			"church": return [[Vector2(0, -196), 110.0, Color("ff9ac0", 0.42)], [Vector2(0, -60), 120.0, Color("ffc873", 0.45)], [Vector2(-175, -110), 80.0, Color("b58cff", 0.34)], [Vector2(175, -110), 80.0, Color("b58cff", 0.34)]]
			"tower": return [[Vector2(0, -150), 44.0, Color("ffc873", 0.4)]]
			"hall": return [[Vector2(-50, -72), 60.0, Color("ffb45a", 0.3)], [Vector2(50, -72), 60.0, Color("ffb45a", 0.3)]]
		return []

	func visual_rect() -> Rect2:
		match kind:
			"church": return Rect2(-270, -300, 540, 320)
			"tower": return Rect2(-50, -250, 100, 262)
			"well": return Rect2(-70, -90, 140, 120)
			"hall": return Rect2(-140, -170, 280, 185)
			"wall": return Rect2(-length * 0.5, -46, length, 56)
			"arcade": return Rect2(-length * 0.5, -96, length, 106)
			"cypress": return Rect2(-20, -110, 40, 116)
			"cross": return Rect2(-18, -64, 36, 70)
			"statue": return Rect2(-22, -96, 44, 104)
			"tent": return Rect2(-50, -70, 100, 78)
		return Rect2()

	func add_footprint() -> void:
		var body := StaticBody2D.new()
		body.collision_layer = 2
		body.collision_mask = 1
		var collision := CollisionShape2D.new()
		collision.name = "Shape"
		collision.add_to_group("helper_obstacle_shape")
		match kind:
			"well", "cypress", "cross", "statue":
				var circle := CircleShape2D.new()
				circle.radius = {"well": 56.0, "cypress": 14.0, "cross": 14.0, "statue": 16.0}[kind]
				collision.shape = circle
				collision.position = Vector2(0, -14) if kind == "well" else Vector2.ZERO
			_:
				var box := RectangleShape2D.new()
				var sizes: Dictionary = {"church": Vector2(520, 60), "tower": Vector2(80, 50), "hall": Vector2(250, 56), "wall": Vector2(length, 26), "arcade": Vector2(length, 30), "tent": Vector2(84, 30)}
				box.size = sizes[kind]
				collision.shape = box
				collision.position = Vector2(0, -24) if kind in ["church", "hall", "tower"] else Vector2(0, -8)
		body.add_child(collision)
		add_child(body)

	func _draw() -> void:
		if _page != null:
			_page.show_on(self)
			return
		match kind:
			"church": _draw_church()
			"tower": _draw_tower()
			"well": _draw_well()
			"hall": _draw_hall()
			"wall": _draw_wall()
			"arcade": _draw_arcade()
			"cypress": _draw_cypress()
			"cross": _draw_cross()
			"statue": _draw_statue()
			"tent": _draw_tent()

	func _draw_church() -> void:
		var stone := Color("e3dac6")
		var glass: Array[Color] = [Color("b04a7a"), Color("4f6ec0"), Color("e0a85a"), Color("6a4ab8")]
		Painted.shadow(self, Vector2(10, 2), Vector2(290, 34), Color(0.2, 0.18, 0.12, 0.26))
		# The nave roof rises behind the front.
		Masonry.tiles(self, Vector2(-262, -186), Vector2(262, -186), Vector2(-60, -262), Vector2(60, -262), Color("6c5b78"), 5, 81)
		Masonry.courses(self, Rect2(-250, -190, 500, 168), stone, 15.0, 34.0, 82)
		# The gable, edged in dressed stone.
		draw_colored_polygon(PackedVector2Array([Vector2(-150, -186), Vector2(0, -298), Vector2(150, -186)]), Color("a99d86"))
		draw_colored_polygon(PackedVector2Array([Vector2(-138, -186), Vector2(0, -288), Vector2(138, -186)]), stone.lightened(0.06))
		for row in range(5):
			var half: float = 138.0 * (1.0 - (row + 1) / 6.8)
			draw_line(Vector2(-half, -200 - row * 15), Vector2(half, -200 - row * 15), Color(0.5, 0.45, 0.36, 0.4), 1.0)
		for side in [-1.0, 1.0]:
			for crocket in range(6):
				draw_circle(Vector2(side * lerpf(146, 12, crocket / 5.0), lerpf(-190, -292, crocket / 5.0)), 4.5, Color("cfc3a8"))
		# Buttresses with pinnacles stand between the windows.
		for x in [-246, -118, 118, 246]:
			draw_rect(Rect2(x - 12, -176, 24, 158), Color("a99d86"))
			Masonry.courses(self, Rect2(x - 10, -174, 20, 156), stone.lightened(0.05), 13.0, 20.0, 83 + x)
			draw_colored_polygon(PackedVector2Array([Vector2(x - 13, -174), Vector2(x, -212), Vector2(x + 13, -174)]), Color("c4b89d"))
			draw_circle(Vector2(x, -213), 3.5, Color("d9b45a"))
		for x in [-203, -160, 160, 203]:
			Masonry.window(self, Vector2(x, -62), 14.0, 92.0, Color("b5a98f"), Color("4a3a8c"), Color("c98adf"), glass)
		# The great rose window.
		draw_circle(Vector2(0, -206), 50, Color("a99d86"))
		draw_circle(Vector2(0, -206), 46, Color("d8b765"))
		draw_circle(Vector2(0, -206), 42, Color("3f2c6c"))
		for petal in range(12):
			var out := Vector2.from_angle(petal * TAU / 12.0)
			draw_circle(Vector2(0, -206) + out * 30.0, 7.2, glass[petal % 4].lightened(0.12))
			draw_circle(Vector2(0, -206) + Vector2.from_angle((petal + 0.5) * TAU / 12.0) * 17.0, 4.4, glass[(petal + 1) % 4].lightened(0.3))
			draw_line(Vector2(0, -206), Vector2(0, -206) + out.rotated(TAU / 24.0) * 42.0, Color("d8b765"), 1.8, true)
		draw_circle(Vector2(0, -206), 8, Color("ffe2a0"))
		# The west doors, deep in three carved orders, stand in candlelight.
		for order in range(3):
			Masonry.arch(self, Vector2(0, -22), 74.0 - order * 7.0, 128.0 - order * 7.0, Color("c9bda2").darkened(order * 0.10), Color("ddd2b8").darkened(order * 0.10))
		Masonry.door(self, Vector2(0, -22), 48.0, 102.0, Color("8a7a5e"), Color("7d5836"))
		draw_line(Vector2(0, -124), Vector2(0, -22), Color("3f2a18"), 3.0)
		# Broad steps.
		for step in range(4):
			draw_rect(Rect2(-262 - step * 3, -24 + step * 6, 524 + step * 6, 7), Color("d6ccb6").darkened(step * 0.05))
			draw_rect(Rect2(-262 - step * 3, -24 + step * 6, 524 + step * 6, 2), Color("f2ead7"))
		Masonry.ivy(self, Vector2(-232, -44), Vector2(18, 28), 84)
		Masonry.ivy(self, Vector2(236, -58), Vector2(16, 40), 85)
		draw_line(Vector2(0, -336), Vector2(0, -290), Color("d9b45a"), 5.0)
		draw_line(Vector2(-13, -321), Vector2(13, -321), Color("d9b45a"), 5.0)

	func _draw_tower() -> void:
		var stone := Color("ddd3bd")
		Painted.shadow(self, Vector2(8, 3), Vector2(62, 20), Color(0.2, 0.18, 0.12, 0.26))
		Masonry.courses(self, Rect2(-40, -200, 80, 200), stone, 14.0, 26.0, 86)
		draw_rect(Rect2(18, -200, 22, 200), Color(0.25, 0.2, 0.3, 0.16))
		for y in [-204, -112, -6]:
			draw_rect(Rect2(-45, y, 90, 8), Color("bfb397"))
			draw_rect(Rect2(-45, y, 90, 2.5), Color("efe6d1"))
		Masonry.window(self, Vector2(0, -122), 17.0, 66.0, Color("b5a98f"), Color("2f2440"), Color("6a4a4e"))
		# The bell hangs in the opening.
		draw_colored_polygon(PackedVector2Array([Vector2(-5, -166), Vector2(5, -166), Vector2(12, -142), Vector2(-12, -142)]), Color("c99a3e"))
		draw_line(Vector2(-13, -141), Vector2(13, -141), Color("f0cf83"), 4.0, true)
		draw_circle(Vector2(0, -136), 4, Color("8a6428"))
		Masonry.window(self, Vector2(0, -40), 8.0, 42.0, Color("b5a98f"), Color("4a3a5c"), Color("e8a85c"))
		Masonry.tiles(self, Vector2(-50, -202), Vector2(50, -202), Vector2(-1, -262), Vector2(1, -262), Color("7a4a62"), 6, 87)
		draw_line(Vector2(0, -262), Vector2(0, -280), Color("d9b45a"), 3.0)
		draw_line(Vector2(-6, -273), Vector2(6, -273), Color("d9b45a"), 3.0)
		Masonry.ivy(self, Vector2(-34, -34), Vector2(12, 34), 88)

	func _draw_well() -> void:
		Painted.shadow(self, Vector2(8, 3), Vector2(84, 28), Color(0.2, 0.18, 0.12, 0.26))
		DrawShapes.oval(self, Vector2(0, -4), Vector2(66, 26), Color("7f7564"))
		draw_rect(Rect2(-66, -22, 132, 18), Color("968a75"))
		for joint in range(9):
			var x: float = -58.0 + joint * 14.5
			draw_line(Vector2(x, -10 + 12.0 * sqrt(1.0 - pow(x / 68.0, 2))), Vector2(x, -24 + 14.0 * sqrt(1.0 - pow(x / 68.0, 2))), Color(0.25, 0.22, 0.2, 0.4), 1.5)
		DrawShapes.oval(self, Vector2(0, -22), Vector2(66, 25), Color("cfc4ab"))
		DrawShapes.oval(self, Vector2(0, -21), Vector2(52, 18), Color("22343f"))
		DrawShapes.oval(self, Vector2(0, -18), Vector2(47, 14), Color("4c7f94"))
		draw_arc(Vector2(-10, -20), 20.0, 0.2, 1.9, 14, Color(0.85, 0.96, 1.0, 0.6), 2.0, true)
		for x in [-48, 48]:
			draw_line(Vector2(x, -14), Vector2(x, -84), Color("4d3d2e"), 8.0)
			draw_line(Vector2(x - 1, -14), Vector2(x - 1, -84), Color("8d6f4c"), 4.5)
		draw_line(Vector2(-50, -70), Vector2(50, -70), Color("7a5d3f"), 6.0)
		draw_line(Vector2(0, -68), Vector2(0, -42), Color("d9c493"), 2.0)
		draw_colored_polygon(PackedVector2Array([Vector2(-9, -44), Vector2(9, -44), Vector2(7, -30), Vector2(-7, -30)]), Color("7d5c3e"))
		draw_line(Vector2(-8.5, -40), Vector2(8.5, -40), Color("b9b2a0"), 2.0)
		Masonry.tiles(self, Vector2(-64, -80), Vector2(64, -80), Vector2(-3, -114), Vector2(3, -114), Color("7a4a62"), 4, 89)

	func _draw_hall() -> void:
		var stone: Color = Color("ddd2ba") if variant == 0 else Color("e6d8c8")
		Painted.shadow(self, Vector2(10, 3), Vector2(156, 30), Color(0.2, 0.18, 0.12, 0.26))
		Masonry.courses(self, Rect2(-124, -122, 248, 104), stone, 13.0, 28.0, 90 + variant)
		Masonry.courses(self, Rect2(-130, -26, 260, 26), Color("b3a78e"), 13.0, 34.0, 92)
		Painted.fade_rect(self, Rect2(-124, -122, 248, 22), Color(0.18, 0.12, 0.2, 0.45), Color(0.18, 0.12, 0.2, 0.0))
		for x in [-100, -50, 50, 100]:
			Masonry.window(self, Vector2(x, -46), 12.0, 54.0, Color("a99d86"), Color("54466e"), Color("f0b05e"))
		Masonry.door(self, Vector2(0, -4), 17.0, 74.0, Color("a08f72"), Color("7d5836"))
		Masonry.tiles(self, Vector2(-140, -116), Vector2(140, -116), Vector2(-100, -164), Vector2(100, -164), Color("93583f") if variant == 0 else Color("5f748a"), 4, 93)
		if variant == 0:
			# An open book hangs over the scriptorium's door.
			draw_rect(Rect2(-17, -101, 34, 20), Color("5a3a26"))
			draw_colored_polygon(PackedVector2Array([Vector2(0, -96), Vector2(-14, -99), Vector2(-14, -86), Vector2(0, -83), Vector2(14, -86), Vector2(14, -99)]), Color("f8f1de"))
			draw_line(Vector2(0, -96), Vector2(0, -83), Color("a08f72"), 1.5)
		else:
			# A red cross on the infirmary's lamp-white board.
			draw_circle(Vector2(0, -92), 13, Color("fbf5ea"))
			draw_rect(Rect2(-3, -101, 6, 18), Color("b2384a"))
			draw_rect(Rect2(-9, -95, 18, 6), Color("b2384a"))
		Masonry.ivy(self, Vector2(-116, -60), Vector2(12, 52), 94 + variant)
		Masonry.ivy(self, Vector2(-96, -112), Vector2(30, 8), 96)

	func _draw_wall() -> void:
		var half: float = length * 0.5
		Painted.shadow(self, Vector2(0, 6), Vector2(half + 6, 16), Color(0.2, 0.18, 0.12, 0.26))
		Masonry.courses(self, Rect2(-half, -40, length, 42), Color("b9b09a"), 13.0, 32.0, int(position.x))
		for x in range(int(-half), int(half), 40):
			draw_rect(Rect2(x, -50, 39, 12), Color("8f866f"))
			draw_rect(Rect2(x, -50, 38, 9), Color("d8d0bb"))
			draw_rect(Rect2(x, -50, 38, 2.5), Color("f0e9d6"))
		var rng := RandomNumberGenerator.new()
		rng.seed = int(position.x + position.y)
		for clump in range(int(length / 120.0)):
			var x: float = rng.randf_range(-half + 30, half - 30)
			Masonry.ivy(self, Vector2(x, -34), Vector2(rng.randf_range(16, 34), 13), clump + int(position.x))
			Masonry.ivy(self, Vector2(x + 5, -14), Vector2(9, 15), clump + 50)

	func _draw_arcade() -> void:
		var half: float = length * 0.5
		Painted.shadow(self, Vector2(0, 6), Vector2(half + 8, 16), Color(0.2, 0.18, 0.12, 0.26))
		# Shade within the walk behind the columns.
		draw_rect(Rect2(-half, -92, length, 66), Color(0.20, 0.17, 0.28, 0.42))
		for x in range(int(-half) + 5, int(half) - 5, 40):
			var foot := Vector2(x, -28)
			draw_rect(Rect2(x - 7, -36, 14, 9), Color("c9bea6"))
			draw_rect(Rect2(x - 4.5, -74, 9, 40), Color("efe8d8"))
			draw_rect(Rect2(x + 1.5, -74, 3, 40), Color("c5b99f"))
			draw_rect(Rect2(x - 7, -78, 14, 6), Color("d8cdb4"))
			if x + 40 < half:
				draw_arc(foot + Vector2(20, -48), 16, PI, TAU, 16, Color("a99d86"), 7.0, true)
				draw_arc(foot + Vector2(20, -48), 16, PI, TAU, 16, Color("efe8d8"), 4.5, true)
		Masonry.courses(self, Rect2(-half, -30, length, 32), Color("cfc5ae"), 11.0, 30.0, int(position.x))
		draw_rect(Rect2(-half - 3, -33, length + 6, 6), Color("ece4d1"))
		Masonry.tiles(self, Vector2(-half - 8, -88), Vector2(half + 8, -88), Vector2(-half + 4, -110), Vector2(half - 4, -110), Color("a4664a"), 2, 97)

	func _draw_cypress() -> void:
		Painted.shadow(self, Vector2(5, 2), Vector2(24, 9), Color(0.2, 0.18, 0.12, 0.26))
		draw_rect(Rect2(-3, -10, 6, 11), Color("5a4430"))
		draw_colored_polygon(PackedVector2Array([Vector2(-13, -6), Vector2(-15, -34), Vector2(-9, -78), Vector2(0, -114), Vector2(9, -78), Vector2(15, -34), Vector2(13, -6), Vector2(0, -2)]), Color("28452f"))
		var rng := RandomNumberGenerator.new()
		rng.seed = int(position.x)
		for index in range(64):
			var up: float = rng.randf()
			var half: float = 12.5 * minf(1.0, (1.0 - up) * 1.5)
			var at := Vector2(rng.randf_range(-half, half), lerpf(-8, -106, up))
			draw_line(at, at + Vector2(rng.randf_range(-1.5, 1.5), -9), Color("5d8a52") if at.x < -half * 0.2 else Color("34583a"), 2.6, true)

	func _draw_cross() -> void:
		Painted.shadow(self, Vector2(4, 2), Vector2(24, 8), Color(0.2, 0.18, 0.12, 0.26))
		for step in range(2):
			draw_rect(Rect2(-16 + step * 4, -8 - step * 7, 32 - step * 8, 9), Color("a59a85").lightened(step * 0.12))
			draw_rect(Rect2(-16 + step * 4, -8 - step * 7, 32 - step * 8, 2), Color("e6dfcd"))
		draw_arc(Vector2(0, -48), 12, 0, TAU, 24, Color("b5aa94"), 4.0, true)
		draw_rect(Rect2(-5, -68, 10, 54), Color("8f8570"))
		draw_rect(Rect2(-4, -67, 7, 52), Color("dcd4c1"))
		draw_rect(Rect2(-18, -53, 36, 10), Color("8f8570"))
		draw_rect(Rect2(-17, -52, 34, 7), Color("dcd4c1"))
		Masonry.ivy(self, Vector2(-3, -17), Vector2(9, 7), 98)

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
		draw_line(Vector2(-7, -64), Vector2(-2, -50), marble.darkened(0.12), 4.0, true)
		draw_line(Vector2(7, -64), Vector2(2, -50), marble.darkened(0.2), 4.0, true)
		draw_arc(Vector2(0, -82), 14, PI * 1.05, PI * 1.95, 14, Color("e8c66e"), 2.6, true)

	func _draw_tent() -> void:
		var canvas_cloth: Color = [Color("c69a62"), Color("b9785a"), Color("8f9a68")][int(position.x) % 3]
		Painted.shadow(self, Vector2(8, 2), Vector2(66, 18), Color(0.2, 0.18, 0.12, 0.26))
		for side in [-1.0, 1.0]:
			draw_line(Vector2(side * 24, -38), Vector2(side * 60, 4), Color("d9c493"), 1.2, true)
			draw_line(Vector2(side * 60, 5), Vector2(side * 58, -3), Color("5a4430"), 3.0)
		draw_colored_polygon(PackedVector2Array([Vector2(-50, 1), Vector2(-20, -36), Vector2(0, -70), Vector2(20, -36), Vector2(50, 1)]), canvas_cloth)
		draw_colored_polygon(PackedVector2Array([Vector2(0, -70), Vector2(20, -36), Vector2(50, 1), Vector2(24, 1), Vector2(10, -34)]), Color(0.25, 0.14, 0.2, 0.25))
		for stripe in [-34, -20, 34]:
			draw_line(Vector2(0, -68), Vector2(stripe, 0), canvas_cloth.lightened(0.28), 2.6, true)
		draw_colored_polygon(PackedVector2Array([Vector2(-15, 1), Vector2(0, -42), Vector2(15, 1)]), Color("33222c"))
		draw_colored_polygon(PackedVector2Array([Vector2(-15, 1), Vector2(0, -42), Vector2(-20, -4)]), canvas_cloth.lightened(0.18))
		draw_colored_polygon(PackedVector2Array([Vector2(15, 1), Vector2(0, -42), Vector2(20, -4)]), canvas_cloth.darkened(0.16))
		draw_line(Vector2(0, -68), Vector2(0, -84), Color("6b5a44"), 3.0)
		draw_colored_polygon(PackedVector2Array([Vector2(1, -84), Vector2(19, -78), Vector2(1, -72)]), Color("c2486a"))
