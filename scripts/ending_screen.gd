extends Control
## The campaign's ending, shown once the Pope has heard the cultist; which one
## depends on the leaders who stood by. With all of them, Gerald brings a pie
## first (pie_ending.gd). A quiet
## full-screen page over the ritual screen; the player walks on from it.

signal closed

const AbbeyRules = preload("res://scripts/abbey_rules.gd")
const Fonts = preload("res://scripts/fonts.gd")
const PieEnding = preload("res://scripts/pie_ending.gd")
const INK := Color("110d1c")
const LILAC := Color("d7b9ff")
const WHITE := Color("f1e5ff")
const MUTED := Color("aa96bb")
const GOLD := Color("dbb879")

var pie: PieEnding
var _heading: Label
var _kicker: Label
## Holds the ending's paragraphs, rebuilt each time it opens.
var _story: VBoxContainer
var _stats_label: Label
var _button: Button


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	var backdrop := ColorRect.new()
	backdrop.color = INK
	backdrop.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	backdrop.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(backdrop)
	var column := VBoxContainer.new()
	column.add_theme_constant_override("separation", 18)
	column.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	column.custom_minimum_size = Vector2(760, 0)
	column.grow_horizontal = Control.GROW_DIRECTION_BOTH
	column.grow_vertical = Control.GROW_DIRECTION_BOTH
	add_child(column)
	_heading = _label("", 40, WHITE, HORIZONTAL_ALIGNMENT_CENTER)
	Fonts.use_display(_heading)
	column.add_child(_heading)
	_kicker = _label("", 15, GOLD, HORIZONTAL_ALIGNMENT_CENTER)
	column.add_child(_kicker)
	_story = VBoxContainer.new()
	_story.add_theme_constant_override("separation", 18)
	column.add_child(_story)
	_stats_label = _label("", 16, MUTED, HORIZONTAL_ALIGNMENT_CENTER)
	column.add_child(_stats_label)
	_button = Button.new()
	_button.text = "Walk on in the abbey"
	_button.custom_minimum_size = Vector2(280, 54)
	_button.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	_button.add_theme_font_size_override("font_size", 19)
	_button.pressed.connect(close)
	column.add_child(_button)
	pie = PieEnding.new()
	add_child(pie)
	pie.hide()
	pie.finished.connect(focus_button)


## `ending` is AbbeyRules.ending; `rounds` and `followers` are the whole campaign's.
func open(ending: Dictionary, rounds: int, followers: int, donations: int) -> void:
	_heading.text = ending.title
	_kicker.text = "%s   ·   %d OF %d LEADERS BESIDE YOU" % ["THE TRUE ENDING" if ending.complete else "AN ENDING", ending.stood, AbbeyRules.leader_count()]
	for old in _story.get_children():
		_story.remove_child(old)
		old.queue_free()
	for paragraph in ending.lines:
		var line: Label = _label(paragraph, 20, LILAC, HORIZONTAL_ALIGNMENT_CENTER)
		line.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		_story.add_child(line)
	_stats_label.text = "%d rounds   ·   %d followers   ·   %d donations" % [rounds, followers, donations]
	show()
	if ending.complete:
		pie.play()
	else:
		pie.hide()
	focus_button()


## The only control here, so it takes focus back when settings close over it.
func focus_button() -> void:
	if pie.visible:
		pie.focus_button()
		return
	_button.grab_focus()


func close() -> void:
	hide()
	closed.emit()


func _label(value: String, font_size: int, color: Color, align: HorizontalAlignment) -> Label:
	var label := Label.new()
	label.text = value
	label.horizontal_alignment = align
	label.add_theme_font_size_override("font_size", font_size)
	label.add_theme_color_override("font_color", color)
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return label
