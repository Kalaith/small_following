extends Node2D
## Gerald: an ordinary Bramblewick neighbour in a brown coat, who brings a pie.
## `demon` turns him from that (0) into what he also is (1). He keeps the haircut.
const Art = preload("res://scripts/pie_art.gd")

const Painted = preload("res://scripts/painted.gd")
const FigureArt = preload("res://scripts/figure_art.gd")

const COAT := Color("9c695a")
const SKIN := Color("eac49a")
const HELL := Color("c22f2c")
const HAIR := Color("75604a")

var demon: float = 0.0
var time: float = 0.0
## Feet move while he walks in.
var walking: bool = false
## Both hands hold the pie out in front.
var carrying: bool = false
## -1 without a slice, else the bites taken from it.
var bites: int = -1
## 0 to 1: the slice's way from his side up to his mouth.
var lift: float = 0.0
## He looks up at everyone and beams.
var beaming: bool = false


func _init() -> void:
	material = Painted.figure()


func _draw() -> void:
	FigureArt.shadow(self, 13)
	var skin: Color = SKIN.lerp(HELL, demon)
	var bob: float = sin(time * 1.8) * 0.65
	if demon > 0.05:
		_draw_wings(bob)
		_draw_tail()
	var stride: float = sin(time * 11.0) * 2.0 if walking else 0.0
	draw_line(Vector2(-4, -9), Vector2(-5, minf(0.0, stride)), Color("625648"), 4)
	draw_line(Vector2(4, -9), Vector2(5, minf(0.0, -stride)), Color("625648"), 4)
	# The coat splits over a red chest as he outgrows it.
	draw_colored_polygon(PackedVector2Array([Vector2(-9 - demon * 2.0, -23 + bob), Vector2(8 + demon * 3.0, -23 + bob), Vector2(12, -6), Vector2(-11, -6)]), COAT)
	if demon > 0.05:
		draw_colored_polygon(PackedVector2Array([Vector2(-5.5 * demon, -23 + bob), Vector2(5.5 * demon, -23 + bob), Vector2(0, -7)]), skin.darkened(0.12))
	for fold in [-7.5, 7.5]:
		draw_line(Vector2(fold * 0.8, -20 + bob), Vector2(fold, -7), COAT.darkened(0.22), 1.0, true)
	if demon < 0.05:
		draw_line(Vector2(0, -20 + bob), Vector2(0, -7), COAT.darkened(0.3), 0.9, true)
		for button in [-17, -13, -9.5]:
			draw_circle(Vector2(1.6, button + bob * 0.5), 0.8, Color("e0c890"))
		draw_line(Vector2(-4, -20.5 + bob), Vector2(4, -20.5 + bob), Color("e8dcc0"), 2.0, true)
	for side in [-1.0, 1.0]:
		if demon < 0.05:
			draw_circle(Vector2(side * 9, -28 + bob), 2.0, skin.darkened(0.08))
		else:
			draw_colored_polygon(PackedVector2Array([Vector2(side * 8, -31 + bob), Vector2(side * (9 + 6 * demon), -33 + bob), Vector2(side * 8, -26 + bob)]), skin.darkened(0.14))
	draw_circle(Vector2(0, -29 + bob), 9.4, skin.darkened(0.35))
	draw_circle(Vector2(0, -29 + bob), 9, skin)
	draw_circle(Vector2(-1.6, -30.4 + bob), 6.4, Color(1, 1, 1, 0.07))
	for side in [-1.0, 1.0]:
		draw_circle(Vector2(side * 5.4, -26 + bob), 1.7, Color(0.9, 0.35, 0.3, 0.28 * (1.0 - demon)))
	if demon > 0.05:
		_draw_horns(bob)
	draw_arc(Vector2(0, -31 + bob), 9, PI, TAU, 32, HAIR, 4)
	_draw_face(bob)
	_draw_arms(skin, bob)


