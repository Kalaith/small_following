extends Node2D
## Bellmarket is authored from actual ground, Y-sorted props and mixed listeners.
## Artwork is original procedural geometry, reusing the village's prop language.

const Village = preload("res://scripts/village.gd")
const Fonts = preload("res://scripts/fonts.gd")
const Painted = preload("res://scripts/painted.gd")
const Masonry = preload("res://scripts/masonry.gd")
const Sketch = preload("res://scripts/sketch.gd")
const Ground = preload("res://scripts/ground_detail.gd")
## Room round a prop's art for its soft shadow, eaves and finials.
const MARGIN: float = 48.0
const WORLD_SIZE := Vector2(1560, 1100)
const AREA_ID: String = "bellmarket"


# Every position is a feet origin. The square's center and district approaches
# stay open; the reused props add real layer-2 collision at their bases.
const PROP_LAYOUT = [
	{"kind": "house", "at": Vector2(260, 340), "variant": 1},
	{"kind": "house", "at": Vector2(705, 260), "variant": 2},
	{"kind": "house", "at": Vector2(1270, 260), "variant": 2},
	{"kind": "house", "at": Vector2(1290, 930), "variant": 0},
	{"kind": "house", "at": Vector2(270, 960), "variant": 0},
	{"kind": "market", "at": Vector2(340, 630)},
	{"kind": "market", "at": Vector2(535, 875)},
	{"kind": "market", "at": Vector2(1265, 595)},
	{"kind": "market", "at": Vector2(925, 285)},
	{"kind": "bench", "at": Vector2(1150, 865)},
	{"kind": "tree", "at": Vector2(125, 580), "variant": 1},
	{"kind": "tree", "at": Vector2(1400, 480), "variant": 1},
	{"kind": "tree", "at": Vector2(360, 160), "variant": 0},
	{"kind": "tree", "at": Vector2(1040, 1010), "variant": 0},
	{"kind": "flowers", "at": Vector2(1260, 330), "variant": 1},
	{"kind": "flowers", "at": Vector2(1380, 890), "variant": 0},
]

var _props_built: bool = false
## This one is the twin drawing the picture; see sketch.gd.
var sketching: bool = false
var _page: SubViewport


func _ready() -> void:
	if sketching:
		material = Painted.ground()
	else:
		_page = Sketch.of(self, Rect2(Vector2.ZERO, WORLD_SIZE))


func build_props(actors: Node2D) -> void:
	if _props_built:
		return
	_props_built = true
	for entry in PROP_LAYOUT:
		var prop = Village.VillageProp.new()
		prop.kind = String(entry["kind"])
		prop.variant = int(entry.get("variant", 0))
		prop.position = entry["at"]
		prop.name = "Market_%s_%d" % [prop.kind.capitalize(), actors.get_child_count()]
		actors.add_child(prop)
		prop.add_footprint()
	var bell := MarketBell.new()
	bell.position = Vector2(780, 825)
	actors.add_child(bell)
	bell.add_footprint()
	for entry in [{"at": Vector2(360, 390), "text": "GUILD ROW", "tint": Color("577e85")}, {"at": Vector2(1220, 440), "text": "PATRON STEPS", "tint": Color("8b6b95")}, {"at": Vector2(380, 790), "text": "BREAD COURT", "tint": Color("aa784d")}]:
		var signpost := DistrictSign.new()
		signpost.position = entry["at"]
		signpost.caption = entry["text"]
		signpost.tint = entry["tint"]
		actors.add_child(signpost)


