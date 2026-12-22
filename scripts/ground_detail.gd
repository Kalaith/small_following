extends RefCounted
## Flat ground detail for the big later maps: tufts, daisies, formal lawns, tilled
## beds and camp fires, drawn on the floor under everyone. No footprints and no
## text, so routes and crowds never change. Scatter is seeded: a map always looks
## the same.

const DrawShapes = preload("res://addons/hatchery/draw/shapes.gd")
const Painted = preload("res://scripts/painted.gd")
const Masonry = preload("res://scripts/masonry.gd")


## Little grass strokes across `area`; `bloom` adds a flower to every third one.
static func tufts(canvas: Node2D, area: Rect2, count: int, seed_value: int, blade: Color, bloom: Color = Color.TRANSPARENT) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_value
	for index in range(count):
		var at := Vector2(rng.randf_range(area.position.x, area.end.x), rng.randf_range(area.position.y, area.end.y))
		for lean in [-4.0, 0.0, 4.0]:
			canvas.draw_line(at, at + Vector2(lean, -7.0 - absf(lean) * -0.4), blade, 1.5, true)
		if bloom.a > 0.0 and index % 3 == 0:
			canvas.draw_circle(at + Vector2(7, -3), 2.6, bloom)
			canvas.draw_circle(at + Vector2(7, -3), 1.0, Color("e0b84a"))


## Mixed grass, clover, pebbles and small flowers over a whole map, kept off its
## paths: `bare` says whether a point is one.
static func meadow(canvas: Node2D, area: Rect2, count: int, seed_value: int, blade: Color, blooms: Array[Color], bare: Callable) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_value
	for index in range(count):
		var at := Vector2(rng.randf_range(area.position.x + 8, area.end.x - 8), rng.randf_range(area.position.y + 12, area.end.y - 4))
		if bare.call(at):
			continue
		match index % 9:
			0, 1, 2, 3, 4: # A fan of grass, darker at its root.
				var tint: Color = blade.lightened(rng.randf_range(0.0, 0.22))
				for lean in range(5):
					canvas.draw_line(at + Vector2(lean * 1.6 - 3.2, 0), at + Vector2((lean - 2) * 3.6, -rng.randf_range(6.0, 13.0)), tint if lean % 2 else tint.darkened(0.14), 1.6, true)
			5: # Clover.
				for leaf in range(6):
					DrawShapes.oval(canvas, at + Vector2(rng.randf_range(-11, 11), rng.randf_range(-5, 5)), Vector2(3.4, 2.4), blade.lightened(0.12))
			6: # A pebble or two.
				DrawShapes.oval(canvas, at + Vector2(1, 1), Vector2(5, 3), Color(0.2, 0.2, 0.2, 0.2))
				DrawShapes.oval(canvas, at, Vector2(4.6, 2.8), Color("b9b4a2"))
				DrawShapes.oval(canvas, at + Vector2(-1, -0.8), Vector2(2.4, 1.2), Color("d9d5c4"))
			_: # Three small flowers.
				var bloom: Color = blooms[rng.randi() % blooms.size()]
				for flower in range(3):
					var head: Vector2 = at + Vector2(rng.randf_range(-9, 9), rng.randf_range(-9, -4))
					canvas.draw_line(head, head + Vector2(0, 6), blade.darkened(0.1), 1.2, true)
					for petal in range(4):
						canvas.draw_circle(head + Vector2.from_angle(petal * TAU / 4.0) * 1.9, 1.7, bloom)
					canvas.draw_circle(head, 1.2, Color("e0b84a"))


