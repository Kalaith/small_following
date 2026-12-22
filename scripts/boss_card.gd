extends RefCounted
## The card over a boss: name, progress line and habit hint while in speaking
## range, only the name otherwise. Shared by Bramblewick's opponents, the fair's
## headliners and Quillmoor's debaters, who call it from their own _draw.

const FILL := Color("33243f")
const TITLE := Color("fff0ce")
const DETAIL := Color("e8d4a9")


## Draws the title and detail and returns the x their text starts at. `top` is
## the card's upper edge above the boss's feet. A hint only widens and deepens the
## card, by `indent` more for badges; the caller draws it with draw_hint.
static func draw_card(canvas: Node2D, top: float, title: String, detail: String, hint: String = "", indent: float = 0.0) -> float:
	var font := ThemeDB.fallback_font
	var width: float = maxf(_width(title, 18), _width(detail, 13))
	width = maxf(width, _width(hint, 12) + indent) + 24
	canvas.draw_style_box(_style(), Rect2(-width * 0.5, top, width, 66 if not hint.is_empty() else 46))
	canvas.draw_string(font, Vector2(-width * 0.5 + 12, top + 20), title, HORIZONTAL_ALIGNMENT_LEFT, -1, 18, TITLE)
	canvas.draw_string(font, Vector2(-width * 0.5 + 12, top + 39), detail, HORIZONTAL_ALIGNMENT_LEFT, -1, 13, DETAIL)
	return -width * 0.5 + 12


static func draw_hint(canvas: Node2D, at: Vector2, hint: String, color: Color = TITLE) -> void:
	canvas.draw_string(ThemeDB.fallback_font, at, hint, HORIZONTAL_ALIGNMENT_LEFT, -1, 12, color)


## Out of speaking range a boss shows only its name.
static func draw_name_tag(canvas: Node2D, title: String, top: float) -> void:
	var width: float = _width(title, 16) + 24
	canvas.draw_style_box(_style(), Rect2(-width * 0.5, top, width, 30))
	canvas.draw_string(ThemeDB.fallback_font, Vector2(-width * 0.5 + 12, top + 21), title, HORIZONTAL_ALIGNMENT_LEFT, -1, 16, TITLE)


static func _width(text: String, font_size: int) -> float:
	return ThemeDB.fallback_font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size).x


static func _style() -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = FILL
	style.border_color = Color("c9a45c", 0.8)
	style.set_border_width_all(1)
	style.shadow_color = Color(0.05, 0.02, 0.1, 0.35)
	style.shadow_size = 6
	style.set_corner_radius_all(8)
	return style