func _draw_face(bob: float) -> void:
	var y: float = -29 + bob
	if demon < 0.3:
		for x in [-3, 3]:
			draw_circle(Vector2(x, y), 1.1, Color("4e4944"))
		if not walking and not carrying:
			draw_arc(Vector2(0, y + 2), 3, 0.4, PI - 0.4, 8, Color("8a5a46"), 0.8, true)
		return
	for side in [-1.0, 1.0]:
		var eye := Vector2(side * 3.4, y - 0.4)
		if beaming:
			draw_arc(eye + Vector2(0, 0.6), 1.8, PI, TAU, 12, Color("ffe066"), 1.0)
			continue
		draw_circle(eye, 3.4 * demon, Color(1.0, 0.8, 0.2, 0.25))
		draw_circle(eye, 2.1 * demon, Color("ffe066"))
		draw_line(eye + Vector2(0, -1.4), eye + Vector2(0, 1.4), Color("3a0d12"), 0.8)
		draw_line(eye + Vector2(-side * 2.2, -1.6), eye + Vector2(side * 2.4, -3.4), Color("6e1518"), 1.1)
	var chewing: float = absf(sin(time * 7.0)) * 0.9 if bites > 0 else 0.6
	draw_colored_polygon(Art.ellipse_arc(Vector2(0, y + 2.4), Vector2(4.6, 2.2 + chewing), 0.0, PI), Color("3a0d12"))
	for x in [-3.0, 3.0]:
		draw_colored_polygon(PackedVector2Array([Vector2(x - 0.9, y + 2.4), Vector2(x + 0.9, y + 2.4), Vector2(x, y + 4.4)]), Color("fff6e0"))


func _draw_arms(skin: Color, bob: float) -> void:
	if carrying:
		for side in [-1.0, 1.0]:
			draw_line(Vector2(side * 8, -20 + bob), Vector2(side * 10, -13), COAT, 3.5)
			draw_circle(Vector2(side * 10, -12), 2, skin)
	if bites < 0:
		return
	var hand: Vector2 = Vector2(11, -11).lerp(Vector2(9.5, -21.5 + bob), lift)
	draw_line(Vector2(9, -20 + bob), Vector2(14, -14), skin.darkened(0.12), 3.2)
	draw_line(Vector2(14, -14), hand, skin.darkened(0.12), 3.0)
	Art.draw_slice(self, hand + Vector2(-2.0, -3.0), 7.5, bites)
	draw_circle(hand, 2.0, skin)
	for claw in range(3):
		draw_line(hand + Vector2(-1.2 + claw * 1.2, -1), hand + Vector2(-1.6 + claw * 1.2, -2.6), Color("2a1418"), 0.7)


func _draw_horns(bob: float) -> void:
	for side in [-1.0, 1.0]:
		var root := Vector2(side * 6.0, -37 + bob)
		draw_colored_polygon(PackedVector2Array([
			root + Vector2(-side * 2.2, 0), root + Vector2(side * 3.6, -4.0) * demon,
			root + Vector2(side * 2.6, -12.0) * demon, root + Vector2(side * 6.4, -4.5) * demon, root + Vector2(side * 2.0, 2.2),
		]), Color("3a2024"))


func _draw_wings(bob: float) -> void:
	var beat: float = sin(time * 2.6) * 1.6
	for side in [-1.0, 1.0]:
		var spread := Vector2(side * demon, 1.0)
		var root := Vector2(0, -19 + bob)
		var points := PackedVector2Array([root])
		for corner in [Vector2(16, -17 - beat), Vector2(37, -13 - beat), Vector2(33, 1), Vector2(26, -3), Vector2(21, 5), Vector2(15, 0), Vector2(9, 6)]:
			points.append(root + corner * spread)
		var tints := PackedColorArray([Color("3d0a16")])
		for corner in range(points.size() - 1):
			tints.append(Color("b03038") if corner in [0, 1] else Color("6a1420"))
		draw_polygon(points, tints)
		for tip in [Vector2(37, -13 - beat), Vector2(33, 1), Vector2(21, 5)]:
			draw_line(root + Vector2(16, -17 - beat) * spread, root + tip * spread, Color("4d1018"), 0.9)


func _draw_tail() -> void:
	var points := PackedVector2Array()
	for step in range(13):
		var along: float = step / 12.0
		points.append(Vector2(-6.0 - along * 20.0 * demon, -8.0 - sin(along * 4.2 + time * 2.0) * 5.0 - along * 6.0))
	draw_polyline(points, HELL.darkened(0.2), 1.8)
	var tip: Vector2 = points[12]
	draw_colored_polygon(PackedVector2Array([tip + Vector2(1, -3), tip + Vector2(-5, 0), tip + Vector2(1, 3)]), HELL.darkened(0.2))