func _draw() -> void:
	if _page != null:
		_page.show_on(self)
		return
	draw_rect(Rect2(Vector2.ZERO, WORLD_SIZE), Color("9fae7c"))
	Ground.meadow(self, Rect2(Vector2.ZERO, WORLD_SIZE), 640, 140, Color("7f9860"), [Color("f3e9bf"), Color("e3a56a"), Color("c9b4e4")], _is_paved)
	# A warm cobbled square, edged promenades and broad streets distinguish
	# Bellmarket from Bramblewick's rounded meadow clearing.
	draw_rect(Rect2(340, 300, 900, 570), Color("b2a58c"))
	draw_rect(Rect2(360, 316, 860, 538), Color("c6b89e"))
	draw_rect(Rect2(382, 334, 816, 502), Color("d1c4ab"))
	for lane in [Rect2(704, 0, 152, 340), Rect2(696, 820, 168, 280), Rect2(0, 508, 385, 120), Rect2(1200, 500, 360, 120)]:
		draw_rect(lane.grow(7), Color("b2a58c"))
		draw_rect(lane, Color("ccbea4"))
		Masonry.paving(self, lane.intersection(Rect2(Vector2.ZERO, WORLD_SIZE)), Color("cbbda2"), Vector2(38, 25), int(lane.position.x) + 141)
	var cobbles := RandomNumberGenerator.new()
	cobbles.seed = 142
	for row in range(18):
		for column in range(24):
			var at := Vector2(394 + column * 34 + (row % 2) * 16, 346 + row * 27)
			if at.x > 1180:
				continue
			var tint: Color = Color("c6b89e").lightened(cobbles.randf_range(-0.09, 0.16))
			draw_style_box(_paver_style(tint.darkened(0.22)), Rect2(at + Vector2(0, 1.6), Vector2(31, 23)))
			draw_style_box(_paver_style(tint), Rect2(at, Vector2(31, 22)))
			draw_line(at + Vector2(5, 2), at + Vector2(24, 2), Color(1, 0.97, 0.88, 0.4), 1.4)
	# A floor compass indicates the three useful directions from the entrance.
	for radius in [49.0, 60.0]:
		draw_arc(Vector2(780, 680), radius, 0, TAU, 64, Color("b3a189"), 2, true)
	for direction in [Vector2.LEFT, Vector2.UP, Vector2.RIGHT]:
		var tip: Vector2 = Vector2(780, 680) + direction * 60.0
		var side: Vector2 = direction.orthogonal() * 9.0
		draw_colored_polygon(PackedVector2Array([tip, tip - direction * 22 + side, tip - direction * 22 - side]), Color("aa9276"))
	# Raised paving is decorative floor only; the player retains free movement.
	for step in range(4):
		draw_rect(Rect2(986, 318 + step * 8, 174, 6), Color("b3a690"))
	_draw_bunting(Vector2(385, 238), Vector2(1115, 216))
	_draw_bunting(Vector2(925, 900), Vector2(1310, 818))
	draw_string(Fonts.DISPLAY, Vector2(673, 1020), "BELLMARKET", HORIZONTAL_ALIGNMENT_LEFT, -1, 26, Color("716951"))


## The square and its streets, where no grass grows.
func _is_paved(at: Vector2) -> bool:
	for area in [Rect2(330, 290, 920, 590), Rect2(690, 0, 180, 1100), Rect2(0, 494, 400, 148), Rect2(1190, 486, 370, 148)]:
		if area.has_point(at):
			return true
	return false


func _paver_style(tint: Color) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = tint
	style.set_corner_radius_all(7)
	return style


func _draw_bunting(start: Vector2, end: Vector2) -> void:
	var previous: Vector2 = start
	for index in range(1, 25):
		var t: float = index / 24.0
		var at: Vector2 = start.lerp(end, t) + Vector2(0, sin(t * PI) * 18.0)
		draw_line(previous, at, Color("6f6350"), 2, true)
		if index % 2 == 0 and index < 24:
			var tint: Color = [Color("a3608f"), Color("e0ad5c"), Color("5f8f96")][(index / 2) % 3]
			draw_colored_polygon(PackedVector2Array([at + Vector2(-9, 0), at + Vector2(9, 0), at + Vector2(0, 19)]), tint)
			draw_colored_polygon(PackedVector2Array([at + Vector2(0, 0), at + Vector2(9, 0), at + Vector2(0, 19)]), Color(0.2, 0.1, 0.2, 0.18))
		previous = at


