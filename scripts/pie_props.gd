extends RefCounted
## The set for Gerald's pie (pie_ending.gd): the abbey's refectory at night, its
## long table and the pie. All in the stage's 1920x1080 space.
const DrawShapes = preload("res://addons/hatchery/draw/shapes.gd")
const Art = preload("res://scripts/pie_art.gd")
const Painted = preload("res://scripts/painted.gd")
const Masonry = preload("res://scripts/masonry.gd")
## Drawn past the stage's edges, for windows wider or taller than 16:9.
const BLEED: float = 1200.0


## The hall's stone, glass, banners and floor. It never changes, so it is drawn once.
class Walls extends Node2D:
	const STONE := Color("5d5070")
	const GLASS: Array[Color] = [Color("8a5fd6"), Color("c05c9e"), Color("4f7ad0"), Color("e0a85a")]

	func _draw() -> void:
		draw_rect(Rect2(-BLEED, -BLEED, 1920 + BLEED * 2.0, 560 + BLEED), STONE.darkened(0.55))
		Masonry.courses(self, Rect2(-420, -120, 2760, 680), STONE, 42.0, 96.0, 31)
		# Night gathers under the vault; candlelight warms the lower courses.
		Painted.fade_rect(self, Rect2(-420, -120, 2760, 420), Color(0.07, 0.04, 0.14, 0.82), Color(0.07, 0.04, 0.14, 0.0))
		Painted.fade_rect(self, Rect2(-420, 300, 2760, 260), Color(1.0, 0.6, 0.3, 0.0), Color(1.0, 0.6, 0.3, 0.16))
		_floor()
		for x in [65, 315, 565, 1355, 1605, 1855]:
			_pillar(x)
		for x in [190, 440, 690, 1230, 1480, 1730]:
			Painted.glow(self, Vector2(x, 170), 190, Color(0.6, 0.45, 1.0, 0.20))
			Masonry.window(self, Vector2(x, 296), 46.0, 250.0, Color("8d7f9c"), Color("5a48a8"), Color("b07ac8"), GLASS)
		for x in [315, 1605]:
			_banner(Vector2(x, 60))
		_rose(Vector2(960, 82), 68.0)

	func _floor() -> void:
		Painted.fade_rect(self, Rect2(-BLEED, 560, 1920 + BLEED * 2.0, 200), Color("8a6a50"), Color("5b4236"))
		draw_rect(Rect2(-BLEED, 760, 1920 + BLEED * 2.0, 320 + BLEED), Color("3a2a2c"))
		for board in range(9):
			var y: float = 560 + board * board * 5.0
			draw_line(Vector2(-BLEED, y), Vector2(1920 + BLEED, y), Color("4d382e"), 3)
			for joint in range(12):
				var x: float = joint * 190.0 + (board * 67) % 190
				draw_line(Vector2(x, y), Vector2(x + (x - 960) * 0.02, y + board * 10 + 5), Color(0.25, 0.16, 0.14, 0.6), 2.0)
		draw_rect(Rect2(-BLEED, 544, 1920 + BLEED * 2.0, 18), Color("3b3048"))
		draw_rect(Rect2(-BLEED, 544, 1920 + BLEED * 2.0, 4), Color("8b7b9b"))

	func _pillar(x: float) -> void:
		draw_rect(Rect2(x - 25, -400, 50, 950), STONE.darkened(0.35))
		Painted.fade_rect(self, Rect2(x - 21, -400, 42, 946), STONE.darkened(0.25), STONE.lightened(0.18))
		draw_rect(Rect2(x - 15, -400, 7, 946), Color(1, 0.9, 1, 0.12))
		draw_rect(Rect2(x + 9, -400, 12, 946), Color(0.1, 0.05, 0.2, 0.28))
		for y in [18, 524]:
			draw_rect(Rect2(x - 32, y, 64, 22), STONE.darkened(0.3))
			draw_rect(Rect2(x - 32, y, 64, 6), STONE.lightened(0.3))

	## A long violet banner of the order: a gold sun, a pointed tail.
	func _banner(at: Vector2) -> void:
		draw_line(at + Vector2(-42, 0), at + Vector2(42, 0), Color("b8913f"), 7, true)
		draw_colored_polygon(PackedVector2Array([at + Vector2(-34, 2), at + Vector2(34, 2), at + Vector2(34, 250), at + Vector2(0, 290), at + Vector2(-34, 250)]), Color("c9a24f"))
		draw_polygon(PackedVector2Array([at + Vector2(-29, 2), at + Vector2(29, 2), at + Vector2(29, 247), at + Vector2(0, 282), at + Vector2(-29, 247)]), PackedColorArray([Color("4a2c78"), Color("4a2c78"), Color("7a4cb0"), Color("8a5cc0"), Color("7a4cb0")]))
		for fold in [-16, 6, 20]:
			draw_line(at + Vector2(fold, 6), at + Vector2(fold, 244), Color(0.12, 0.04, 0.24, 0.28), 5)
		for ray in range(12):
			var out := Vector2.from_angle(ray * TAU / 12.0)
			draw_line(at + Vector2(0, 118) + out * 14, at + Vector2(0, 118) + out * (24 if ray % 2 else 19), Color("e8c66e"), 3, true)
		draw_circle(at + Vector2(0, 118), 11, Color("e8c66e"))

	func _rose(at: Vector2, radius: float) -> void:
		Painted.glow(self, at, radius * 2.3, Color(0.8, 0.5, 1.0, 0.34))
		draw_circle(at, radius + 9, Color("8d7f9c"))
		draw_circle(at, radius, Color("b8913f"))
		draw_circle(at, radius - 8, Color("3f2a6c"))
		for spoke in range(12):
			var out := Vector2.from_angle(spoke * TAU / 12.0)
			var between := Vector2.from_angle((spoke + 0.5) * TAU / 12.0)
			draw_circle(at + out * radius * 0.68, radius * 0.175, GLASS[spoke % 4])
			draw_circle(at + out * radius * 0.68 + Vector2(-3, -3), radius * 0.08, GLASS[spoke % 4].lightened(0.35))
			draw_circle(at + between * radius * 0.40, radius * 0.09, GLASS[(spoke + 1) % 4].lightened(0.2))
			draw_line(at, at + between * (radius - 6), Color("d9b45a"), 3.4, true)
		draw_circle(at, 14, Color("d9b45a"))
		draw_circle(at, 10, Color("fff0b8"))


