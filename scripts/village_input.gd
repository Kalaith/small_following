extends "res://addons/hatchery/input/pointer_tap.gd"
## Tap-to-walk on the village: only a press that began on unobscured village
## ground can become a walk tap. The gesture itself (slop, second fingers,
## drags, emulated mouse) is the shared toolkit's pointer tap.
## A second tap this soon and this near the first dashes there.
const DOUBLE_TAP_SECONDS: float = 0.35
const DOUBLE_TAP_PIXELS: float = 60.0

var game: Node2D
var _last_tap_at: Vector2 = Vector2.INF
var _last_tap_msec: int = 0


func _ready() -> void:
	game = get_parent()
	available = func(at: Vector2) -> bool: return game.village_tap_available(at)
	tapped.connect(_on_tapped)


func _on_tapped(screen: Vector2, world: Vector2) -> void:
	game.player.set_walk_target(world)
	var now: int = Time.get_ticks_msec()
	if now - _last_tap_msec <= DOUBLE_TAP_SECONDS * 1000.0 and screen.distance_to(_last_tap_at) <= DOUBLE_TAP_PIXELS:
		game.player.dash_to_target()
	_last_tap_at = screen
	_last_tap_msec = now


func _notification(what: int) -> void:
	super(what)
	if what == NOTIFICATION_APPLICATION_FOCUS_OUT and is_instance_valid(game):
		game.player.clear_walk_target()


func cancel_gesture() -> void:
	cancel()


func _input(event: InputEvent) -> void:
	# A system-cancelled touch also abandons the walk it may have started.
	if event is InputEventScreenTouch and not event.pressed and event.canceled and is_instance_valid(game):
		game.player.clear_walk_target()
	super(event)
