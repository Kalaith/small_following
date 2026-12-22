extends RefCounted
## The game's two typefaces, both under the SIL Open Font License (texts in
## assets/fonts). Cabin (body.tres) is the project font, so every control and
## ThemeDB.fallback_font already draw with it; Almendra is for titles and the
## place names painted on the ground, never for small text.

const DISPLAY: FontFile = preload("res://assets/fonts/Almendra-Bold.ttf")
const LICENCES: Dictionary[String, String] = {
	"Almendra": "res://assets/fonts/Almendra-OFL.txt",
	"Cabin": "res://assets/fonts/Cabin-OFL.txt",
}


static func use_display(label: Label) -> void:
	label.add_theme_font_override("font", DISPLAY)


## Each font's licence as [title, text], for the credits page.
static func notices() -> Array:
	var result: Array = []
	for family: String in LICENCES:
		result.append([family + " (font)", FileAccess.get_file_as_string(LICENCES[family])])
	return result
