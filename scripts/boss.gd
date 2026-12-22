extends Node2D
## What every boss shares: a conviction to fill phrase by phrase under the one
## speech cap, phrases wasted on opening rebuttals, and a single win. Each boss
## script adds its own habits, artwork and rule for when a phrase is heard.
signal convinced(stage: int)
signal phrase_spoken

const Balance = preload("res://addons/hatchery/core/balance.gd")
const SpeechCap = preload("res://scripts/speech_cap.gd")
const Painted = preload("res://scripts/painted.gd")
const FigureArt = preload("res://scripts/figure_art.gd")
## Floating-point slack when comparing accumulated per-frame time to a fixed interval.
const TIME_EPSILON: float = 0.000001

## Which of the area's bosses this is; areas with only one leave it at 0.
var stage: int = 0
var progress: float = 0.0
var phrase_elapsed: float = 0.0
var rebuttals_left: int = 0
## Won this round, or already won for good.
var defeated: bool = false
## In range and being spoken to.
var listening: bool = false
var _unattended: float = 0.0


func _init() -> void:
	material = Painted.figure()


## The conviction that wins this boss.
func conviction() -> float:
	return 0.0


## The phrases rebutted at the start of each visit.
func rebuttals() -> int:
	return 0


## Speaks for `delta` seconds. Unheard phrases are still spoken but win nothing.
func _hear_phrases(delta: float, interval: float, phrase_conviction: float, heard: bool) -> void:
	# The one speech cap, as everywhere; faster speech makes each phrase heavier.
	var burst: float = SpeechCap.weight(interval)
	interval = SpeechCap.interval(interval)
	phrase_elapsed += delta
	while phrase_elapsed + TIME_EPSILON >= interval and not defeated:
		phrase_elapsed = maxf(0.0, phrase_elapsed - interval)
		phrase_spoken.emit()
		if not heard:
			continue
		if rebuttals_left > 0:
			rebuttals_left -= 1
			continue
		progress = minf(conviction(), progress + maxf(0.0, phrase_conviction) * burst)
		if progress >= conviction():
			_win()


## Left alone long enough, a boss has its rebuttals ready again.
func _left_alone(delta: float) -> void:
	phrase_elapsed = 0.0
	_unattended += delta
	if _unattended >= Balance.number("village.rebuttal_reset_seconds"):
		rebuttals_left = rebuttals()


func _win() -> void:
	defeated = true
	convinced.emit(stage)