## What moves in the hall: the lit doorway's leaves and the candles.
class Hall extends Node2D:
	const DOOR := Rect2(850, 300, 220, 260)
	var time: float = 0.0
	## How far the door stands open, 0 to 1.
	var door_open: float = 0.0

	func _draw() -> void:
		_door()
		for x in [65, 565, 1355, 1855]:
			_candle_stand(Vector2(x, 556))

	func _door() -> void:
		var middle := Vector2(DOOR.get_center().x, DOOR.position.y)
		var sill := Vector2(middle.x, DOOR.end.y)
		for order in range(3):
			Masonry.arch(self, sill, 138.0 - order * 9.0, 398.0 - order * 9.0, Color("8d7f9c").darkened(order * 0.1), Color("b7a9c4").darkened(order * 0.1))
		Masonry.arch(self, sill, 110.0, 370.0, Color("ffb45c"), Color("fff0c4"))
		Painted.glow(self, middle + Vector2(0, 90), 100, Color(1.0, 0.98, 0.86, 0.9))
		# Two leaves that fold back against the frame as it opens.
		var leaf: float = 110.0 * (1.0 - door_open * 0.86)
		for side in [-1.0, 1.0]:
			var hinge: float = middle.x + side * 110.0
			var edge: float = hinge - side * leaf
			var shape := PackedVector2Array([Vector2(hinge, DOOR.end.y), Vector2(edge, DOOR.end.y)])
			for step in range(13):
				var x: float = lerpf(edge, hinge, step / 12.0)
				var reach: float = (x - middle.x) / 110.0
				shape.append(Vector2(x, middle.y - 110.0 * sqrt(maxf(0.0, 1.0 - reach * reach))))
			draw_colored_polygon(shape, Color("6e4c30"))
			for plank in range(1, 4):
				var x: float = lerpf(edge, hinge, plank / 4.0)
				draw_line(Vector2(x, middle.y - 110.0 * sqrt(maxf(0.0, 1.0 - pow((x - middle.x) / 110.0, 2.0))) + 4.0), Vector2(x, DOOR.end.y), Color("4a301f"), 3.0)
			for band in [330, 500]:
				draw_line(Vector2(edge, band), Vector2(hinge, band), Color("2f2632"), 9.0)
			draw_circle(Vector2(edge + side * 14.0, 440), 7, Color("7d5a22"))
			draw_circle(Vector2(edge + side * 14.0, 439), 5, Color("f0cf83"))
		# Its light falls across the floor as it opens.
		if door_open > 0.0:
			draw_polygon(PackedVector2Array([Vector2(860, 562), Vector2(1060, 562), Vector2(1190, 756), Vector2(730, 756)]), PackedColorArray([Color(1, 0.82, 0.5, 0.5 * door_open), Color(1, 0.82, 0.5, 0.5 * door_open), Color(1, 0.7, 0.4, 0.0), Color(1, 0.7, 0.4, 0.0)]))

	func _candle_stand(foot: Vector2) -> void:
		draw_line(foot + Vector2(-22, 2), foot + Vector2(0, -16), Color("2a2230"), 6, true)
		draw_line(foot + Vector2(22, 2), foot + Vector2(0, -16), Color("2a2230"), 6, true)
		draw_line(foot, foot + Vector2(0, -190), Color("2a2230"), 8)
		draw_line(foot + Vector2(-2, -10), foot + Vector2(-2, -186), Color("75688a"), 2)
		draw_line(foot + Vector2(-32, -175), foot + Vector2(32, -175), Color("2a2230"), 6)
		for x in [-32, 0, 32]:
			Art.flame(self, foot + Vector2(x, -178), time + foot.x + x)


