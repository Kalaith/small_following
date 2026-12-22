extends Control
## The campaign's ending, shown once the Pope has heard the cultist; which one
## depends on the leaders who stood by. With all of them, Gerald brings a pie
## first (pie_ending.gd). The story is told beside a picture of the hill
## (ending_vista.gd); the player walks on from it.

signal closed

const AbbeyRules = preload("res://scripts/abbey_rules.gd")
const Fonts = preload("res://scripts/fonts.gd")
const PieEnding = preload("res://scripts/pie_ending.gd")
const EndingVista = preload("res://scripts/ending_vista.gd")
const GildedButton = preload("res://scripts/gilded_button.gd")
const INK := Color("110d1c")
const LILAC := Color("d7b9ff")
const WHITE := Color("f1e5ff")
const MUTED := Color("aa96bb")
const GOLD := Color("dbb879")
## The story's column, and its distance from the window's right edge.
const COLUMN: float = 590.0
const MARGIN: float = 64.0
## Endings longer than this are set smaller, so the page never outgrows the window.
const SHORT_STORY: int = 5

var pie: PieEnding
var vista: EndingVista
var _shade := TextureRect.new()
var _column: VBoxContainer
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
	vista = EndingVista.new()
	add_child(vista)
	# Dark behind the words, clearing towards the picture.
	var fade := Gradient.new()
	fade.offsets = PackedFloat32Array([0.0, 0.34, 1.0])
	fade.colors = PackedColorArray([Color(INK, 0.0), Color(INK, 0.86), Color(INK, 0.94)])
	var wash := GradientTexture2D.new()
	wash.gradient = fade
	_shade.texture = wash
	_shade.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_shade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_shade)
	var column := VBoxContainer.new()
	_column = column
	column.add_theme_constant_override("separation", 14)
	column.custom_minimum_size = Vector2(COLUMN, 0)
	column.grow_vertical = Control.GROW_DIRECTION_BOTH
	add_child(column)
	_heading = _label("", 40, WHITE, HORIZONTAL_ALIGNMENT_CENTER)
	Fonts.use_display(_heading)
	column.add_child(_heading)
	_heading.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_kicker = _label("", 15, GOLD, HORIZONTAL_ALIGNMENT_CENTER)
	column.add_child(_kicker)
	var rule := TextureRect.new()
	rule.texture = _rule_texture()
	rule.custom_minimum_size = Vector2(0, 2)
	rule.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	column.add_child(rule)
	_story = VBoxContainer.new()
	column.add_child(_story)
	_stats_label = _label("", 16, MUTED, HORIZONTAL_ALIGNMENT_CENTER)
	column.add_child(_stats_label)
	_button = GildedButton.new()
	_button.text = "Walk on in the abbey"
	_button.custom_minimum_size = Vector2(280, 54)
	_button.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	_button.pressed.connect(close)
	column.add_child(_button)
	pie = PieEnding.new()
	add_child(pie)
	pie.hide()
	pie.finished.connect(focus_button)
	resized.connect(_lay_out)
	_lay_out()


## `ending` is AbbeyRules.ending; `rounds` and `followers` are the whole campaign's.
func open(ending: Dictionary, rounds: int, followers: int, donations: int) -> void:
	_heading.text = ending.title
	_kicker.text = "%s   ·   %d OF %d LEADERS BESIDE YOU" % ["THE TRUE ENDING" if ending.complete else "AN ENDING", ending.stood, AbbeyRules.leader_count()]
	for old in _story.get_children():
		_story.remove_child(old)
		old.queue_free()
	var long: bool = ending.lines.size() > SHORT_STORY
	_story.add_theme_constant_override("separation", 10 if long else 18)
	for paragraph in ending.lines:
		var line: Label = _label(paragraph, 17 if long else 20, LILAC, HORIZONTAL_ALIGNMENT_CENTER)
		line.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		_story.add_child(line)
	_stats_label.text = "%d rounds   ·   %d followers   ·   %d donations" % [rounds, followers, donations]
	vista.present(ending.leaders, ending.complete)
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


## The words keep to the right of the picture, or stand over it in a narrow window.
func _lay_out() -> void:
	var beside: bool = size.x >= COLUMN * 2.2
	var left: float = size.x - COLUMN - MARGIN if beside else (size.x - COLUMN) * 0.5
	_column.set_anchors_and_offsets_preset(Control.PRESET_CENTER_LEFT)
	_column.offset_left = left
	_column.offset_right = left + COLUMN
	_shade.position = Vector2(left - 230.0 if beside else -size.x, 0)
	_shade.size = Vector2(size.x - _shade.position.x, size.y)


## A thin gold line that fades out at both ends.
func _rule_texture() -> GradientTexture2D:
	var fade := Gradient.new()
	fade.offsets = PackedFloat32Array([0.0, 0.5, 1.0])
	fade.colors = PackedColorArray([Color(GOLD, 0.0), GOLD, Color(GOLD, 0.0)])
	var line := GradientTexture2D.new()
	line.gradient = fade
	return line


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
