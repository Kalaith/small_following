extends "res://scripts/pleader.gd"
## A leader of an earlier map, convinced there and come to speak for the cultist:
## walks from the abbey gate to a place beside the Pope's throne. Leaders are not
## counted among the advocates; each one standing opens the Pope's heart further
## (see AbbeyRules.leaders). Like all the abbey's people they carry no text.


func set_out(id: String, from: Vector2, route: PackedVector2Array, walk_speed: float) -> void:
	_speed = walk_speed
	_path = route
	global_position = from
	y_sort_enabled = true
	var figure := Figure.new()
	figure.id = id
	add_child(figure)
	_person = figure
	if _path.is_empty():
		_arrive()


## The leader as they looked at home, in the colours of their own map.
class Figure extends Node2D:
	const Painted = preload("res://scripts/painted.gd")
	const FigureArt = preload("res://scripts/figure_art.gd")
	const COATS: Dictionary = {"priest": Color("e4d3a3"), "guildmaster": Color("a9764a"), "ringmaster": Color("a8323c"), "rector": Color("5a2a6e"), "king": Color("7a2234")}
	const HAIR: Dictionary = {"guildmaster": Color("8c5a34"), "ringmaster": Color("3a3036"), "rector": Color("a9a097"), "king": Color("b98a4a")}
	const GOLD := Color("c9a24f")
	var id: String = ""
	## Set once they stand beside the throne.
	var pleading: bool = false
	var _phase: float = 0.0

	func _init() -> void:
		material = Painted.figure()

	func _process(delta: float) -> void:
		_phase += delta
		queue_redraw()

	## How far they sway as they breathe.
	func breath() -> float:
		return sin(_phase * 2.2) * 1.2

	func _draw() -> void:
		var bob: float = breath()
		var coat: Color = COATS[id]
		FigureArt.shadow(self, 23)
		if pleading:
			draw_arc(Vector2.ZERO, 26, 0, TAU, 32, Color("ffd36b"), 2, true)
		FigureArt.robe(self, Vector2(12, -34), Vector2(19, -2), coat, bob)
		FigureArt.face(self, Vector2(0, -41 + bob), 11, _phase + coat.r * 7.0)
		if id != "priest":
			FigureArt.hair_front(self, Vector2(0, -41 + bob), 11, 0, HAIR[id])
		match id:
			"priest": # Mitre, purple stole and a crozier.
				draw_colored_polygon(PackedVector2Array([Vector2(-13, -48 + bob), Vector2(-11, -64 + bob), Vector2(0, -75 + bob), Vector2(11, -64 + bob), Vector2(13, -48 + bob)]), coat)
				draw_line(Vector2(0, -69 + bob), Vector2(0, -51 + bob), Color("ad853c"), 3)
				for x in [-7, 7]:
					draw_line(Vector2(x, -32 + bob), Vector2(x, -4), Color("895897"), 4)
				draw_line(Vector2(26, 0), Vector2(26, -55), GOLD, 4)
				draw_arc(Vector2(22, -55), 7, PI, TAU + PI * 0.5, 20, Color("dbb656"), 3, true)
			"guildmaster": # Square teal cap, apron and a chain of office.
				draw_rect(Rect2(-13, -56 + bob, 26, 8), Color("466d75"))
				draw_rect(Rect2(-7, -30 + bob, 14, 24), Color("d2c39b"))
				draw_arc(Vector2(0, -32 + bob), 9, 0.1, PI - 0.1, 12, Color("e2b953"), 3, true)
				draw_circle(Vector2(0, -22 + bob), 3.5, Color("e2b953"))
			"ringmaster": # Top hat, gold frogging and a whip.
				draw_line(Vector2(0, -33 + bob), Vector2(0, -6), Color("f2c84b"), 2)
				draw_rect(Rect2(-14, -53 + bob, 28, 4), Color("1f1a22"))
				draw_rect(Rect2(-9, -74 + bob, 18, 22), Color("1f1a22"))
				draw_rect(Rect2(-9, -58 + bob, 18, 4), Color("c0303a"))
				draw_line(Vector2(16, -24), Vector2(32, -50), Color("6b4a2f"), 2)
				draw_arc(Vector2(-4, -36 + bob), 5, 0.2, PI - 0.2, 8, Color("5a3a28"), 2, true)
			"rector": # Ermine collar, velvet cap and the university mace.
				_ermine(-36 + bob)
				draw_rect(Rect2(-10, -66 + bob, 20, 16), coat.darkened(0.25))
				draw_rect(Rect2(-12, -52 + bob, 24, 4), GOLD)
				draw_line(Vector2(24, 2), Vector2(24, -60), GOLD, 4)
				draw_circle(Vector2(24, -62), 6, Color("e0c06a"))
			"king": # Ermine cape, crown and sceptre.
				_ermine(-36 + bob)
				draw_colored_polygon(PackedVector2Array([Vector2(-11, -48 + bob), Vector2(-11, -59 + bob), Vector2(-5, -53 + bob), Vector2(0, -62 + bob), Vector2(5, -53 + bob), Vector2(11, -59 + bob), Vector2(11, -48 + bob)]), Color("e0c06a"))
				draw_line(Vector2(20, 0), Vector2(26, -48), GOLD, 3)
				draw_circle(Vector2(26, -51), 4, Color("e0c06a"))

	func _ermine(y: float) -> void:
		draw_rect(Rect2(-14, y, 28, 6), Color("f4f0e8"))
		for dot in [-9, -3, 3, 9]:
			draw_circle(Vector2(dot, y + 3), 1.0, Color("2a2233"))
