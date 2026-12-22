extends RefCounted
## Pieces of Gerald's pie scene drawn by more than one of its figures: a slice, a
## candle, and the curve both the pie and the mouths are made of.
const Painted = preload("res://scripts/painted.gd")
const CRUST := Color("dba04a")
const CRUST_DARK := Color("a8692c")
const FILLING := Color("8e2438")


## One slice, its tip towards the eater; `bites` of 4 are already gone from it.
static func draw_slice(canvas: CanvasItem, at: Vector2, size: float, bites: int) -> void:
	var left: float = 1.0 - bites * 0.22
	var tip := Vector2(-size * (left * 2.0 - 1.0), 0)
	var back: float = size
	var half: float = size * 0.62 * left
	canvas.draw_colored_polygon(PackedVector2Array([at + tip, at + Vector2(back, -half), at + Vector2(back, half)]), FILLING)
	canvas.draw_colored_polygon(PackedVector2Array([at + tip + Vector2(0, -size * 0.22), at + Vector2(back, -half - size * 0.22), at + Vector2(back, half - size * 0.22)]), CRUST)
	# Berries at the cut edge and a lighter lattice strip over the crust.
	for berry in range(3):
		canvas.draw_circle(at + tip.lerp(Vector2(back, half), 0.35 + berry * 0.24) + Vector2(0, -size * 0.08), size * 0.09, Color("c2455c"))
	canvas.draw_line(at + tip * 0.6 + Vector2(0, -size * 0.22), at + Vector2(back, -size * 0.22), Color("f0c274"), size * 0.1, true)
	canvas.draw_line(at + Vector2(back, -half - size * 0.22), at + Vector2(back, half), CRUST_DARK, size * 0.28)


static func ellipse_arc(centre: Vector2, radii: Vector2, from: float, to: float) -> PackedVector2Array:
	var points := PackedVector2Array()
	for step in range(41):
		var angle: float = lerpf(from, to, step / 40.0)
		points.append(centre + Vector2(cos(angle), sin(angle)) * radii)
	return points


## A candle with a flickering flame, its foot at `at`.
static func flame(canvas: CanvasItem, at: Vector2, time: float) -> void:
	var flicker: float = sin(time * 9.0) * 1.5 + sin(time * 5.3) * 1.5
	canvas.draw_rect(Rect2(at.x - 5, at.y - 30, 10, 30), Color("f0e8d4"))
	canvas.draw_rect(Rect2(at.x + 1, at.y - 30, 4, 30), Color(0.6, 0.4, 0.3, 0.3))
	Painted.glow(canvas, at + Vector2(0, -44), 86 + flicker * 3.0, Color(1.0, 0.68, 0.3, 0.34))
	canvas.draw_colored_polygon(PackedVector2Array([at + Vector2(-6, -38), at + Vector2(0, -58 - flicker), at + Vector2(6, -38), at + Vector2(0, -31)]), Color("ffd36b"))
	canvas.draw_circle(at + Vector2(0, -39), 3.2, Color("fff6d8"))