## The candles burning on the table.
class Candles extends Node2D:
	const AT: Array[float] = [525.0, 1235.0]
	var time: float = 0.0

	func _draw() -> void:
		for x in AT:
			Art.flame(self, Vector2(x, 770), time + x)


## The long table everyone sits behind, laid for supper. Drawn once.
class Table extends Node2D:
	const BACK: float = 752.0
	const FRONT: float = 850.0
	## Where the guests sit; each has a plate.
	var places: Array[float] = []

	func _draw() -> void:
		# Cloth to the floor, in soft folds, with a gold hem and violet swags.
		Painted.fade_rect(self, Rect2(-BLEED, 1010, 1920 + BLEED * 2.0, 70), Color(0.05, 0.02, 0.08, 0.75), Color(0.05, 0.02, 0.08, 0.2))
		Painted.fade_rect(self, Rect2(-60, FRONT, 2040, 182), Color("e9dfea"), Color("a596b8"))
		for fold in range(34):
			var x: float = -50.0 + fold * 60.0
			draw_polygon(PackedVector2Array([Vector2(x, FRONT + 6), Vector2(x + 12, FRONT + 6), Vector2(x + 26, FRONT + 182), Vector2(x - 8, FRONT + 182)]), PackedColorArray([Color(0.35, 0.25, 0.5, 0.0), Color(0.35, 0.25, 0.5, 0.0), Color(0.35, 0.25, 0.5, 0.34), Color(0.35, 0.25, 0.5, 0.34)]))
			draw_line(Vector2(x + 30, FRONT + 10), Vector2(x + 34, FRONT + 176), Color(1, 1, 1, 0.22), 7, true)
		draw_rect(Rect2(-60, FRONT + 158, 2040, 12), Color("c9a24f"))
		draw_rect(Rect2(-60, FRONT + 158, 2040, 3), Color("f3dc98"))
		for swag in range(10):
			var middle := Vector2(96.0 + swag * 192.0, FRONT + 2)
			draw_colored_polygon(Art.ellipse_arc(middle, Vector2(94, 56), 0.0, PI), Color("5b3a8c"))
			draw_colored_polygon(Art.ellipse_arc(middle, Vector2(92, 40), 0.0, PI), Color("7650ac"))
			draw_polyline(Art.ellipse_arc(middle, Vector2(94, 56), 0.05, PI - 0.05), Color("d9b45a"), 3.5, true)
			draw_circle(middle + Vector2(96, 6), 9, Color("d9b45a"))
			draw_line(middle + Vector2(96, 12), middle + Vector2(96, 46), Color("d9b45a"), 5, true)
		draw_polygon(PackedVector2Array([Vector2(-60, BACK), Vector2(1980, BACK), Vector2(1980, FRONT), Vector2(-60, FRONT)]), PackedColorArray([Color("d9cbdc"), Color("d9cbdc"), Color("fdf8f6"), Color("fdf8f6")]))
		draw_polygon(PackedVector2Array([Vector2(-60, 778), Vector2(1980, 778), Vector2(1980, 830), Vector2(-60, 830)]), PackedColorArray([Color("6a4699"), Color("6a4699"), Color("8560b8"), Color("8560b8")]))
		for y in [778, 830]:
			draw_line(Vector2(-60, y), Vector2(1980, y), Color("d9b45a"), 3)
		draw_line(Vector2(-60, FRONT), Vector2(1980, FRONT), Color("c9a24f"), 5)
		# Everyone's shadow, and candlelight pooling on the cloth.
		for x in places:
			Painted.shadow(self, Vector2(x, BACK + 4), Vector2(60, 12), Color(0.2, 0.08, 0.3, 0.2))
		for x in Candles.AT:
			Painted.shadow(self, Vector2(x, 812), Vector2(170, 40), Color(1.0, 0.78, 0.42, 0.22))
		for x in places:
			DrawShapes.oval(self, Vector2(x, 806), Vector2(44, 15), Color("b3a6bd"))
			DrawShapes.oval(self, Vector2(x, 803), Vector2(42, 14), Color("fbf8f2"))
			DrawShapes.oval(self, Vector2(x, 803), Vector2(27, 8), Color("e2d9e4"))
			draw_polyline(Art.ellipse_arc(Vector2(x, 803), Vector2(38, 12), 0.0, TAU), Color("d9b45a"), 1.6, true)
			_goblet(Vector2(x + 52, 838))
		for x in Candles.AT:
			draw_line(Vector2(x, 832), Vector2(x, 770), Color("b8913f"), 8)
			DrawShapes.oval(self, Vector2(x, 834), Vector2(24, 7), Color("b8913f"))
			DrawShapes.oval(self, Vector2(x, 770), Vector2(15, 5), Color("d9b45a"))
		for x in [365, 684, 1236 + 176, 1560]:
			_bread(Vector2(x, 838))

	func _goblet(foot: Vector2) -> void:
		Painted.shadow(self, foot + Vector2(3, 0), Vector2(14, 5), Color(0.2, 0.08, 0.3, 0.3))
		DrawShapes.oval(self, foot, Vector2(10, 4), Color("a87c2e"))
		draw_line(foot, foot + Vector2(0, -18), Color("c9a24f"), 4)
		draw_colored_polygon(PackedVector2Array([foot + Vector2(-10, -38), foot + Vector2(10, -38), foot + Vector2(7, -20), foot + Vector2(0, -15), foot + Vector2(-7, -20)]), Color("d9b45a"))
		draw_colored_polygon(PackedVector2Array([foot + Vector2(3, -38), foot + Vector2(10, -38), foot + Vector2(7, -20), foot + Vector2(1, -15)]), Color(0.4, 0.2, 0.1, 0.3))
		DrawShapes.oval(self, foot + Vector2(0, -38), Vector2(10, 3.6), Color("f3dc98"))
		DrawShapes.oval(self, foot + Vector2(0, -37.6), Vector2(7.6, 2.4), Color("6d1a34"))

	func _bread(at: Vector2) -> void:
		Painted.shadow(self, at + Vector2(3, 2), Vector2(34, 8), Color(0.2, 0.08, 0.3, 0.3))
		DrawShapes.oval(self, at + Vector2(0, -9), Vector2(30, 13), Color("a8692c"))
		DrawShapes.oval(self, at + Vector2(-2, -12), Vector2(26, 9), Color("dba04a"))
		for cut in [-13, 0, 13]:
			draw_line(at + Vector2(cut - 3, -7), at + Vector2(cut + 4, -18), Color("f3d9a0"), 2.6, true)


