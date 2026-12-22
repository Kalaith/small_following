extends Node2D
## Editable, hand-drawn placeholder village. No mockup image is used in the scene.
## Main calls build_props(actors) so props and characters share one Y-sort parent.

const DrawShapes = preload("res://addons/hatchery/draw/shapes.gd")
const Painted = preload("res://scripts/painted.gd")
const Masonry = preload("res://scripts/masonry.gd")
const Sketch = preload("res://scripts/sketch.gd")
const Ground = preload("res://scripts/ground_detail.gd")
## Room round a prop's art for its soft shadow, eaves and finials.
const MARGIN: float = 48.0
const WORLD_SIZE: Vector2 = Vector2(1560.0, 1100.0)
const GRASS: Color = Color("a7b976")
const GRASS_LIGHT: Color = Color("b6c58a")
const PATH_EDGE: Color = Color("b8ab78")
const PATH: Color = Color("d4c293")
const PATH_LIGHT: Color = Color("dccb9e")

# Positions are ground anchors; house geometry extends upward from each anchor.
# Keep these footprints clear of spawn (780, 680) and the three NPC gatherings.
const PROP_LAYOUT = [
	{"kind": "house", "at": Vector2(245, 330), "variant": 0},
	{"kind": "house", "at": Vector2(1245, 285), "variant": 1},
	{"kind": "house", "at": Vector2(1360, 920), "variant": 2},
	{"kind": "house", "at": Vector2(260, 955), "variant": 1},
	{"kind": "well", "at": Vector2(780, 400)},
	{"kind": "market", "at": Vector2(1135, 725)},
	{"kind": "bench", "at": Vector2(400, 700)},
	{"kind": "bench", "at": Vector2(1090, 955)},
	{"kind": "tree", "at": Vector2(83, 200), "variant": 0},
	{"kind": "tree", "at": Vector2(475, 212), "variant": 1},
	{"kind": "tree", "at": Vector2(925, 155), "variant": 0},
	{"kind": "tree", "at": Vector2(1480, 495), "variant": 1},
	{"kind": "tree", "at": Vector2(130, 685), "variant": 0},
	{"kind": "tree", "at": Vector2(535, 1040), "variant": 1},
	{"kind": "tree", "at": Vector2(1460, 1040), "variant": 0},
	{"kind": "flowers", "at": Vector2(350, 350), "variant": 0},
	{"kind": "flowers", "at": Vector2(1120, 305), "variant": 1},
	{"kind": "flowers", "at": Vector2(380, 965), "variant": 0},
	{"kind": "flowers", "at": Vector2(1240, 925), "variant": 1},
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


func build_props(actor_root: Node2D) -> void:
	if _props_built:
		return
	_props_built = true
	for entry in PROP_LAYOUT:
		var data: Dictionary = entry
		var prop: VillageProp = VillageProp.new()
		prop.kind = String(data["kind"])
		prop.variant = int(data.get("variant", 0))
		prop.position = Vector2(data["at"])
		prop.name = "%s_%d" % [prop.kind.capitalize(), actor_root.get_child_count()]
		actor_root.add_child(prop)
		prop.add_footprint()


func _draw() -> void:
	if _page != null:
		_page.show_on(self)
		return
	draw_rect(Rect2(Vector2.ZERO, WORLD_SIZE), GRASS)
	# Broad rounded patches break up the grass without obscuring walkable space.
	Painted.shadow(self, Vector2(265, 205), Vector2(385, 285), Color(GRASS_LIGHT, 0.4))
	Painted.shadow(self, Vector2(1350, 870), Vector2(370, 320), Color("a1b470", 0.4))
	Painted.shadow(self, Vector2(715, 1110), Vector2(620, 205), Color("adbd7d", 0.4))
	_draw_paths()
	_draw_ground_texture()
	Ground.meadow(self, Rect2(Vector2.ZERO, WORLD_SIZE), 520, 311, Color("7f9a58"), [Color("f3e9bf"), Color("e9a9b0"), Color("c9b4e4")], _is_path)
	_draw_fence(Vector2(35, 75), 15, 103.0)
	_draw_fence(Vector2(50, 1070), 5, 100.0)
	_draw_fence(Vector2(1110, 1070), 5, 100.0)


func _draw_paths() -> void:
	var branches: Array[PackedVector2Array] = [
		PackedVector2Array([Vector2(780, 35), Vector2(770, 295), Vector2(790, 595)]),
		PackedVector2Array([Vector2(790, 595), Vector2(805, 850), Vector2(780, 1100)]),
		PackedVector2Array([Vector2(245, 355), Vector2(380, 395), Vector2(575, 570)]),
		PackedVector2Array([Vector2(1210, 310), Vector2(1130, 365), Vector2(1020, 500)]),
		PackedVector2Array([Vector2(285, 960), Vector2(405, 875), Vector2(580, 720)]),
		PackedVector2Array([Vector2(1340, 955), Vector2(1165, 900), Vector2(980, 745)]),
		PackedVector2Array([Vector2(1540, 630), Vector2(1205, 630), Vector2(1005, 630)]),
	]
	for branch in branches:
		draw_polyline(branch, PATH_EDGE, 102.0, true)
		draw_polyline(branch, PATH, 90.0, true)
		for point in branch:
			draw_circle(point, 45.0, PATH)
	_oval(Vector2(790, 625), Vector2(349, 230), PATH_EDGE)
	_oval(Vector2(790, 622), Vector2(342, 225), PATH)
	_oval(Vector2(790, 612), Vector2(313, 199), PATH_LIGHT)
	# A cobbled heart to the square, worn down to earth at its rim.
	Masonry.flagged_oval(self, Vector2(790, 612), Vector2(236, 146), Color("d6c69c"), 41)
	# A small, irregular ring of flat stones belongs to the well's ground plane.
	for i in range(15):
		var angle: float = float(i) * TAU / 15.0
		var at: Vector2 = Vector2(780, 400) + Vector2(cos(angle) * 73.0, sin(angle) * 42.0)
		_oval(at, Vector2(11.0, 6.0), Color("a8a48a"))
		_oval(at + Vector2(0, -1), Vector2(9.0, 4.0), Color("c6bfa2"))


func _draw_ground_texture() -> void:
	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	rng.seed = 71422
	for i in range(550):
		var at: Vector2 = Vector2(rng.randf_range(40.0, 1520.0), rng.randf_range(100.0, 1040.0))
		if _is_path(at):
			if i % 4 == 0:
				_oval(at, Vector2(rng.randf_range(2.0, 5.0), 1.6), Color("bbad84"))
			continue
		var tint: Color = Color("8fA565") if i % 3 != 0 else Color("c3ce95")
		draw_line(at, at + Vector2(-3, -5), tint, 1.6, true)
		draw_line(at + Vector2(3, 0), at + Vector2(4, -7), tint, 1.6, true)
		if i % 13 == 0:
			draw_circle(at + Vector2(-3, -6), 2.6, Color("f5dc91"))
			draw_circle(at + Vector2(4, -8), 2.2, Color("f3e9bf"))
	# Doorstep stones reinforce entrances; these are floor marks, not obstacles.
	for at in [Vector2(245, 347), Vector2(1245, 302), Vector2(1360, 936), Vector2(260, 971)]:
		for row in range(3):
			_oval(at + Vector2(0, float(row) * 16.0), Vector2(16.0 - row * 2.0, 6.0), Color("b6b294"))


func _is_path(at: Vector2) -> bool:
	var plaza: Vector2 = (at - Vector2(790, 622)) / Vector2(352, 240)
	if plaza.length_squared() < 1.0:
		return true
	if absf(at.x - 790.0) < 60.0 or (at.x > 1000.0 and absf(at.y - 630.0) < 60.0):
		return true
	var links: Array[PackedVector2Array] = [
		PackedVector2Array([Vector2(245, 355), Vector2(575, 570)]),
		PackedVector2Array([Vector2(1210, 310), Vector2(1020, 500)]),
		PackedVector2Array([Vector2(285, 960), Vector2(580, 720)]),
		PackedVector2Array([Vector2(1340, 955), Vector2(980, 745)]),
	]
	for link in links:
		if at.distance_to(Geometry2D.get_closest_point_to_segment(at, link[0], link[1])) < 65.0:
			return true
	return false


func _draw_fence(origin: Vector2, count: int, spacing: float) -> void:
	var end: Vector2 = origin + Vector2(float(count - 1) * spacing, 0)
	draw_line(origin + Vector2(0, -6), end + Vector2(0, -6), Color("9b926d"), 5.0)
	draw_line(origin + Vector2(0, -19), end + Vector2(0, -19), Color("c3b58b"), 5.0)
	for i in range(count):
		var at: Vector2 = origin + Vector2(float(i) * spacing, 0)
		draw_line(at, at + Vector2(0, -29), Color("8d8161"), 8.0)
		draw_line(at + Vector2(-2, -1), at + Vector2(-2, -29), Color("d0bd91"), 3.0)


func _oval(center: Vector2, radii: Vector2, tint: Color) -> void:
	DrawShapes.oval(self, center, radii, tint)


class VillageProp:
	extends Node2D

	const INK: Color = Color("605548")
	const SHADOW: Color = Color(0.20, 0.19, 0.28, 0.20)
	var kind: String = "tree"
	var variant: int = 0


	## This one is the twin drawing the picture; see sketch.gd.
	var sketching: bool = false
	var _page: SubViewport

	func _ready() -> void:
		if sketching:
			Painted.dress(self)
		else:
			_page = Sketch.of(self, visual_rect().grow(MARGIN), ["kind", "variant"], Painted.TREE_SWAY if kind == "tree" else 0.0)


	## Where smoke leaves the chimney, or nowhere.
	func smoke() -> Array[Vector2]:
		return [Vector2(60, -170)] if kind == "house" else []


	## Lamplight: where, how far and what colour.
	func lights() -> Array[Array]:
		if kind != "house":
			return []
		return [[Vector2(-57, -58), 34.0, Color("ffb45a", 0.34)], [Vector2(55, -58), 34.0, Color("ffb45a", 0.34)], [Vector2(-30, -70), 26.0, Color("ffc66a", 0.4)]]


	## Local bounds of the drawn art, from feet anchor up to roof or canopy. Actors
	## placed inside would be hidden by Y sorting or read as standing in the prop.
	func visual_rect() -> Rect2:
		match kind:
			"house": return Rect2(-115, -175, 230, 190)
			"tree": return Rect2(-72, -170, 144, 180)
			"well": return Rect2(-72, -148, 144, 160)
			"market": return Rect2(-82, -125, 164, 140)
			"bench": return Rect2(-52, -42, 104, 52)
			"flowers": return Rect2(-40, -26, 80, 40)
		return Rect2()


	func add_footprint() -> void:
		if kind == "flowers":
			return
		var body: StaticBody2D = StaticBody2D.new()
		body.name = "Footprint"
		body.collision_layer = 2
		body.collision_mask = 1
		var collision: CollisionShape2D = CollisionShape2D.new()
		collision.name = "Shape"
		collision.add_to_group("helper_obstacle_shape")
		if kind == "tree" or kind == "well":
			var circle: CircleShape2D = CircleShape2D.new()
			circle.radius = 17.0 if kind == "tree" else 43.0
			collision.shape = circle
			collision.position = Vector2(0, -9)
		else:
			var box: RectangleShape2D = RectangleShape2D.new()
			match kind:
				"house":
					box.size = Vector2(182, 70)
					collision.position = Vector2(0, -34)
				"market":
					box.size = Vector2(132, 42)
					collision.position = Vector2(0, -18)
				"bench":
					box.size = Vector2(85, 20)
					collision.position = Vector2(0, -8)
			collision.shape = box
		body.add_child(collision)
		add_child(body)


	func _draw() -> void:
		if _page != null:
			_page.show_on(self)
			return
		match kind:
			"house": _draw_house()
			"tree": _draw_tree()
			"well": _draw_well()
			"market": _draw_market()
			"bench": _draw_bench()
			"flowers": _draw_flowers()


	func _draw_house() -> void:
		var roof: Color = [Color("ae6a50"), Color("66836f"), Color("b18a4e")][variant]
		Painted.shadow(self, Vector2(14, 6), Vector2(128, 28), SHADOW)
		# Chimney first, so the roof sits in front of its foot.
		Masonry.courses(self, Rect2(48, -162, 24, 50), Color("a89a84"), 8.0, 12.0, 3)
		draw_rect(Rect2(44, -167, 32, 8), Color("7d7361"))
		draw_rect(Rect2(44, -167, 32, 3), Color("a39882"))
		# Limewashed walls on a stone footing, framed in dark timber.
		draw_rect(Rect2(-90, -101, 180, 102), INK)
		Painted.fade_rect(self, Rect2(-86, -98, 172, 96), Color("dcc797"), Color("f0dfb6"))
		Masonry.courses(self, Rect2(-88, -20, 176, 20), Color("a7a18b"), 10.0, 22.0, variant + 11)
		var timber := Color("7a5b41")
		for x in [-84, -30, 30, 84]:
			draw_line(Vector2(x, -98), Vector2(x, -20), timber, 6.0)
			draw_line(Vector2(x - 2, -98), Vector2(x - 2, -20), timber.lightened(0.18), 1.4)
		draw_line(Vector2(-86, -86), Vector2(86, -86), timber, 5.0)
		draw_line(Vector2(-86, -23), Vector2(86, -23), timber, 5.0)
		for side in [-1.0, 1.0]:
			draw_line(Vector2(side * 82, -34), Vector2(side * 74, -25), timber, 4.0, true)
			draw_line(Vector2(side * 34, -34), Vector2(side * 42, -25), timber, 4.0, true)
		# The eaves throw a soft line of shade on the wall.
		Painted.fade_rect(self, Rect2(-86, -98, 172, 22), Color(0.2, 0.13, 0.2, 0.42), Color(0.2, 0.13, 0.2, 0.0))
		draw_colored_polygon(PackedVector2Array([Vector2(-116, -95), Vector2(-24, -175), Vector2(34, -175), Vector2(117, -95), Vector2(110, -83), Vector2(-109, -83)]), INK)
		Masonry.tiles(self, Vector2(-111, -89), Vector2(112, -89), Vector2(-22, -170), Vector2(32, -170), roof, 6, variant + 21)
		draw_line(Vector2(-108, -86), Vector2(109, -86), roof.lightened(0.28), 3.0, true)
		draw_colored_polygon(PackedVector2Array([Vector2(-111, -89), Vector2(-22, -170), Vector2(-4, -170), Vector2(-68, -89)]), Color(1.0, 0.93, 0.7, 0.13))
		Masonry.door(self, Vector2(0, -2), 17.0, 68.0, Color("8d826e"), Color("8f6a45"))
		draw_rect(Rect2(-28, -4, 56, 7), Color("b5ad97"))
		draw_rect(Rect2(-28, -4, 56, 2), Color("d2cbb5"))
		# A lantern by the door.
		draw_line(Vector2(-30, -78), Vector2(-24, -78), Color("3a3238"), 2.0)
		draw_rect(Rect2(-33, -76, 7, 10), Color("ffd98a"))
		draw_rect(Rect2(-34, -78, 9, 3), Color("3a3238"))
		_draw_window(Vector2(-57, -58))
		_draw_window(Vector2(55, -58))
		if variant != 2:
			Masonry.ivy(self, Vector2(82, -52), Vector2(12, 42), variant + 5)
			Masonry.ivy(self, Vector2(74, -90), Vector2(22, 9), variant + 6)
		else:
			Masonry.ivy(self, Vector2(-84, -40), Vector2(10, 34), 8)


	func _draw_window(at: Vector2) -> void:
		for side in [-1.0, 1.0]:
			var shutter := Rect2(at + Vector2(side * 21.0 - 5.0, -18), Vector2(10, 35))
			draw_rect(shutter, [Color("5f7f86"), Color("8a4f4a"), Color("5d7a55")][variant])
			for slat in range(5):
				draw_line(shutter.position + Vector2(1, 4 + slat * 7), shutter.position + Vector2(9, 4 + slat * 7), Color(0.1, 0.1, 0.15, 0.3), 1.2)
		draw_rect(Rect2(at - Vector2(16, 19), Vector2(32, 37)), Color("6b4f38"))
		Painted.fade_rect(self, Rect2(at - Vector2(13, 16), Vector2(26, 30)), Color("8a6a58"), Color("ffd07a"))
		draw_line(at + Vector2(-10, 4), at + Vector2(-2, -13), Color(1, 1, 1, 0.3), 3.0, true)
		draw_line(at + Vector2(0, -16), at + Vector2(0, 14), Color("e6cf98"), 2.4)
		draw_line(at + Vector2(-13, -2), at + Vector2(13, -2), Color("e6cf98"), 2.4)
		# A box of flowers on the sill.
		draw_rect(Rect2(at + Vector2(-18, 18), Vector2(36, 7)), Color("80593a"))
		for index in range(9):
			var bloom: Vector2 = at + Vector2(-16 + index * 4, 16 - (index % 3) * 2.5)
			draw_circle(bloom + Vector2(0, 2), 2.8, Color("5f8148"))
			draw_circle(bloom, 2.1, [Color("e0708a"), Color("f0d27a"), Color("f4eee2")][(index + variant) % 3])


	func _draw_tree() -> void:
		var leaf: Color = Color("5f8550") if variant == 0 else Color("7f9450")
		var bark := Color("7c6046")
		Painted.shadow(self, Vector2(12, 3), Vector2(74, 24), SHADOW)
		draw_colored_polygon(PackedVector2Array([Vector2(-23, 3), Vector2(-12, -14), Vector2(-9, -88), Vector2(12, -88), Vector2(14, -14), Vector2(24, 4), Vector2(6, 0), Vector2(-6, 2)]), bark)
		draw_line(Vector2(2, -40), Vector2(34, -80), bark, 9.0, true)
		draw_line(Vector2(0, -52), Vector2(-28, -84), bark, 8.0, true)
		for groove in [[-6, -8, -4, -80], [1, -3, 1, -62], [8, -10, 7, -78]]:
			draw_line(Vector2(groove[0], groove[1]), Vector2(groove[2], groove[3]), bark.darkened(0.3), 1.6, true)
		draw_line(Vector2(-9, -12), Vector2(-7, -78), bark.lightened(0.28), 3.0, true)
		# The crown: big shaded masses, then clumps catching the light at the top left.
		var rng := RandomNumberGenerator.new()
		rng.seed = 90 + variant + int(position.x)
		for mass in [[0, -92, 56], [-36, -100, 34], [36, -104, 34], [-16, -128, 36], [18, -130, 34]]:
			draw_circle(Vector2(mass[0], mass[1]) * Vector2(1, 1), float(mass[2]) * (0.86 if mass[2] == 56 else 1.0), leaf.darkened(0.34))
		for layer in range(4):
			var tint: Color = [leaf.darkened(0.2), leaf, leaf.lightened(0.14), leaf.lightened(0.3)][layer]
			for index in range([26, 26, 20, 13][layer]):
				var out := Vector2.from_angle(rng.randf() * TAU) * sqrt(rng.randf())
				var at: Vector2 = Vector2(-layer * 5.0, -106 - layer * 6.0) + out * Vector2(56 - layer * 8.0, 46 - layer * 6.0)
				_leaf_clump(at, rng.randf_range(9.0, 15.0) - layer * 2.0, tint, rng.randf() * TAU)
		if variant == 1:
			for index in range(11):
				var fruit := Vector2.from_angle(rng.randf() * TAU) * sqrt(rng.randf()) * Vector2(50, 38) + Vector2(0, -100)
				draw_circle(fruit, 3.6, Color("a83f38"))
				draw_circle(fruit + Vector2(-1, -1.2), 1.3, Color("f0a08a"))
		for tuft in range(7):
			var root := Vector2(-22 + tuft * 7.5, 3 + (tuft % 2) * 2)
			draw_line(root, root + Vector2(-2 + tuft % 3 * 2, -8), leaf.lightened(0.08), 1.8, true)


	## A clump is a scalloped puff, so the crown's edge reads as leaves.
	func _leaf_clump(at: Vector2, reach: float, tint: Color, turn: float) -> void:
		var points := PackedVector2Array()
		for index in range(20):
			points.append(at + Vector2.from_angle(turn + index * TAU / 20.0) * reach * (1.0 if index % 4 < 2 else 0.80) * Vector2(1.0, 0.86))
		draw_colored_polygon(points, tint)


	func _draw_well() -> void:
		Painted.shadow(self, Vector2(9, 6), Vector2(72, 27), SHADOW)
		for x in [-52, 52]:
			draw_line(Vector2(x, -12), Vector2(x, -104), INK, 9.0, true)
		# The barrel: a curved wall of stones darkening to the right.
		for step in range(26):
			var angle: float = PI * step / 25.0
			var next: float = PI * (step + 1) / 25.0
			var shade: Color = Color("aca894").darkened(0.02 + 0.3 * absf(cos(angle) - 0.35))
			draw_colored_polygon(PackedVector2Array([Vector2(-cos(angle) * 49, -33 + sin(angle) * 24), Vector2(-cos(next) * 49, -33 + sin(next) * 24), Vector2(-cos(next) * 49, -5 + sin(next) * 21), Vector2(-cos(angle) * 49, -5 + sin(angle) * 21)]) if step < 25 else PackedVector2Array([Vector2(48, -32), Vector2(49, -32), Vector2(49, -5)]), shade)
		for row in range(2):
			var arc := PackedVector2Array()
			for step in range(21):
				arc.append(Vector2(-cos(PI * step / 20.0) * 49, -24 + row * 10 + sin(PI * step / 20.0) * 23))
			draw_polyline(arc, Color(0.28, 0.28, 0.27, 0.45), 1.4, true)
		for joint in range(9):
			var angle: float = PI * (joint + 0.6) / 9.6
			draw_line(Vector2(-cos(angle) * 49, -32 + sin(angle) * 23 + (joint % 2) * 9), Vector2(-cos(angle) * 49, -23 + sin(angle) * 23 + (joint % 2) * 9), Color(0.28, 0.28, 0.27, 0.45), 1.4)
		_oval(Vector2(0, -34), Vector2(52, 27), Color("8e8b79"))
		_oval(Vector2(0, -36), Vector2(51, 26), Color("d8d3bb"))
		for joint in range(14):
			var out := Vector2.from_angle(joint * TAU / 14.0)
			draw_line(Vector2(0, -36) + out * Vector2(38, 18), Vector2(0, -36) + out * Vector2(50, 25), Color(0.35, 0.33, 0.28, 0.4), 1.3, true)
		_oval(Vector2(0, -34), Vector2(37, 17), Color("26363f"))
		_oval(Vector2(0, -30), Vector2(31, 12), Color("44707c"))
		draw_arc(Vector2(-6, -29), 14.0, 0.2, 2.2, 14, Color(0.8, 0.95, 0.95, 0.6), 1.8, true)
		for x in [-52, 52]:
			draw_line(Vector2(x - 1, -14), Vector2(x - 1, -104), Color("a4835a"), 5.0, true)
			draw_line(Vector2(x - 2.4, -14), Vector2(x - 2.4, -104), Color("cdae7c"), 1.4, true)
		draw_line(Vector2(-56, -82), Vector2(56, -82), INK, 9.0, true)
		draw_line(Vector2(-55, -83), Vector2(55, -83), Color("8f6d49"), 6.0, true)
		for turn in range(6):
			draw_line(Vector2(-9 + turn * 3.4, -87), Vector2(-8 + turn * 3.4, -78), Color("d9c493"), 2.2, true)
		draw_line(Vector2(6, -80), Vector2(6, -56), Color("d9c493"), 1.8, true)
		draw_colored_polygon(PackedVector2Array([Vector2(-2, -56), Vector2(14, -56), Vector2(12, -42), Vector2(0, -42)]), Color("7d5c3e"))
		draw_line(Vector2(-1.5, -52), Vector2(13.5, -52), Color("b9b2a0"), 2.0)
		draw_colored_polygon(PackedVector2Array([Vector2(-72, -98), Vector2(0, -147), Vector2(72, -98), Vector2(67, -89), Vector2(-67, -89)]), INK)
		Masonry.tiles(self, Vector2(-67, -94), Vector2(67, -94), Vector2(-3, -141), Vector2(3, -141), Color("b9714f"), 4, 31)
		draw_colored_polygon(PackedVector2Array([Vector2(-67, -94), Vector2(-3, -141), Vector2(-12, -94)]), Color(1.0, 0.9, 0.7, 0.14))


	func _draw_market() -> void:
		Painted.shadow(self, Vector2(12, 6), Vector2(98, 24), SHADOW)
		draw_rect(Rect2(-64, -76, 128, 40), Color(0.22, 0.16, 0.18, 0.55))
		for x in [-67, 67]:
			draw_line(Vector2(x, 0), Vector2(x, -116), INK, 7.0, true)
			draw_line(Vector2(x - 1, -2), Vector2(x - 1, -110), Color("bda273"), 3.0, true)
		draw_rect(Rect2(-73, -35, 146, 36), INK)
		for plank in range(7):
			draw_rect(Rect2(-71 + plank * 20.4, -31, 19, 30), Color("a88657") if plank % 2 else Color("b79664"))
			draw_line(Vector2(-66 + plank * 20.4, -28), Vector2(-64 + plank * 20.4, -4), Color(0.35, 0.24, 0.15, 0.3), 1.2)
		draw_rect(Rect2(-78, -46, 156, 13), INK)
		draw_rect(Rect2(-77, -46, 154, 8), Color("d9ba84"))
		_draw_produce()
		draw_line(Vector2(-68, -121), Vector2(66, -121), INK, 4.0, true)
		for i in range(6):
			var x: float = -78.0 + float(i) * 26.0
			var tint: Color = Color("f0e2b8") if i % 2 == 0 else Color("bb6f57")
			draw_polygon(PackedVector2Array([Vector2(x + 10, -121), Vector2(x + 34, -121), Vector2(x + 26, -74), Vector2(x, -74)]), PackedColorArray([tint.lightened(0.1), tint.lightened(0.1), tint.darkened(0.12), tint.darkened(0.12)]))
			draw_rect(Rect2(x, -75, 26, 8), tint.darkened(0.05))
			_oval(Vector2(x + 13, -67), Vector2(13, 7), tint.darkened(0.05))
			draw_arc(Vector2(x + 13, -68), 11.0, 0.3, PI - 0.3, 10, Color(0.3, 0.16, 0.14, 0.35), 1.3, true)
		draw_line(Vector2(-78, -76), Vector2(78, -76), Color(0.25, 0.15, 0.15, 0.3), 2.0)


	## Crates of apples and cabbages, and loaves in a basket.
	func _draw_produce() -> void:
		for crate in [[-62, Color("c0503f")], [-22, Color("7fa24d")]]:
			draw_rect(Rect2(crate[0], -58, 36, 13), Color("8a6843"))
			draw_rect(Rect2(crate[0], -58, 36, 3), Color("b28c5c"))
			for index in range(9):
				var at := Vector2(crate[0] + 5 + (index % 5) * 6.5 + (3.0 if index > 4 else 0.0), -60 - (5.0 if index > 4 else 0.0))
				draw_circle(at, 4.4, (crate[1] as Color).darkened(0.16))
				draw_circle(at + Vector2(-0.8, -0.8), 3.4, crate[1])
				draw_circle(at + Vector2(-1.8, -2), 1.1, (crate[1] as Color).lightened(0.5))
		draw_colored_polygon(PackedVector2Array([Vector2(20, -57), Vector2(62, -57), Vector2(57, -44), Vector2(25, -44)]), Color("a37a48"))
		for weave in range(5):
			draw_line(Vector2(23 + weave * 8, -56), Vector2(27 + weave * 7, -45), Color("77552f"), 1.4)
		for i in range(4):
			_oval(Vector2(27.0 + float(i) * 9.5, -60), Vector2(6, 9), Color("a8703a"))
			_oval(Vector2(26.0 + float(i) * 9.5, -61), Vector2(4.6, 7.4), Color("dcaa66"))
			draw_line(Vector2(24.0 + float(i) * 9.5, -62), Vector2(28.0 + float(i) * 9.5, -64), Color("f2d9a4"), 1.4, true)


	func _draw_bench() -> void:
		Painted.shadow(self, Vector2(6, 4), Vector2(58, 15), SHADOW)
		for x in [-34, 34]:
			draw_line(Vector2(x, 2), Vector2(x, -37), INK, 8.0, true)
			draw_line(Vector2(x - 1, 1), Vector2(x - 1, -36), Color("8d6f4c"), 5.0, true)
		for board in [Rect2(-47, -40, 94, 7), Rect2(-47, -31, 94, 6), Rect2(-50, -19, 100, 8), Rect2(-50, -10, 100, 5)]:
			draw_rect(board.grow(1.2), INK)
			draw_rect(board, Color("b08d5e"))
			draw_line(board.position + Vector2(1, 1.2), board.position + Vector2(board.size.x - 1, 1.2), Color("dabb87"), 1.8)
			draw_line(board.position + Vector2(18, 4), board.position + Vector2(52, 4), Color(0.35, 0.24, 0.15, 0.3), 1.0)


	func _draw_flowers() -> void:
		Painted.shadow(self, Vector2(3, 3), Vector2(44, 15), SHADOW)
		Masonry.ivy(self, Vector2(0, -3), Vector2(36, 11), variant + 40, Color("6a8a4c"))
		var petals: Array = [Color("f2c768"), Color("fbe9b0"), Color("e89a5c")] if variant == 0 else [Color("e58fa0"), Color("f7d9dc"), Color("b48ad0")]
		for i in range(17):
			var at: Vector2 = Vector2(-33.0 + float(i) * 4.1, -3.0 - float(i * 5 % 4) * 5.0)
			draw_line(at + Vector2(0, 6), at + Vector2(0, -7), Color("5f7d45"), 1.6, true)
			var tint: Color = petals[i % 3]
			for petal in range(5):
				draw_circle(at + Vector2(0, -9) + Vector2.from_angle(petal * TAU / 5.0 - 1.57) * 2.7, 2.1, tint)
			draw_circle(at + Vector2(0, -9), 1.6, Color("fff2b8") if variant else Color("9a5a2c"))


	func _oval(center: Vector2, radii: Vector2, tint: Color) -> void:
		DrawShapes.oval(self, center, radii, tint)
