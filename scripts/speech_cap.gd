extends RefCounted
## The one speech cap every gathering and boss obeys. The rhythm never passes
## `round.max_phrases_per_second`; speech beyond it still counts, because each
## phrase spoken carries the conviction of the faster phrases it stands for.
## So no talking rank is ever wasted on any map.

const Balance = preload("res://addons/hatchery/core/balance.gd")


## The shortest gap between phrases anyone may speak.
static func min_interval() -> float:
	return 1.0 / Balance.number("round.max_phrases_per_second")


## The interval actually spoken for a requested one.
static func interval(requested: float) -> float:
	return maxf(min_interval(), requested)


## How many requested phrases each spoken phrase stands for (1 at or under the cap).
static func weight(requested: float) -> float:
	if requested <= 0.0:
		return 1.0
	return maxf(1.0, min_interval() / requested)


## A ritual preview note once a talking rank passes the cap: the rank still counts.
static func preview_note(now: float, step: float) -> String:
	var cap: float = Balance.number("round.max_phrases_per_second")
	if now + step <= cap:
		return ""
	return "\n(over %d a second, each phrase grows heavier)" % roundi(cap)
