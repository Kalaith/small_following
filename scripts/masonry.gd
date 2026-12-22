extends RefCounted
## Building parts shared by the maps: stone courses, tiled roofs, arched windows
## and doors, ivy and flagstones. Drawn once, seeded, on any CanvasItem.

const DrawShapes = preload("res://addons/hatchery/draw/shapes.gd")


static func _rng(seed_value: int) -> RandomNumberGenerator:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_value
	return rng


## A wall of stone blocks, a few of them lighter or darker than the rest.
static func courses(canvas: CanvasItem, area: Rect2, stone: Color, height: float = 14.0, width: float = 30.0, seed_value: int = 5) -> void:
	var rng := _rng(seed_value)
	canvas.draw_rect(area, stone)
	var joint := Color(stone.darkened(0.28), 0.5)
	var row: int = 0
	var y: float = area.position.y
	while y < area.end.y - 0.5:
		var bottom: float = minf(y + height, area.end.y)
		var x: float = area.position.x - (width * 0.5 if row % 2 else 0.0)
		while x < area.end.x:
			var block := Rect2(Vector2(x, y), Vector2(width, bottom - y)).intersection(area)
			var pick: float = rng.randf()
			if pick < 0.34:
				canvas.draw_rect(block.grow(-1.0), stone.lightened(0.10) if pick < 0.16 else stone.darkened(0.07))
			if x > area.position.x:
				canvas.draw_line(Vector2(x, y), Vector2(x, bottom), joint, 1.0)
			x += width
		if row > 0:
			canvas.draw_line(Vector2(area.position.x, y), Vector2(area.end.x, y), joint, 1.0)
		y += height
		row += 1


## Overlapping tiles on a roof slope given by its eave and ridge ends.
static func tiles(canvas: CanvasItem, eave_left: Vector2, eave_right: Vector2, ridge_left: Vector2, ridge_right: Vector2, tint: Color, rows: int = 5, seed_value: int = 9) -> void:
	var rng := _rng(seed_value)
	var corners := PackedVector2Array([eave_left, ridge_left, ridge_right, eave_right] if ridge_left.distance_to(ridge_right) > 1.0 else [eave_left, ridge_left, eave_right])
	canvas.draw_colored_polygon(corners, tint)
	for row in range(rows):
		var low: float = float(row) / rows
		var high: float = float(row + 1) / rows
		var from: Vector2 = eave_left.lerp(ridge_left, low)
		var to: Vector2 = eave_right.lerp(ridge_right, low)
		var above: float = from.y - eave_left.lerp(ridge_left, high).y
		var count: int = maxi(2, int(from.distance_to(to) / 15.0))
		for index in range(count):
			var left: Vector2 = from.lerp(to, float(index) / count)
			var right: Vector2 = from.lerp(to, float(index + 1) / count)
			var middle: Vector2 = (left + right) * 0.5
			var shade: Color = tint.lightened(rng.randf_range(0.0, 0.12)) if rng.randf() < 0.5 else tint.darkened(rng.randf_range(0.0, 0.12))
			var inset: float = (right.x - left.x) * 0.06
			canvas.draw_colored_polygon(PackedVector2Array([left + Vector2(inset, -above * 0.75), left + Vector2(inset, -above * 0.12), middle + Vector2(0, above * 0.12), right + Vector2(-inset, -above * 0.12), right + Vector2(-inset, -above * 0.75)]), shade)
		canvas.draw_line(from, to, Color(tint.darkened(0.45), 0.45), 1.4, true)
	canvas.draw_line(ridge_left, ridge_right, tint.lightened(0.18), 3.0, true)


## The outline of a round-headed opening standing on `foot`.
static func arch_points(foot: Vector2, half: float, height: float) -> PackedVector2Array:
	var points := PackedVector2Array([foot + Vector2(-half, 0)])
	for step in range(17):
		points.append(foot + Vector2(0, -height + half) + Vector2.from_angle(PI + PI * step / 16.0) * half)
	points.append(foot + Vector2(half, 0))
	return points


## An opening whose fill warms towards the bottom.
static func arch(canvas: CanvasItem, foot: Vector2, half: float, height: float, top: Color, bottom: Color) -> void:
	var points: PackedVector2Array = arch_points(foot, half, height)
	var colours := PackedColorArray()
	for point in points:
		colours.append(top.lerp(bottom, clampf((point.y - foot.y + height) / height, 0.0, 1.0)))
	canvas.draw_polygon(points, colours)


## A stone-framed leaded window.
static func window(canvas: CanvasItem, foot: Vector2, half: float, height: float, frame: Color, top: Color, bottom: Color, stained: Array[Color] = []) -> void:
	arch(canvas, foot + Vector2(0, 2), half + 4.0, height + 6.0, frame, frame.darkened(0.12))
	arch(canvas, foot, half, height, top, bottom)
	var bands: int = maxi(2, int(height / 13.0))
	for band in range(bands - 1):
		var y: float = foot.y - height * 0.08 - band * (height - half) / (bands - 1)
		if not stained.is_empty():
			for side in range(2):
				canvas.draw_rect(Rect2(foot.x - half + side * half + 1.0, y - (height - half) / (bands - 1) + 1.0, half - 2.0, (height - half) / (bands - 1) - 2.0), Color(stained[(band + side) % stained.size()], 0.75))
		canvas.draw_line(Vector2(foot.x - half, y), Vector2(foot.x + half, y), Color(0.13, 0.1, 0.16, 0.65), 1.2)
	canvas.draw_line(foot, foot + Vector2(0, -height), Color(0.13, 0.1, 0.16, 0.65), 1.4)
	canvas.draw_line(foot + Vector2(-half * 0.55, -height * 0.45), foot + Vector2(half * 0.1, -height * 0.85), Color(1, 1, 1, 0.22), 2.0, true)
	canvas.draw_rect(Rect2(foot.x - half - 6, foot.y, half * 2 + 12, 4), frame.lightened(0.14))