## A clipped lawn panel with a stone kerb and a gravel round at its heart.
static func formal_lawn(canvas: Node2D, area: Rect2, grass: Color, stripe: Color, kerb: Color, gravel: Color) -> void:
	canvas.draw_rect(area.grow(7), kerb)
	canvas.draw_rect(area, grass)
	for x in range(0, int(area.size.x), 80):
		canvas.draw_rect(Rect2(area.position + Vector2(x, 0), Vector2(minf(40, area.size.x - x), area.size.y)), stripe)
	var heart: Vector2 = area.get_center()
	canvas.draw_rect(Rect2(area.position.x, heart.y - 14, area.size.x, 28), gravel)
	canvas.draw_rect(Rect2(heart.x - 18, area.position.y, 36, area.size.y), gravel)
	DrawShapes.oval(canvas, heart, Vector2(96, 60), kerb)
	DrawShapes.oval(canvas, heart, Vector2(89, 54), gravel)
	Masonry.gravel(canvas, Rect2(heart - Vector2(60, 34), Vector2(120, 68)), gravel, 60, 3)
	# A clipped box edge round the panel and a flowerbed in each quarter.
	for quarter in [Vector2(-1, -1), Vector2(1, -1), Vector2(-1, 1), Vector2(1, 1)]:
		var bed: Vector2 = heart + quarter * area.size * Vector2(0.31, 0.32)
		DrawShapes.oval(canvas, bed, Vector2(minf(46, area.size.x * 0.13), minf(28, area.size.y * 0.1)), Color("6f5a42"))
		Masonry.foliage(canvas, Rect2(bed - Vector2(minf(36, area.size.x * 0.1), 14), Vector2(minf(72, area.size.x * 0.2), 26)), Color("5f8a4a"), 40, int(bed.x), 4.0)
		Masonry.foliage(canvas, Rect2(bed - Vector2(minf(34, area.size.x * 0.1), 15), Vector2(minf(68, area.size.x * 0.2), 24)), Color("d0607c"), 16, int(bed.y), 3.4)
	for edge in range(int(area.size.x / 11.0)):
		for y in [area.position.y + 3, area.end.y - 3]:
			canvas.draw_circle(Vector2(area.position.x + 5 + edge * 11, y), 6.0, Color("4f7a42") if edge % 2 else Color("5c8a4c"))


## Tilled rows with seedlings.
static func herb_bed(canvas: Node2D, area: Rect2, leaf: Color) -> void:
	canvas.draw_rect(area.grow(4), Color("8d826e"))
	canvas.draw_rect(area, Color("7d6549"))
	for y in range(12, int(area.size.y), 20):
		canvas.draw_line(area.position + Vector2(6, y + 5), area.position + Vector2(area.size.x - 6, y + 5), Color("6b553c"), 3.0)
		for x in range(12, int(area.size.x) - 4, 18):
			canvas.draw_circle(area.position + Vector2(x, y), 4.5, leaf)
			canvas.draw_circle(area.position + Vector2(x - 1, y - 2), 2.2, leaf.lightened(0.25))


## Trampled earth round a burnt-down camp fire.
static func camp_fire(canvas: Node2D, at: Vector2) -> void:
	Painted.shadow(canvas, at, Vector2(80, 44), Color(0.25, 0.18, 0.12, 0.26))
	DrawShapes.oval(canvas, at, Vector2(26, 13), Color("5b5347"))
	for index in range(9):
		var side := Vector2.from_angle(index * TAU / 9.0)
		DrawShapes.oval(canvas, at + Vector2(side.x * 27, side.y * 14), Vector2(6, 4), Color("a8a192"))
	for log in [Vector2(16, 6), Vector2(-16, 6), Vector2(3, -9)]:
		canvas.draw_line(at + log, at - log * 0.4 + Vector2(0, -4), Color("4a3426"), 5.0, true)
		canvas.draw_line(at + log + Vector2(0, -1), at - log * 0.4 + Vector2(0, -5), Color("7d5638"), 2.0, true)


## Round stepping stones from one point to another.
static func stepping_stones(canvas: Node2D, from: Vector2, to: Vector2, tint: Color) -> void:
	var count: int = maxi(1, int(from.distance_to(to) / 34.0))
	for index in range(count + 1):
		var at: Vector2 = from.lerp(to, float(index) / count) + Vector2(0, 5 if index % 2 == 0 else -5)
		DrawShapes.oval(canvas, at + Vector2(0, 2), Vector2(14, 8), tint.darkened(0.15))
		DrawShapes.oval(canvas, at, Vector2(14, 8), tint)
