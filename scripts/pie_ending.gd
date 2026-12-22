extends Control
## The scene before the true ending, once every leader stood beside the cultist:
## supper in the abbey, and Gerald brings a pie. He turns out to be a demon and
## has a slice; everyone stares; then everyone has a slice. Game over.
## The whole scene is a function of `time`, so any moment of it can be shown.
## Its beats, in seconds, are balance data "abbey.pie".

signal finished
## The music sags while everyone stares, and picks up again with the pie.
signal music_pitch_changed(pitch: float)

const Balance = preload("res://addons/hatchery/core/balance.gd")
const Fonts = preload("res://scripts/fonts.gd")
const DonationPopup = preload("res://scripts/donation_popup.gd")
const Art = preload("res://scripts/pie_art.gd")
const Props = preload("res://scripts/pie_props.gd")
const Guest = preload("res://scripts/pie_guest.gd")
const Gerald = preload("res://scripts/pie_gerald.gd")
const Leader = preload("res://scripts/leader.gd")
const Pope = preload("res://scripts/pope.gd")
const Player = preload("res://scripts/player.gd")
const Helper = preload("res://scripts/helper.gd")
const Listener = preload("res://scripts/listener.gd")

const STAGE := Vector2(1920, 1080)
const SEAT_Y: float = 800.0
const GERALD_X: float = 960.0
## Everyone at the table, left to right around Gerald's empty place.
const SEATS: Dictionary[String, float] = {
	"teal": 62, "amber": 168, "ringmaster": 290, "guildmaster": 446, "priest": 602, "cultist": 772,
	"pope": 1150, "king": 1322, "rector": 1488, "moss": 1632, "white": 1738, "purple": 1844,
}
## Followers from every map, along the back wall: role, kind of person, coat.
const CROWD: Array = [
	["Baker", "", "b99b55"], ["", "ordinary", "c07a62"], ["Porter", "", "5f8f8c"], ["", "guild", "8a6a4a"], ["Clown", "fairgoer", "7a86b0"],
	["", "student", "c2ab74"], ["Maid", "servant", "7a5a8a"], ["", "noble", "8a3b56"], ["Monk", "brother", "7d6a52"], ["", "pilgrim", "a8905c"],
]
const PIE_ON_TABLE := Vector2(960, 812)
const PIE_SCALE: float = 3.4
const DEMON_SCALE: float = 8.0
const FLIGHT_SECONDS: float = 0.55
const BITE_SECONDS: float = 0.8
const LAST_BITE: int = 2

var time: float = 0.0
var beats: Dictionary = {}
var guests: Array[Guest] = []
var gerald: Gerald
var _stage := Node2D.new()
var _back := Node2D.new()
var _front := Node2D.new()
var _hall: Props.Hall
var _table: Props.Table
var _pie: Props.Pie
## Slices on their way from the pie, and the smoke as Gerald turns.
var _effects := Node2D.new()
var _title: Label
var _button: Button
var _pitch: float = 1.0


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	clip_contents = true
	# Settings pause the tree, and the scene waits with it.
	process_mode = Node.PROCESS_MODE_PAUSABLE
	beats = Balance.dict("abbey.pie")
	add_child(_stage)
	for layer in [_back, _front]:
		_stage.add_child(layer)
	_hall = Props.Hall.new()
	_back.add_child(_hall)
	for index in range(CROWD.size()):
		_add_follower(index)
	gerald = Gerald.new()
	_front.add_child(gerald)
	for id in SEATS:
		_add_guest(id)
	_table = Props.Table.new()
	_table.places.assign(SEATS.values())
	_front.add_child(_table)
	_pie = Props.Pie.new()
	_front.add_child(_pie)
	_front.add_child(_effects)
	_effects.draw.connect(_draw_effects)
	_plan_servings()
	_build_overlay()
	resized.connect(_fit)
	visibility_changed.connect(_on_visibility_changed)
	_fit()
	show_moment(0.0)


func play() -> void:
	show()
	_button.text = "Skip"
	show_moment(0.0)


func focus_button() -> void:
	_button.grab_focus()


func _process(delta: float) -> void:
	if is_visible_in_tree():
		show_moment(time + delta)


