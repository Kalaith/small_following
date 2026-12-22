extends RefCounted
## The body and face every person in the game is built on. Robes, hats and tools
## are drawn over them by whoever they belong to.

const Painted = preload("res://scripts/painted.gd")
const SKIN := Color("edc9a3")
const SKINS: Array[Color] = [Color("f0cda6"), Color("eac49a"), Color("d9a877"), Color("b98256"), Color("8f5f3f")]
const HAIRS: Array[Color] = [Color("5a4434"), Color("75604a"), Color("a9793f"), Color("8c4a30"), Color("3a3036"), Color("a9a097")]
const SHADOW := Color(0.18, 0.15, 0.24, 0.24)


## Feet to shoulders: a flared robe with a lit side, a shaded side, folds, a hem
## and sleeves. `shoulder` and `hem` are each half a width and a height.
static func robe(canvas: CanvasItem, shoulder: Vector2, hem: Vector2, coat: Color, bob: float = 0.0, sleeves: bool = true, skin: Color = SKIN) -> void:
	var top: float = shoulder.y + bob
	var ink: Color = coat.darkened(0.58)
	var body := PackedVector2Array([Vector2(-shoulder.x + 2, top - 1), Vector2(shoulder.x - 2, top - 1), Vector2(shoulder.x, top + 3), Vector2(hem.x, hem.y), Vector2(0, hem.y + 2), Vector2(-hem.x, hem.y), Vector2(-shoulder.x, top + 3)])
	canvas.draw_colored_polygon(body, coat)
	canvas.draw_colored_polygon(PackedVector2Array([Vector2(shoulder.x * 0.35, top), Vector2(shoulder.x - 1, top), Vector2(hem.x - 1, hem.y), Vector2(hem.x * 0.42, hem.y + 1)]), Color(ink, 0.24))
	canvas.draw_colored_polygon(PackedVector2Array([Vector2(-shoulder.x + 1, top + 2), Vector2(-shoulder.x * 0.45, top + 1), Vector2(-hem.x * 0.6, hem.y), Vector2(-hem.x + 1, hem.y - 1)]), Color(coat.lightened(0.4), 0.35))
	for fold in [-0.3, 0.12]:
		canvas.draw_line(Vector2(shoulder.x * fold, lerpf(top, hem.y, 0.45)), Vector2(hem.x * fold * 1.3, hem.y), Color(ink, 0.35), 1.2, true)
	canvas.draw_line(Vector2(-hem.x + 1, hem.y - 2.5), Vector2(hem.x - 1, hem.y - 2.5), Color(coat.lightened(0.45), 0.55), 1.4, true)
	outline(canvas, body, ink, 1.6)
	if not sleeves:
		return
	for side in [-1.0, 1.0]:
		var joint := Vector2(side * (shoulder.x - 1.5), top + 4)
		var hand := Vector2(side * lerpf(shoulder.x, hem.x, 0.55), lerpf(top, hem.y, 0.62))
		canvas.draw_line(joint, hand, ink, 6.4, true)
		canvas.draw_circle(hand + Vector2(0, 1.6), 2.3, skin.darkened(0.12))
		canvas.draw_line(joint, hand, coat.lightened(0.07) if side < 0.0 else coat.darkened(0.12), 4.4, true)


static func outline(canvas: CanvasItem, points: PackedVector2Array, tint: Color, width: float) -> void:
	var closed: PackedVector2Array = points.duplicate()
	closed.append(points[0])
	canvas.draw_polyline(closed, tint, width, true)


## A head with ears, eyes that blink now and then, warm cheeks and a small mouth.
static func face(canvas: CanvasItem, at: Vector2, radius: float, clock: float, glance: float = 0.0, skin: Color = SKIN) -> void:
	var ink := Color("51453f") if skin.get_luminance() > 0.45 else Color("2a1f1c")
	for side in [-1.0, 1.0]:
		canvas.draw_circle(at + Vector2(side * radius * 0.96, radius * 0.1), radius * 0.2, skin.darkened(0.14))
	canvas.draw_circle(at, radius, skin)
	canvas.draw_arc(at, radius - radius * 0.1, -PI * 0.28, PI * 0.5, 14, Color(skin.darkened(0.3), 0.35), radius * 0.2, true)
	canvas.draw_arc(at, radius, 0, TAU, 28, Color(skin.darkened(0.55), 0.75), 1.1, true)
	var eye: float = radius * 0.36
	for side in [-1.0, 1.0]:
		var pupil: Vector2 = at + Vector2(side * eye + glance, 0)
		if fmod(clock, 5.3) < 0.16:
			canvas.draw_line(pupil + Vector2(-radius * 0.14, 0), pupil + Vector2(radius * 0.14, 0), ink, 1.1, true)
		else:
			canvas.draw_circle(pupil, radius * 0.145, ink)
			canvas.draw_circle(pupil + Vector2(-0.4, -0.5), radius * 0.05, Color(1, 1, 1, 0.8))
		canvas.draw_circle(at + Vector2(side * radius * 0.6, radius * 0.32), radius * 0.17, Color(0.9, 0.42, 0.36, 0.28))
	canvas.draw_arc(at + Vector2(glance * 0.5, radius * 0.3), radius * 0.24, 0.35, PI - 0.35, 8, Color(ink, 0.75), 1.0, true)


## Hair behind the head: long, a bun or curls; styles past those are short.
static func hair_behind(canvas: CanvasItem, at: Vector2, radius: float, style: int, tint: Color) -> void:
	match style:
		1:
			canvas.draw_circle(at + Vector2(0, -0.5), radius + 2.0, tint.darkened(0.12))
			canvas.draw_colored_polygon(PackedVector2Array([at + Vector2(-radius - 2, -1), at + Vector2(radius + 2, -1), at + Vector2(radius + 1, radius + 3), at + Vector2(-radius - 1, radius + 3)]), tint.darkened(0.12))
		2:
			canvas.draw_circle(at + Vector2(0, -radius - 3), radius * 0.45, tint)
		3:
			for index in range(7):
				canvas.draw_circle(at + Vector2.from_angle(PI + index * PI / 6.0) * radius, radius * 0.38, tint)


## The cap of hair over the brow, with a lit streak; style 4 adds a beard.
static func hair_front(canvas: CanvasItem, at: Vector2, radius: float, style: int, tint: Color) -> void:
	canvas.draw_arc(at + Vector2(0, -2), radius, PI * 0.98, TAU + PI * 0.02, 18, tint, radius * 0.48, true)
	canvas.draw_arc(at + Vector2(0, -2.4), radius + 0.4, PI * 1.12, PI * 1.45, 8, Color(tint.lightened(0.35), 0.7), 1.3, true)
	if style == 4:
		canvas.draw_arc(at + Vector2(0, 0.5), radius * 0.8, 0.45, PI - 0.45, 12, tint, radius * 0.34, true)


static func shadow(canvas: CanvasItem, half: float) -> void:
	Painted.shadow(canvas, Vector2(half * 0.18, 0), Vector2(half, half * 0.4), SHADOW)
