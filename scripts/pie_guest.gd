extends Node2D
## Someone at the table for Gerald's pie (pie_ending.gd): the figure as they look
## on their own map, and a face over it that can be calm, appalled or delighted,
## with a slice of pie once they have one.
const Art = preload("res://scripts/pie_art.gd")
const FigureArt = preload("res://scripts/figure_art.gd")

## A slice's size against the head that eats it.
const SLICE: float = 0.9
const INK := Color("51453f")
const GLOW := Color("ffe4a1")

var figure: Node2D
## The middle of the face in the figure's own space, and half the head's width.
var head := Vector2(0, -41)
var head_size: float = 11.0
## A hood hides the face: only the eyes and the smile glow.
var hooded: bool = false
## Which way Gerald is: -1 left, 1 right.
var gaze: float = 1.0
## When this guest's slice leaves the pie; the director sets it.
var served_at: float = 0.0
## 0 to 1: how wide the eyes have gone.
var shock: float = 0.0
## 0 to 1: how far the shock has turned into a smile.
var joy: float = 0.0
## -1 without a slice, else the bites taken from it.
var bites: int = -1
var chew: float = 0.0
var _face := Node2D.new()
## Their own skin; the leaders and the Pope share the usual one.
var _skin: Color:
	get:
		return figure.skin if figure.get("skin") is Color else FigureArt.SKIN


func seat(person: Node2D, at: Vector2, size: float) -> void:
	figure = person
	add_child(person)
	person.position = Vector2.ZERO
	position = at
	scale = Vector2.ONE * size
	add_child(_face)
	_face.draw.connect(_draw_face)


func refresh() -> void:
	_face.queue_redraw()


## Where a slice is held, in the stage's space.
func hand() -> Vector2:
	return position + (head + Vector2(head_size * 0.5, head_size * 0.95)) * scale


## The figures sway a little as they breathe; the face keeps with them.
func _sway() -> float:
	if figure.has_method("breath"):
		return figure.breath()
	return 0.0


func _draw_face() -> void:
	var at: Vector2 = head + Vector2(0, _sway())
	if joy > 0.5:
		_draw_smile(at)
	elif shock > 0.0:
		_draw_shock(at)
	if bites >= 0:
		var lift: float = maxf(0.0, sin(chew * 5.0)) * head_size * 0.35
		var held: Vector2 = at + Vector2(head_size * 0.5, head_size * 0.95 - lift)
		Art.draw_slice(_face, held, head_size * SLICE, bites)
		_face.draw_circle(held + Vector2(head_size * 0.75, head_size * 0.35), head_size * 0.24, figure.hood if figure.get("hood") is Color else (Color("9670ad") if hooded else _skin))


func _draw_shock(at: Vector2) -> void:
	var reach: float = head_size * 0.47
	var eye: float = lerpf(1.6, head_size * 0.5, shock)
	if not hooded:
		_face.draw_circle(at + Vector2(0, head_size * 0.45), head_size * 0.42, _skin)
	for side in [-1.0, 1.0]:
		var centre: Vector2 = at + Vector2(side * reach, -head_size * 0.1)
		if hooded:
			_face.draw_circle(centre, eye * 1.25, Color(0.99, 0.84, 0.52, 0.2))
			_face.draw_circle(centre, eye, GLOW)
		else:
			_face.draw_circle(centre, eye + 0.7, INK)
			_face.draw_circle(centre, eye, Color.WHITE)
		_face.draw_circle(centre + Vector2(gaze * eye * 0.35, 0), eye * 0.26, Color("2a2030"))
	var mouth := Vector2(head_size * 0.2, head_size * 0.28) * shock
	if mouth.y > 0.3:
		_face.draw_set_transform(at + Vector2(0, head_size * 0.62), 0.0, Vector2(mouth.x / mouth.y, 1.0))
		_face.draw_circle(Vector2.ZERO, mouth.y, GLOW if hooded else Color("6a2a34"))
		_face.draw_set_transform(Vector2.ZERO)


## Eyes shut in delight, pink cheeks and a mouth as wide as the face allows.
func _draw_smile(at: Vector2) -> void:
	var line: Color = GLOW if hooded else INK
	var under: Color = Color("322c40") if hooded else _skin
	_face.draw_circle(at + Vector2(0, head_size * 0.1), head_size * 0.72, under)
	for side in [-1.0, 1.0]:
		_face.draw_arc(at + Vector2(side * head_size * 0.4, 0), head_size * 0.22, PI, TAU, 10, line, head_size * 0.12)
		if not hooded:
			_face.draw_circle(at + Vector2(side * head_size * 0.62, head_size * 0.3), head_size * 0.17, Color(0.93, 0.5, 0.45, 0.55))
	var open: float = 0.5 + absf(sin(chew * 5.0)) * 0.25
	var mouth: PackedVector2Array = Art.ellipse_arc(at + Vector2(0, head_size * 0.25), Vector2(head_size * 0.42, head_size * open), 0.0, PI)
	_face.draw_colored_polygon(mouth, GLOW if hooded else Color("8a2f3c"))