## The pie in its dish; `gone` of it, 0 to 1, has been handed out.
class Pie extends Node2D:
	const RADII := Vector2(34, 12)
	var gone: float = 0.0

	func _draw() -> void:
		DrawShapes.oval(self, Vector2(0, 4), RADII + Vector2(6, 4), Color(0.15, 0.1, 0.15, 0.3))
		DrawShapes.oval(self, Vector2(0, 2), RADII + Vector2(4, 3), Color("8d95a8"))
		DrawShapes.oval(self, Vector2.ZERO, RADII + Vector2(3, 2), Color("c3cad8"))
		DrawShapes.oval(self, Vector2.ZERO, RADII, Color("6d2030"))
		if gone > 0.97:
			return
		var from: float = PI * 0.5 + TAU * gone
		var to: float = PI * 2.5
		for layer in range(7):
			_wedge(Vector2(0, -layer), from, to, Art.FILLING if gone > 0.0 and layer < 4 else Art.CRUST_DARK)
		_wedge(Vector2(0, -7), from, to, Art.CRUST)
		_lattice(from, to)

	## Berries under a woven top and a crimped rim, on what is left between the angles.
	func _lattice(from: float, to: float) -> void:
		var top := Vector2(0, -7)
		for berry in range(60):
			var out: Vector2 = Vector2.from_angle(berry * 2.4) * sqrt(berry / 60.0) * 0.86
			if _is_left(out, from, to):
				draw_circle(top + out * RADII, 2.0, Color("8a2038") if berry % 3 else Color("b8384f"))
		for lean in [-1.0, 1.0]:
			for strip in range(-2, 3):
				var across: float = strip * 0.36
				var reach: float = sqrt(1.0 - across * across) * 0.92
				var along := Vector2(0.72, 0.69 * lean)
				var side := Vector2(-0.69 * lean, 0.72) * across
				for piece in range(16):
					var a: Vector2 = side + along * lerpf(-reach, reach, piece / 16.0)
					var b: Vector2 = side + along * lerpf(-reach, reach, (piece + 1.0) / 16.0)
					if _is_left(a, from, to) and _is_left(b, from, to):
						draw_line(top + a * RADII + Vector2(0, 0.7), top + b * RADII + Vector2(0, 0.7), Art.CRUST_DARK, 3.6)
						draw_line(top + a * RADII, top + b * RADII, Color("e9b862"), 2.7)
		for crimp in range(34):
			var out: Vector2 = Vector2.from_angle(crimp * TAU / 34.0) * 0.96
			if _is_left(out, from, to):
				draw_circle(top + out * RADII + Vector2(0, 0.5), 2.2, Art.CRUST_DARK)
				draw_circle(top + out * RADII, 1.9, Color("e9b862"))

	## Whether the pie still covers `out`, a point in a circle of radius 1.
	func _is_left(out: Vector2, from: float, to: float) -> bool:
		return fposmod(out.angle() - PI * 0.5, TAU) >= from - PI * 0.5 and to > from

	func _wedge(offset: Vector2, from: float, to: float, colour: Color) -> void:
		var points: PackedVector2Array = Art.ellipse_arc(offset, RADII, from, to)
		if gone > 0.0:
			points.append(offset)
		else:
			points.remove_at(points.size() - 1)
		draw_colored_polygon(points, colour)
