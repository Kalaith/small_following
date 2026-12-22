extends RefCounted
## Flat ground detail for the big later maps: tufts, daisies, formal lawns, tilled
## beds and camp fires, drawn on the floor under everyone. No footprints and no
## text, so routes and crowds never change. Scatter is seeded: a map always looks
## the same.

const DrawShapes = preload("res://addons/hatchery/draw/shapes.gd")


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
	DrawShapes.oval(canvas, at, Vector2(74, 40), Color("93885d"))
	DrawShapes.oval(canvas, at, Vector2(26, 13), Color("5b5347"))
	for index in range(9):
		var side := Vector2.from_angle(index * TAU / 9.0)
		DrawShapes.oval(canvas, at + Vector2(side.x * 27, side.y * 14), Vector2(6, 4), Color("a8a192"))
	DrawShapes.oval(canvas, at, Vector2(12, 6), Color("d9803a"))
	DrawShapes.oval(canvas, at + Vector2(0, -2), Vector2(6, 3), Color("f3c45c"))


## Round stepping stones from one point to another.
static func stepping_stones(canvas: Node2D, from: Vector2, to: Vector2, tint: Color) -> void:
	var count: int = maxi(1, int(from.distance_to(to) / 34.0))
	for index in range(count + 1):
		var at: Vector2 = from.lerp(to, float(index) / count) + Vector2(0, 5 if index % 2 == 0 else -5)
		DrawShapes.oval(canvas, at + Vector2(0, 2), Vector2(14, 8), tint.darkened(0.15))
		DrawShapes.oval(canvas, at, Vector2(14, 8), tint)
