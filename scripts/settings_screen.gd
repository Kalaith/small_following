extends "res://addons/hatchery/ui/settings_panel.gd"
## A focused utility page over the current village or ritual (the toolkit's
## settings page, in the game's lilac); the round waits while it is open. It edits the
## preferences store; settings_wiring.gd carries each change to the audio,
## window and analytics.

const Keys = preload("res://addons/hatchery/input/key_bindings.gd")
const Palette = preload("res://addons/hatchery/ui/palette.gd")
const Fonts = preload("res://scripts/fonts.gd")

const SECTIONS: Array = [
	{"title": "Sound", "sliders": ["master", "music", "footsteps", "speech"], "toggles": ["muted", "voice_muted"]},
	{"title": "Display", "sliders": ["ui_scale"], "notes": ["settings_round_waits"], "toggles": ["fullscreen", "reduce_motion", "share_play_data"]},
]
const WORDS: Dictionary = {
	"settings_tab_general": "Sound & display",
	"settings_tab_keys": "Key mapping",
	"settings_back": "Back to game   ·   Esc",
	"settings_keys_help": "Click a binding, then press a key. Keys use physical keyboard positions. Esc (settings / cancel choice) and Tab (village / ritual) stay fixed; analog stick movement stays available.",
	"settings_round_waits": "The round waits while this page is open.",
	"setting_master": "Master volume",
	"setting_music": "Background music",
	"setting_footsteps": "Footsteps",
	"setting_speech": "Speech",
	"setting_ui_scale": "Interface size",
	"setting_reduce_motion": "Reduce motion (still payouts, no cloak flutter)",
	"setting_share_play_data": "Share anonymous play stats",
}
## Toggles whose label names the key that flips them: [words, action].
const HINTED: Dictionary = {
	"muted": ["Mute all sound", "toggle_audio"],
	"voice_muted": ["Mute nonsense speech", "toggle_voice"],
	"fullscreen": ["Fullscreen", "toggle_fullscreen"],
}


## The corner settings button: three drawn bars instead of a caption, so it fits
## a small square beside any HUD.
class MenuButtonIcon extends Button:
	func _draw() -> void:
		var bar := Vector2(size.x * 0.42, 2.5)
		var colour := Color("f1e5ff")
		for row in range(3):
			var centre := size * 0.5 + Vector2(0, (row - 1) * 7.0)
			draw_rect(Rect2(centre - bar * 0.5, bar), colour)


func _init() -> void:
	ui = UiKit.new(_palette())
	sections = SECTIONS
	commit_on_release = ["ui_scale"]
	show_title_button = true
	show_exit_button = true
	close_action = "toggle_settings"
	panel_size = Vector2(720, 760)
	text = func(key: String, english: String) -> String: return str(WORDS.get(key, english))


func _ready() -> void:
	super()
	hide()


## The game's lilac night as a toolkit palette.
static func _palette() -> Palette:
	var result := Palette.new()
	result.background = Color(0.035, 0.02, 0.06)
	result.panel = Color("21182e")
	result.panel_light = Color("443052")
	result.line = Color("76548e")
	result.text = Color("f1e5ff")
	result.muted = Color("bdaece")
	result.accent = Color("d7b9ff")
	result.warn = Color("e1cf9b")
	result.button_fill = Color("35273f")
	result.button_primary = Color("443052")
	result.button_pressed = Color("654580")
	result.button_disabled = Color("2b2036")
	result.body_size = 16
	result.heading_size = 32
	result.display_font = Fonts.DISPLAY
	result.radius = 6
	result.panel_radius = 18
	result.margin = 30
	result.control_height = 52
	return result


func refresh() -> void:
	super()
	for key in HINTED:
		if toggles.has(key):
			toggles[key].text = "%s   ·   %s" % [HINTED[key][0], Keys.hint(HINTED[key][1])]


## Keyboard and gamepad reach every control through Godot's focus navigation.
func focus_first() -> void:
	if visible and is_instance_valid(close_button):
		close_button.grab_focus()


## Tab keeps its between-round escape route while a key is being chosen.
func _input(event: InputEvent) -> void:
	if not capture_action.is_empty() and event.is_action("toggle_ritual"):
		cancel_capture()
		return
	super(event)