## The scene as it stands `at` seconds in.
func show_moment(at: float) -> void:
	time = at
	var turned: float = smoothstep(float(beats.turn), float(beats.turned), time)
	var relief: float = smoothstep(float(beats.share), float(beats.share) + 2.0, time)
	_place_gerald(turned)
	_light(turned * (1.0 - relief))
	var served: float = clampf((time - float(beats.slice)) / 0.3, 0.0, 1.0)
	for guest in guests:
		_place_guest(guest)
		served += clampf((time - guest.served_at) / 0.2, 0.0, 1.0)
	_pie.gone = served / (guests.size() + 1)
	_hall.door_open = smoothstep(float(beats.door) - 0.6, float(beats.door), time)
	_hall.time = time
	_table.time = time
	for piece in [_hall, _table, _pie, gerald, _effects]:
		piece.queue_redraw()
	_title.modulate.a = smoothstep(float(beats.game_over), float(beats.game_over) + 1.0, time)
	if time >= float(beats.game_over):
		_button.text = "Continue"


## In through the door with the pie, down to the table, and then the turn.
func _place_gerald(turned: float) -> void:
	var walked: float = smoothstep(float(beats.door), float(beats.arrive), time)
	var size: float = lerpf(lerpf(2.4, 4.0, walked), DEMON_SCALE, turned)
	var shake: float = 0.0
	if turned > 0.0 and turned < 1.0 and not DonationPopup.reduce_motion:
		shake = sin(time * 60.0) * 5.0 * sin(turned * PI)
	gerald.visible = time >= float(beats.door) - 0.4
	gerald.position = Vector2(GERALD_X + shake, lerpf(556.0, SEAT_Y, walked))
	gerald.scale = Vector2.ONE * size
	gerald.time = time
	gerald.demon = turned
	gerald.walking = walked > 0.0 and walked < 1.0
	gerald.carrying = time < float(beats.set_down)
	gerald.beaming = time >= float(beats.share)
	var eating: float = time - float(beats.slice)
	gerald.lift = smoothstep(0.3, 1.1, eating)
	gerald.bites = -1 if eating < 0.0 else clampi(int((eating - 1.1) / 1.1) + (1 if eating > 1.1 else 0), 0, LAST_BITE)
	_pie.visible = gerald.visible
	var landed: float = smoothstep(float(beats.arrive), float(beats.set_down), time)
	_pie.position = (gerald.position + Vector2(0, -12) * gerald.scale).lerp(PIE_ON_TABLE, landed)
	_pie.scale = Vector2.ONE * lerpf(size * 0.42, PIE_SCALE, landed)


## Candlelight, then a red gloom while he turns, then warmer than before.
func _light(gloom: float) -> void:
	_back.modulate = Color.WHITE.lerp(Color(0.55, 0.2, 0.3), gloom)
	var glow: Color = Color.WHITE.lerp(Color(1.0, 0.72, 0.72), gloom)
	for piece in _front.get_children():
		if piece != gerald and piece != _effects:
			piece.modulate = glow
	var pitch: float = lerpf(1.0, float(beats.music_pitch), gloom)
	if is_visible_in_tree() and not is_equal_approx(pitch, _pitch):
		_pitch = pitch
		music_pitch_changed.emit(pitch)


func _place_guest(guest: Guest) -> void:
	# Eyes go wide nearest Gerald first, a little past wide and back.
	var since: float = time - float(beats.gasp) - absf(guest.position.x - GERALD_X) / 1600.0
	guest.shock = 0.0 if since <= 0.0 else minf(1.0, since / 0.18) * (1.0 + 0.25 * exp(-since * 4.0))
	var eating: float = time - guest.served_at - FLIGHT_SECONDS
	guest.joy = clampf(eating / 0.2, 0.0, 1.0)
	guest.bites = -1 if eating < 0.0 else clampi(int(eating / BITE_SECONDS), 0, LAST_BITE)
	guest.chew = maxf(0.0, eating)
	if guest.figure is Pope:
		guest.figure.advance(get_process_delta_time(), false, 1.0, 0.0)
	guest.refresh()


func _draw_effects() -> void:
	for guest in guests:
		var flown: float = (time - guest.served_at) / FLIGHT_SECONDS
		if flown <= 0.0 or flown >= 1.0:
			continue
		var from: Vector2 = PIE_ON_TABLE + Vector2(0, -20)
		var at: Vector2 = from.lerp(guest.hand(), flown) + Vector2(0, -150.0 * sin(flown * PI))
		Art.draw_slice(_effects, at, guest.head_size * guest.scale.x * Guest.SLICE, 0)
	var smoke: float = (time - float(beats.turn)) / (float(beats.turned) - float(beats.turn))
	if smoke <= 0.0 or smoke >= 1.4:
		return
	for puff in range(16):
		var angle: float = puff * TAU / 16.0
		var out := Vector2(cos(angle) * 1.25, sin(angle) * 0.75) * (40.0 + 220.0 * smoke + 24.0 * (puff % 3))
		_effects.draw_circle(Vector2(GERALD_X, 650 - 60.0 * smoke) + out, 34.0 + 30.0 * smoke, Color(0.25, 0.1, 0.2, 0.5 * clampf(1.4 - smoke, 0.0, 1.0)))