class DistrictSign extends Node2D:
	var caption: String = ""
	var tint := Color("577e85")

	## This one is the twin drawing the picture; see sketch.gd.
	var sketching: bool = false
	var _page: SubViewport

	func _ready() -> void:
		if sketching:
			Painted.dress(self)
		else:
			_page = Sketch.of(self, visual_rect().grow(MARGIN), ["caption", "tint"])

	## Drawn art around the feet origin, so wanderers never spawn behind the board.
	func visual_rect() -> Rect2:
		return Rect2(-60, -70, 120, 74)

	func _draw() -> void:
		if _page != null:
			_page.show_on(self)
			return
		Painted.shadow(self, Vector2(4, 1), Vector2(16, 6), Color(0.2, 0.18, 0.12, 0.28))
		draw_line(Vector2.ZERO, Vector2(0, -76), Color("4d3d2e"), 8, true)
		draw_line(Vector2(-1, 0), Vector2(-1, -75), Color("93734f"), 4.4, true)
		draw_circle(Vector2(0, -78), 5, Color("d9b45a"))
		var font := ThemeDB.fallback_font
		var width: float = font.get_string_size(caption, HORIZONTAL_ALIGNMENT_LEFT, -1, 12).x + 18
		draw_rect(Rect2(-width * 0.5 - 3, -71, width + 6, 28), Color("4d3d2e"))
		draw_rect(Rect2(-width * 0.5 - 1, -69, width + 2, 24), Color("d9b45a"))
		Painted.fade_rect(self, Rect2(-width * 0.5 + 0.5, -67.5, width - 1, 21), tint.lightened(0.08), tint.darkened(0.12))
		draw_string(font, Vector2(-width * 0.5 + 9, -52), caption, HORIZONTAL_ALIGNMENT_LEFT, -1, 12, Color("fff0cc"))


class MarketBell extends Node2D:
	## This one is the twin drawing the picture; see sketch.gd.
	var sketching: bool = false
	var _page: SubViewport

	func _ready() -> void:
		if sketching:
			Painted.dress(self)
		else:
			_page = Sketch.of(self, visual_rect().grow(MARGIN), [])

	func visual_rect() -> Rect2:
		return Rect2(-44, -120, 88, 132)

	func add_footprint() -> void:
		var body := StaticBody2D.new()
		body.collision_layer = 2
		body.collision_mask = 1
		var collision := CollisionShape2D.new()
		collision.name = "Shape"
		collision.add_to_group("helper_obstacle_shape")
		var shape := RectangleShape2D.new()
		shape.size = Vector2(72, 25)
		collision.shape = shape
		collision.position = Vector2(0, -8)
		body.add_child(collision)
		add_child(body)

	func _draw() -> void:
		if _page != null:
			_page.show_on(self)
			return
		Painted.shadow(self, Vector2(6, 2), Vector2(60, 17), Color(0.2, 0.18, 0.12, 0.28))
		for x in [-30, 30]:
			draw_line(Vector2(x, 0), Vector2(x, -118), Color("4d3d2e"), 12, true)
			draw_line(Vector2(x - 1, 0), Vector2(x - 1, -117), Color("93734f"), 7.4, true)
			draw_line(Vector2(x - 3, -2), Vector2(x - 3, -116), Color("c79f72"), 1.6, true)
			draw_line(Vector2(x, -84), Vector2(x * 0.45, -108), Color("7d5f41"), 5, true)
			draw_rect(Rect2(x - 10, -8, 20, 10), Color("a59a85"))
			draw_rect(Rect2(x - 10, -8, 20, 3), Color("d8cfba"))
		draw_line(Vector2(-42, -110), Vector2(42, -110), Color("4d3d2e"), 12, true)
		draw_line(Vector2(-41, -111), Vector2(41, -111), Color("93734f"), 7.4, true)
		Masonry.tiles(self, Vector2(-50, -114), Vector2(50, -114), Vector2(-4, -138), Vector2(4, -138), Color("8b6b95"), 3, 143)
		draw_line(Vector2(0, -108), Vector2(0, -98), Color("756443"), 4)
		var bronze := PackedVector2Array([Vector2(-9, -98), Vector2(9, -98), Vector2(14, -84), Vector2(17, -70), Vector2(24, -61), Vector2(-24, -61), Vector2(-17, -70), Vector2(-14, -84)])
		draw_colored_polygon(bronze, Color("c0913c"))
		draw_colored_polygon(PackedVector2Array([Vector2(3, -98), Vector2(9, -98), Vector2(14, -84), Vector2(17, -70), Vector2(24, -61), Vector2(8, -61)]), Color(0.35, 0.18, 0.1, 0.3))
		draw_line(Vector2(-8, -94), Vector2(-13, -72), Color("ffe6a6"), 3, true)
		draw_line(Vector2(-16, -74), Vector2(16, -74), Color("8a6428"), 1.6, true)
		draw_line(Vector2(-24, -61), Vector2(24, -61), Color("e8c67a"), 4.4, true)
		draw_circle(Vector2(0, -55), 5.4, Color("7a5a2a"))
		draw_line(Vector2(20, -61), Vector2(21, -24), Color("ead5a7"), 2.4, true)
		draw_circle(Vector2(21, -22), 3.4, Color("c2486a"))