## A round-headed plank door with iron straps.
static func door(canvas: CanvasItem, foot: Vector2, half: float, height: float, frame: Color, wood: Color) -> void:
	arch(canvas, foot, half + 6.0, height + 6.0, frame, frame.darkened(0.15))
	arch(canvas, foot, half, height, wood.darkened(0.1), wood)
	for index in range(1, 6):
		var x: float = -half + half * 2.0 * index / 6.0
		canvas.draw_line(foot + Vector2(x, 0), foot + Vector2(x, -height + half - sqrt(maxf(0.0, half * half - x * x))), Color(wood.darkened(0.35), 0.8), 1.2)
	for y in [0.25, 0.62]:
		canvas.draw_line(foot + Vector2(-half, -height * y), foot + Vector2(half, -height * y), Color(0.16, 0.13, 0.16, 0.7), 2.4)
	canvas.draw_circle(foot + Vector2(half * 0.55, -height * 0.42), maxf(1.6, half * 0.09), Color("e5c784"))


## A clump of leaves spreading `reach` around a point.
static func ivy(canvas: CanvasItem, at: Vector2, reach: Vector2, seed_value: int, leaf: Color = Color("5f8148")) -> void:
	var rng := _rng(seed_value)
	for index in range(int(reach.x * reach.y / 26.0) + 6):
		var out := Vector2.from_angle(rng.randf() * TAU) * sqrt(rng.randf())
		canvas.draw_circle(at + out * reach, rng.randf_range(2.0, 4.2), leaf.lightened(rng.randf_range(0.0, 0.22)) if index % 3 else leaf.darkened(0.2))


## Leaf dabs scattered over a clipped shape, lighter towards the top.
static func foliage(canvas: CanvasItem, area: Rect2, tint: Color, count: int, seed_value: int, dab: float = 4.0) -> void:
	var rng := _rng(seed_value)
	for index in range(count):
		var at := Vector2(rng.randf_range(area.position.x, area.end.x), rng.randf_range(area.position.y, area.end.y))
		var high: float = 1.0 - (at.y - area.position.y) / maxf(area.size.y, 1.0)
		canvas.draw_circle(at, rng.randf_range(dab * 0.5, dab), tint.darkened(0.16).lerp(tint.lightened(0.24), clampf(high + rng.randf_range(-0.35, 0.35), 0.0, 1.0)))


## Uneven flagstones laid over an oval floor.
static func flagged_oval(canvas: CanvasItem, centre: Vector2, radii: Vector2, stone: Color, seed_value: int) -> void:
	var rng := _rng(seed_value)
	DrawShapes.oval(canvas, centre, radii, stone.darkened(0.16))
	var rings: int = maxi(2, int(radii.y / 28.0))
	for ring in range(rings):
		var inner: float = float(ring) / rings
		var outer: float = float(ring + 1) / rings
		var count: int = maxi(5, int(TAU * radii.x * outer / 62.0))
		var turn: float = rng.randf() * TAU
		for index in range(count):
			var pick: float = rng.randf()
			var shade: Color = stone.lightened(pick * 0.12) if pick < 0.6 else stone.darkened((pick - 0.6) * 0.18)
			var points := PackedVector2Array()
			var from: float = turn + TAU * (index + 0.03) / count
			var to: float = turn + TAU * (index + 0.97) / count
			for step in range(5):
				points.append(centre + Vector2.from_angle(lerpf(from, to, step / 4.0)) * radii * (outer - 0.008))
			for step in range(5):
				points.append(centre + Vector2.from_angle(lerpf(to, from, step / 4.0)) * radii * (inner + 0.012))
			canvas.draw_colored_polygon(points, shade)


## Offset paving slabs across a rectangle.
static func paving(canvas: CanvasItem, area: Rect2, stone: Color, slab: Vector2, seed_value: int) -> void:
	var rng := _rng(seed_value)
	canvas.draw_rect(area, stone.darkened(0.10))
	var row: int = 0
	var y: float = area.position.y
	while y < area.end.y:
		var x: float = area.position.x - (slab.x * 0.5 if row % 2 else 0.0)
		while x < area.end.x:
			var piece := Rect2(Vector2(x, y), slab).intersection(area).grow(-1.2)
			if piece.size.x > 2.0 and piece.size.y > 2.0:
				canvas.draw_rect(piece, stone.lightened(rng.randf_range(0.0, 0.10)) if rng.randf() < 0.6 else stone.darkened(rng.randf_range(0.0, 0.07)))
			x += slab.x
		y += slab.y
		row += 1


## Pebbles strewn along a gravel path.
static func gravel(canvas: CanvasItem, area: Rect2, tint: Color, count: int, seed_value: int) -> void:
	var rng := _rng(seed_value)
	for index in range(count):
		var at := Vector2(rng.randf_range(area.position.x, area.end.x), rng.randf_range(area.position.y, area.end.y))
		DrawShapes.oval(canvas, at, Vector2(rng.randf_range(1.6, 4.0), rng.randf_range(1.0, 2.2)), tint.darkened(0.14) if index % 2 else tint.lightened(0.16))
