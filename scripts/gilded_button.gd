extends Button
## The button on the campaign's last pages: dark violet edged in gold, brighter
## when pointed at or chosen with keys or a pad.

const GOLD := Color("dbb879")
const VIOLET := Color("3a2558")


func _init() -> void:
	add_theme_font_size_override("font_size", 19)
	for state in ["font_color", "font_focus_color"]:
		add_theme_color_override(state, Color("f8ecd2"))
	for state in ["font_hover_color", "font_pressed_color", "font_hover_pressed_color"]:
		add_theme_color_override(state, Color("fffaf0"))
	add_theme_stylebox_override("normal", _style(VIOLET, 1))
	add_theme_stylebox_override("hover", _style(VIOLET.lightened(0.16), 2))
	add_theme_stylebox_override("pressed", _style(VIOLET.darkened(0.25), 2))
	var ring: StyleBoxFlat = _style(VIOLET, 2)
	ring.draw_center = false
	ring.border_color = Color("fff0c4")
	ring.shadow_size = 0
	ring.set_expand_margin_all(3)
	add_theme_stylebox_override("focus", ring)


func _style(fill: Color, border: int) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = Color(fill, 0.95)
	style.border_color = GOLD
	style.set_border_width_all(border)
	style.set_corner_radius_all(9)
	style.set_content_margin_all(10)
	style.shadow_color = Color(0.05, 0.02, 0.1, 0.4)
	style.shadow_size = 8
	return style
