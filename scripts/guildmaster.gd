extends "res://scripts/boss.gd"
## The Guildmaster of Bellmarket. He makes the rounds of his stalls and does
## business only while he stands at one: when the bell rings he walks on, and at
## each stall he haggles, so the first phrases there win nothing. Left behind,
## he cools. Like the market's own people he hears nobody without introductions.
## Tuning is balance data "market.guildmaster"; main supplies only active-round
## time. He carries no text: the HUD explains him, and a padlock, the haggling
## coins and the ring round him show his state.

const DrawShapes = preload("res://addons/hatchery/draw/shapes.gd")
const Leader = preload("res://scripts/leader.gd")

## Every introduction he asks for has been bought.
var introduced: bool = false
var stop: int = 0
var stay_left: float = 0.0


static func rules() -> Dictionary:
	return Balance.dict("market.guildmaster")


static func stops() -> Array[Vector2]:
	var result: Array[Vector2] = []
	for at in rules().stops:
		result.append(Balance.vec(at))
	return result


func _ready() -> void:
	y_sort_enabled = true
	position = stops()[0]
	stay_left = float(rules().stay_seconds)
	rebuttals_left = rebuttals()
	var figure := Leader.Figure.new()
	figure.id = "guildmaster"
	add_child(figure)


func conviction() -> float:
	return float(rules().conviction)


func rebuttals() -> int:
	return int(rules().rebuttals)


func walking() -> bool:
	return stay_left <= 0.0


## Whether he would do business now: introduced, and standing at a stall.
func hears() -> bool:
	return introduced and not walking()


func advance(delta: float, in_range: bool, speaking: bool, interval: float, phrase_conviction: float) -> void:
	delta = maxf(0.0, delta)
	listening = speaking and not defeated
	if defeated:
		queue_redraw()
		return
	if not in_range:
		progress = maxf(0.0, progress - float(rules().decay) * delta)
	if listening:
		_hear_phrases(delta, interval, phrase_conviction, hears())
	else:
		phrase_elapsed = 0.0
	if not defeated:
		_make_rounds(delta)
	queue_redraw()


## Stand at a stall until the bell, then walk to the next and haggle afresh.
func _make_rounds(delta: float) -> void:
	if not walking():
		stay_left -= delta
		if walking():
			stop = (stop + 1) % rules().stops.size()
		return
	var goal: Vector2 = stops()[stop]
	position = position.move_toward(goal, float(rules().walk_speed) * delta)
	if position.distance_to(goal) < 0.001:
		stay_left = float(rules().stay_seconds)
		rebuttals_left = rebuttals()


func _win() -> void:
	listening = false
	super()


func _draw() -> void:
	if defeated:
		draw_line(Vector2(-4, -70), Vector2(-1, -67), Color("#fbf1b6"), 2)
		draw_line(Vector2(-1, -67), Vector2(5, -74), Color("#fbf1b6"), 2)
		return
	# The next stall on his round, so he can be met there.
	var next: Vector2 = stops()[stop if walking() else (stop + 1) % rules().stops.size()] - position
	draw_arc(next, 24, 0, TAU, 32, Color(0.27, 0.43, 0.46, 0.55), 2, true)
	if not introduced:
		draw_rect(Rect2(-7, -78, 14, 12), Color("#f3ddb0"))
		draw_arc(Vector2(0, -78), 5, PI, TAU, 10, Color("#f3ddb0"), 2, true)
		draw_circle(Vector2(0, -72), 1.6, Color("#514b58"))
	elif not walking():
		# One coin per phrase he will still haggle away.
		for index in range(rebuttals_left):
			draw_circle(Vector2((index - (rebuttals_left - 1) * 0.5) * 12.0, -72), 4.5, Color("#e2b953"))
			draw_arc(Vector2((index - (rebuttals_left - 1) * 0.5) * 12.0, -72), 4.5, 0, TAU, 14, Color("#765923"), 1.2, true)
		# The ring runs down to the next bell.
		draw_arc(Vector2.ZERO, 30, -PI * 0.5, -PI * 0.5 + TAU * stay_left / float(rules().stay_seconds), 40, Color("#ffd36b") if listening else Color("#e9cc8f"), 3, true)
	draw_line(Vector2(-48, 18), Vector2(48, 18), Color("#62634d"), 6)
	draw_line(Vector2(-48, 18), Vector2(-48 + 96 * progress / conviction(), 18), Color("#d6b3ee"), 6)
