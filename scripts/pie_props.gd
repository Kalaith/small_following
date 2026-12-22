extends RefCounted
## The set for Gerald's pie (pie_ending.gd): the abbey's refectory at night, its
## long table and the pie. All in the stage's 1920x1080 space.
const DrawShapes = preload("res://addons/hatchery/draw/shapes.gd")
const Art = preload("res://scripts/pie_art.gd")
## Drawn past the stage's edges, for windows wider or taller than 16:9.
const BLEED: float = 1200.0


## The hall behind everyone: stone, stained glass, the lit doorway and candles.
class Hall extends Node2D:
	const DOOR := Rect2(850, 300, 220, 260)
	var time: float = 0.0
	## How far the door stands open, 0 to 1.
	var door_open: float = 0.0

	func _draw() -> void:
		draw_rect(Rect2(-BLEED, -BLEED, 1920 + BLEED * 2.0, 560 + BLEED), Color("4a4058"))
		for row in range(8):
			var y: float = row * 70.0
			draw_line(Vector2(-BLEED, y), Vector2(1920 + BLEED, y), Color("41384e"), 3)
			for column in range(-8, 26):
				var x: float = column * 140.0 + (70.0 if row % 2 == 0 else 0.0)
				draw_line(Vector2(x, y), Vector2(x, y + 70), Color("41384e"), 3)
		draw_rect(Rect2(-BLEED, 560, 1920 + BLEED * 2.0, 520 + BLEED), Color("6a5648"))
		for board in range(9):
			draw_line(Vector2(-BLEED, 560 + board * board * 9.0), Vector2(1920 + BLEED, 560 + board * board * 9.0), Color("5b493d"), 3)
		draw_rect(Rect2(-BLEED, 548, 1920 + BLEED * 2.0, 14), Color("352c40"))
		for x in [190, 440, 690, 1230, 1480, 1730]:
			_window(Vector2(x, 90))
		for x in [65, 565, 1355, 1855]:
			_candle_stand(Vector2(x, 556))
		_door()
		_rose(Vector2(960, 150), 98.0)

	func _window(at: Vector2) -> void:
		var glass: Array[Color] = [Color("6a4aa8"), Color("8a4f9e"), Color("4f5fae")]
		draw_circle(at, 55, Color("2c2438"))
		draw_rect(Rect2(at.x - 55, at.y, 110, 210), Color("2c2438"))
		draw_circle(at, 45, glass[0])
		for row in range(4):
			for side in range(2):
				draw_rect(Rect2(at.x - 45 + side * 46, at.y + row * 50, 44, 46), glass[(row + side) % 3])

	func _rose(at: Vector2, radius: float) -> void:
		draw_circle(at, radius, Color("b8913f"))
		draw_circle(at, radius - 10, Color("5c3f8c"))
		for spoke in range(12):
			var out := Vector2.from_angle(spoke * TAU / 12.0)
			draw_circle(at + out * radius * 0.62, 15, Color("c2486a") if spoke % 2 == 0 else Color("e0a85a"))
			draw_line(at, at + out * (radius - 8), Color("b8913f"), 3)
		draw_circle(at, 20, Color("f0d890"))

	func _door() -> void:
		var middle := Vector2(DOOR.get_center().x, DOOR.position.y)
		draw_circle(middle, 124, Color("b9ae9a"))
		draw_rect(DOOR.grow_individual(14, 0, 14, 0), Color("b9ae9a"))
		draw_circle(middle, 110, Color("ffe2a0"))
		draw_rect(DOOR, Color("ffe2a0"))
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
			draw_circle(Vector2(edge + side * 14.0, 440), 6, Color("d9b45a"))

	func _candle_stand(foot: Vector2) -> void:
		draw_line(foot, foot + Vector2(0, -190), Color("2a2230"), 7)
		draw_line(foot + Vector2(-32, -175), foot + Vector2(32, -175), Color("2a2230"), 6)
		for x in [-32, 0, 32]:
			Art.flame(self, foot + Vector2(x, -178), time + foot.x + x)


## The long table everyone sits behind, with plates and candles.
class Table extends Node2D:
	const BACK: float = 752.0
	const FRONT: float = 850.0
	var time: float = 0.0
	## Where the guests sit; each has a plate.
	var places: Array[float] = []

	func _draw() -> void:
		draw_rect(Rect2(-30, FRONT, 1980, 150), Color("d9cfe0"))
		for fold in range(25):
			draw_line(Vector2(0 + fold * 80, FRONT + 8), Vector2(-8 + fold * 80, FRONT + 150), Color("c2b5cc"), 4)
		draw_rect(Rect2(-30, FRONT + 122, 1980, 10), Color("c9a24f"))
		draw_colored_polygon(PackedVector2Array([Vector2(-10, BACK), Vector2(1930, BACK), Vector2(1955, FRONT), Vector2(-35, FRONT)]), Color("f1eaf2"))
		draw_line(Vector2(-35, FRONT), Vector2(1955, FRONT), Color("c9a24f"), 5)
		for x in places:
			DrawShapes.oval(self, Vector2(x, 806), Vector2(44, 15), Color("b3a6bd"))
			DrawShapes.oval(self, Vector2(x, 803), Vector2(42, 14), Color("fbf8f2"))
			DrawShapes.oval(self, Vector2(x, 803), Vector2(27, 8), Color("e2d9e4"))
		for x in [525, 1235]:
			draw_line(Vector2(x, 832), Vector2(x, 770), Color("b8913f"), 8)
			DrawShapes.oval(self, Vector2(x, 834), Vector2(24, 7), Color("b8913f"))
			DrawShapes.oval(self, Vector2(x, 770), Vector2(15, 5), Color("d9b45a"))
			Art.flame(self, Vector2(x, 770), time + x)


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
		for slit in [Vector2(-11, -8), Vector2(0, -9), Vector2(11, -8)]:
			if gone < 0.2:
				draw_line(slit + Vector2(-2, 3), slit + Vector2(2, -3), Art.CRUST_DARK, 1.6)

	func _wedge(offset: Vector2, from: float, to: float, colour: Color) -> void:
		var points: PackedVector2Array = Art.ellipse_arc(offset, RADII, from, to)
		if gone > 0.0:
			points.append(offset)
		else:
			points.remove_at(points.size() - 1)
		draw_colored_polygon(points, colour)
