extends Node
## Preferences behind the settings screen: what each change does (audio,
## fullscreen, reduced motion, interface size, sharing), and the debounced save
## for changes made outside the page (M, V, F11).
const SettingsScreen = preload("res://scripts/settings_screen.gd")
const VillageHud = preload("res://scripts/village_hud.gd")
const DonationPopup = preload("res://scripts/donation_popup.gd")
const Display = preload("res://addons/hatchery/settings/display.gd")

var game: Node2D
var settings_timer: Timer


func _init(owner_game: Node2D) -> void:
	game = owner_game
	name = "SettingsWiring"


func is_fullscreen() -> bool:
	return Display.is_fullscreen()


func set_fullscreen(enabled: bool) -> void:
	if Display.is_headless():
		return
	Display.set_fullscreen(enabled)
	game.settings.values.fullscreen = is_fullscreen()
	queue_save()


func set_reduce_motion(enabled: bool) -> void:
	game.settings.values.reduce_motion = enabled
	game.player.reduce_motion = enabled
	game.atmosphere.set_still(enabled)
	DonationPopup.reduce_motion = enabled
	queue_save()


## Interface size: scales the whole picture on top of the window's layout.
func set_ui_scale(factor: float) -> void:
	if not game.settings.set_value("ui_scale", factor):
		return
	Display.set_ui_scale(game.get_tree(), factor)
	game.area.fit_camera()
	queue_save()


func audio_preferences_changed() -> void:
	for channel in game.game_audio.volumes:
		game.settings.values[channel] = game.game_audio.volumes[channel]
	game.settings.values.muted = game.game_audio.muted
	game.settings.values.voice_muted = game.game_audio.voice_muted
	queue_save()


func queue_save() -> void:
	settings_timer.start()
	refresh()


func save_now() -> void:
	settings_timer.stop()
	game.settings.save_settings()
	refresh()


func refresh() -> void:
	game.settings_screen.refresh()


func build() -> void:
	game.add_child(self)
	settings_timer = Timer.new()
	settings_timer.one_shot = true
	settings_timer.wait_time = 0.4
	settings_timer.timeout.connect(save_now)
	add_child(settings_timer)
	var canvas := CanvasLayer.new()
	canvas.name = "Settings"
	canvas.layer = 10
	game.add_child(canvas)
	# A small corner button: the village HUD and the ritual screen both keep this
	# square free, so it never covers their text.
	game.settings_button = SettingsScreen.MenuButtonIcon.new()
	game.settings_button.tooltip_text = "Settings (Esc)"
	game.settings_button.focus_mode = Control.FOCUS_NONE
	canvas.add_child(game.settings_button)
	game.settings_button.set_anchors_and_offsets_preset(Control.PRESET_TOP_RIGHT)
	game.settings_button.offset_left = -VillageHud.HUD_MARGIN - VillageHud.SETTINGS_SIZE
	game.settings_button.offset_right = -VillageHud.HUD_MARGIN
	game.settings_button.offset_top = VillageHud.HUD_MARGIN
	game.settings_button.offset_bottom = VillageHud.HUD_MARGIN + VillageHud.SETTINGS_SIZE
	game.settings_button.pressed.connect(game.set_settings_visible.bind(true))
	game.settings_screen = SettingsScreen.new()
	game.settings_screen.store = game.settings
	canvas.add_child(game.settings_screen)
	for state in ["normal", "hover", "pressed"]:
		game.settings_button.add_theme_stylebox_override(state, game.settings_screen.close_button.get_theme_stylebox(state))
	game.settings_screen.close_requested.connect(game.set_settings_visible.bind(false))
	game.settings_screen.exit_requested.connect(game.exit_game)
	game.settings_screen.title_requested.connect(game.show_title)
	game.settings_screen.applied.connect(_applied)
	refresh()


## The page has stored and saved `key`; carry it to the game. "" is a key or
## pad binding.
func _applied(key: String) -> void:
	var values: Dictionary = game.settings.values
	match key:
		"master", "music", "footsteps", "speech", "muted", "voice_muted":
			game.game_audio.apply_preferences(values)
			if game.game_audio.muted:
				game.game_audio.reset_motion()
			if game.game_audio.muted or game.game_audio.voice_muted:
				game.game_audio.stop_speech()
		"fullscreen":
			set_fullscreen(bool(values.fullscreen))
		"reduce_motion":
			set_reduce_motion(bool(values.reduce_motion))
		"ui_scale":
			Display.set_ui_scale(game.get_tree(), float(values.ui_scale))
			game.area.fit_camera()
		"share_play_data":
			game.analytics.set_share(bool(values.share_play_data))
		"":
			game.ritual_screen.update_state(game.round_recruits)
			game._update_hud()