## The cultist is first to reach for a slice, then whoever sits nearest.
func _plan_servings() -> void:
	var order: Array[Guest] = guests.duplicate()
	order.sort_custom(func(a: Guest, b: Guest) -> bool: return _reluctance(a) < _reluctance(b))
	for index in range(order.size()):
		# A pause after the cultist's first bite, before anyone else dares.
		order[index].served_at = float(beats.share) + (0.0 if index == 0 else float(beats.first_pause) + index * float(beats.share_gap))


func _reluctance(guest: Guest) -> float:
	if guest.figure is Player:
		return 0.0
	return absf(guest.position.x - GERALD_X) + (STAGE.x if guest.get_parent() == _back else 0.0)


func _add_guest(id: String) -> void:
	var guest := Guest.new()
	var figure: Node2D
	var size: float = 3.5
	match id:
		"cultist":
			figure = Player.new()
			figure.show_aura = false
			guest.head = Vector2(0, -41)
			guest.hooded = true
		"pope":
			figure = Pope.new()
			figure.defeated = true
			figure.at_table = true
			guest.head = Vector2(0, -46)
		"teal", "amber", "moss", "white", "purple":
			figure = Helper.new()
			figure.show_caption = false
			figure.wear(id)
			guest.head = Vector2(0, -28)
			guest.head_size = 7.0
			guest.hooded = true
			size = 4.4
		_:
			figure = Leader.Figure.new()
			figure.id = id
	guest.gaze = signf(GERALD_X - SEATS[id])
	_front.add_child(guest)
	guest.seat(figure, Vector2(SEATS[id], SEAT_Y), size)
	# Entering the tree switches this on; the cultist stays seated.
	figure.set_physics_process(false)
	guests.append(guest)


func _add_follower(index: int) -> void:
	var guest := Guest.new()
	var person := Listener.new()
	person.role = CROWD[index][0]
	person.profile_type = CROWD[index][1]
	person.coat = Color(String(CROWD[index][2]))
	person.phase = index * 1.7
	guest.head = Vector2(0, -29)
	guest.head_size = 9.0
	var half: int = CROWD.size() / 2
	var x: float = 125.0 + index * 105.0 if index < half else STAGE.x - 125.0 - (index - half) * 105.0
	guest.gaze = signf(GERALD_X - x)
	_back.add_child(guest)
	guest.seat(person, Vector2(x, 575), 2.9)
	guests.append(guest)


func _build_overlay() -> void:
	_title = Label.new()
	_title.text = "GAME OVER"
	Fonts.use_display(_title)
	_title.add_theme_font_size_override("font_size", 150)
	_title.add_theme_color_override("font_color", Color("ffe9b8"))
	_title.add_theme_color_override("font_outline_color", Color("1c1226"))
	_title.add_theme_constant_override("outline_size", 36)
	_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_title.position = Vector2(0, 80)
	_title.size = Vector2(STAGE.x, 200)
	_title.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_stage.add_child(_title)
	_button = Button.new()
	_button.custom_minimum_size = Vector2(170, 50)
	_button.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_RIGHT, Control.PRESET_MODE_MINSIZE, 24)
	_button.grow_horizontal = Control.GROW_DIRECTION_BEGIN
	_button.grow_vertical = Control.GROW_DIRECTION_BEGIN
	_button.add_theme_font_size_override("font_size", 19)
	_button.pressed.connect(_finish)
	add_child(_button)
	# Keys and pads never wander to the page behind the scene.
	for side in [SIDE_LEFT, SIDE_TOP, SIDE_RIGHT, SIDE_BOTTOM]:
		_button.set_focus_neighbor(side, ^".")
	_button.focus_next = ^"."
	_button.focus_previous = ^"."


func _finish() -> void:
	hide()
	finished.emit()


## Hidden by any road (its button, the title screen), the music is itself again.
func _on_visibility_changed() -> void:
	if not is_visible_in_tree() and not is_equal_approx(_pitch, 1.0):
		_pitch = 1.0
		music_pitch_changed.emit(1.0)


## The whole stage stays in view, centred; the hall bleeds past its edges.
func _fit() -> void:
	var fit: float = minf(size.x / STAGE.x, size.y / STAGE.y)
	_stage.scale = Vector2.ONE * fit
	_stage.position = (size - STAGE * fit) * 0.5
