extends Control
## Title and level shortcut presentation. Main owns saved access and travel.

signal continue_requested
signal level_requested(area_id: String)
signal settings_requested
signal new_game_requested
## The ending scene slows the music while it plays; main owns the music.
signal music_pitch_changed(pitch: float)

const Areas = preload("res://scripts/areas.gd")
const Fonts = preload("res://scripts/fonts.gd")
const PieEnding = preload("res://scripts/pie_ending.gd")
const TitleBackdrop = preload("res://addons/hatchery/ui/title_backdrop.gd")
const TITLE_ART: Texture2D = preload("res://assets/art/ui/title_screen.png")

const INK := Color("110d1c")
const LILAC := Color("d7b9ff")
const WHITE := Color("f1e5ff")
const MUTED := Color("aa96bb")
const GOLD := Color("dbb879")
const ACCESS_PASSWORD: String = "PLZKTKS"
const Confirm = preload("res://addons/hatchery/ui/confirm.gd")
const CreditsPage = preload("res://addons/hatchery/ui/credits_page.gd")
const UiKit = preload("res://addons/hatchery/ui/ui_kit.gd")

var unlocked: bool = false
var current_area: String = "bramblewick"
## Areas the player has earned the road to, in travel order.
var open_areas: Array[String] = []
## The game's own credit lines, shown above the engine's licences.
const CREDIT_LINES: Array[String] = [
	"A WebHatchery game, designed, written and built by Kalaith.",
	"The music, footsteps and speech murmurs are original audio made for this game.",
	"The title painting is original artwork made for this game.",
	"Built on the WebHatchery Godot toolkit, the studio's own code. No third-party art, audio or libraries are bundled beyond the Godot Engine and the parts listed below.",
	"Titles are set in Almendra by Ana Sanfelippo, other text in Cabin by The Cabin Project Authors. Both are under the SIL Open Font License.",
]
## Whether a save holds anything a new game would discard; it asks first if so.
var has_progress: bool = false
## The true ending was earned in this save. Until then only the open seal shows
## the button that plays it, so it is never given away.
var ending_earned: bool = false
var ending_button: Button
var continue_button: Button
var new_game_button: Button
var confirm_new_game_button: Button
var cancel_new_game_button: Button
var _new_game_confirm: Confirm
var password_input: LineEdit
var unlock_button: Button
var feedback_label: Label
var _level_choices: VBoxContainer
var _level_grid: GridContainer
## The password prompt and its row; both go once the seal is open.
var _password_section: Array[Control] = []
var _menu: VBoxContainer
var _heading: Label
var _subtitle: Label
var _journey_label: Label
var _version_label: Label


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	TitleBackdrop.mount(self, TITLE_ART, true)
	_build_controls()
	resized.connect(_layout)
	# Wrapped text settles its height a frame late; re-centre the menu when it does.
	_menu.minimum_size_changed.connect(_layout, CONNECT_DEFERRED)
	_layout()
	_refresh()


func configure(area_id: String, areas: Array[String], progress: bool = false) -> void:
	current_area = area_id
	open_areas = areas
	has_progress = progress
	if is_instance_valid(continue_button):
		_new_game_confirm.hide()
		_refresh()


## Keyboard and gamepad start on Continue and move from there.
func focus_first() -> void:
	if visible:
		continue_button.grab_focus()


## Without saved progress there is nothing to lose, so the new game starts at once.
func request_new_game() -> void:
	if has_progress:
		_new_game_confirm.ask(new_game_button)
		_refresh()
	else:
		new_game_requested.emit()


## Gerald's pie, straight from the menu; nothing in the save changes.
func watch_ending() -> void:
	var pie := PieEnding.new()
	pie.music_pitch_changed.connect(func(pitch: float) -> void: music_pitch_changed.emit(pitch))
	pie.finished.connect(func() -> void:
		pie.queue_free()
		ending_button.grab_focus())
	add_child(pie)
	pie.play()
	pie.focus_button()


func open_credits() -> void:
	var kit := UiKit.new()
	kit.palette.display_font = Fonts.DISPLAY
	var page: CreditsPage = CreditsPage.open(self, kit, CREDIT_LINES)
	page.notices = Fonts.notices()
	page.licence_view.text = page.licence_text()


func submit_password(value: String) -> bool:
	# Deliberately exact; this is a convenience shortcut, not account security.
	if value != ACCESS_PASSWORD:
		show_error("That password did not open the seal. Try again.")
		return false
	unlocked = true
	if is_instance_valid(feedback_label):
		feedback_label.text = "The seal is open. Choose any level."
		feedback_label.add_theme_color_override("font_color", GOLD)
		feedback_label.show()
		password_input.clear()
		_refresh()
		_level_grid.get_child(0).grab_focus()
	return true


func show_error(message: String) -> void:
	if is_instance_valid(feedback_label):
		feedback_label.text = message
		feedback_label.add_theme_color_override("font_color", Color("f0b7c4"))
		feedback_label.visible = not message.is_empty()


func _refresh() -> void:
	continue_button.text = "Play / Continue"
	_journey_label.text = "Continue in " + Areas.title(current_area)
	if not open_areas.is_empty() and Areas.IDS.find(open_areas.back()) > Areas.IDS.find(current_area):
		_journey_label.text += " · %s is open" % Areas.words(open_areas.back(), "open")
	# The confirmation and level list never share the menu, which keeps it on screen.
	_level_choices.visible = unlocked and not _new_game_confirm.visible
	ending_button.visible = unlocked or ending_earned
	for control in _password_section:
		control.visible = not unlocked
	feedback_label.visible = not feedback_label.text.is_empty()
	_layout()


func _build_controls() -> void:
	_heading = _label("Small\nFollowing", 78, WHITE)
	Fonts.use_display(_heading)
	_heading.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_heading.add_theme_constant_override("outline_size", 10)
	_heading.add_theme_color_override("font_outline_color", INK)
	add_child(_heading)
	_subtitle = _label("A little voice. A growing circle.", 20, LILAC)
	_subtitle.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	add_child(_subtitle)
	var version: String = str(ProjectSettings.get_setting("application/config/version", ""))
	_version_label = _label("v" + version if not version.is_empty() else "", 13, MUTED)
	_version_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	add_child(_version_label)
	_menu = VBoxContainer.new()
	_menu.add_theme_constant_override("separation", 14)
	add_child(_menu)
	_menu.add_child(_label("YOUR NEXT SMALL BEGINNING", 13, GOLD))
	_journey_label = _label("", 17, LILAC)
	_menu.add_child(_journey_label)
	continue_button = _button("Play / Continue", true)
	continue_button.pressed.connect(func() -> void: continue_requested.emit())
	_menu.add_child(continue_button)
	new_game_button = _button("New game", false)
	new_game_button.pressed.connect(request_new_game)
	_menu.add_child(new_game_button)
	_new_game_confirm = Confirm.new()
	_new_game_confirm.add_theme_constant_override("separation", 8)
	_menu.add_child(_new_game_confirm)
	var warning: Label = _label("Start over from round 1 in Bramblewick? Your donations, recruits and inscriptions will be cleared. A copy of this save is kept beside it as progression.json.previous.", 14, Color("f0b7c4"))
	warning.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_new_game_confirm.add_child(warning)
	var confirm_row := HBoxContainer.new()
	confirm_row.add_theme_constant_override("separation", 10)
	_new_game_confirm.add_child(confirm_row)
	confirm_new_game_button = _button("Start over", false)
	confirm_new_game_button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	confirm_row.add_child(confirm_new_game_button)
	cancel_new_game_button = _button("Keep my save", true)
	cancel_new_game_button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	confirm_row.add_child(cancel_new_game_button)
	_new_game_confirm.setup(warning, confirm_new_game_button, cancel_new_game_button)
	_new_game_confirm.confirmed.connect(func() -> void: new_game_requested.emit())
	_new_game_confirm.kept.connect(_refresh)
	var settings: Button = _button("Settings", false)
	settings.pressed.connect(func() -> void: settings_requested.emit())
	_menu.add_child(settings)
	var credits: Button = _button("Credits", false)
	credits.pressed.connect(open_credits)
	_menu.add_child(credits)
	ending_button = _button("Watch the ending", false)
	ending_button.pressed.connect(watch_ending)
	_menu.add_child(ending_button)
	var spacer := Control.new()
	spacer.custom_minimum_size.y = 10
	_menu.add_child(spacer)
	var password_prompt: Label = _label("Have a password? Open the travel seal.", 15, MUTED)
	_menu.add_child(password_prompt)
	var password_row := HBoxContainer.new()
	password_row.add_theme_constant_override("separation", 10)
	_menu.add_child(password_row)
	_password_section.assign([spacer, password_prompt, password_row])
	password_input = LineEdit.new()
	password_input.placeholder_text = "Password"
	password_input.secret = true
	password_input.max_length = 40
	password_input.custom_minimum_size = Vector2(0, 48)
	password_input.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	password_input.add_theme_font_size_override("font_size", 18)
	password_input.text_submitted.connect(submit_password)
	password_row.add_child(password_input)
	unlock_button = _button("Unlock", false)
	unlock_button.custom_minimum_size = Vector2(108, 48)
	unlock_button.pressed.connect(func() -> void: submit_password(password_input.text))
	password_row.add_child(unlock_button)
	feedback_label = _label("", 14, MUTED)
	feedback_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	feedback_label.hide()
	_menu.add_child(feedback_label)
	_level_choices = VBoxContainer.new()
	_level_choices.add_theme_constant_override("separation", 10)
	_menu.add_child(_level_choices)
	_level_choices.add_child(_label("CHOOSE YOUR LEVEL", 13, GOLD))
	var level_grid := GridContainer.new()
	_level_grid = level_grid
	level_grid.columns = 2
	level_grid.add_theme_constant_override("h_separation", 10)
	level_grid.add_theme_constant_override("v_separation", 10)
	_level_choices.add_child(level_grid)
	for index in range(Areas.IDS.size()):
		_level_button(level_grid, "%d · %s" % [index + 1, Areas.words(Areas.IDS[index], "level")], Areas.IDS[index])
	var note: Label = _label("A later level also finishes every circle before it. Your save as it was is kept beside it as progression.json.previous.", 13, MUTED)
	note.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_level_choices.add_child(note)


func _level_button(grid: GridContainer, caption: String, area_id: String) -> void:
	var button: Button = _button(caption, false)
	button.add_theme_font_size_override("font_size", 17)
	button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	button.pressed.connect(_request_level.bind(area_id))
	grid.add_child(button)


func _request_level(area_id: String) -> void:
	if unlocked and area_id in Areas.IDS:
		level_requested.emit(area_id)


func _label(value: String, font_size: int, color: Color) -> Label:
	var label := Label.new()
	label.text = value
	label.add_theme_font_size_override("font_size", font_size)
	label.add_theme_color_override("font_color", color)
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return label


func _button(value: String, primary: bool) -> Button:
	var button := Button.new()
	button.text = value
	button.custom_minimum_size.y = 52
	button.add_theme_font_size_override("font_size", 19)
	button.add_theme_color_override("font_color", WHITE)
	for state in ["normal", "hover", "pressed", "focus"]:
		var style := StyleBoxFlat.new()
		style.bg_color = Color("583478") if primary else Color("21172e")
		style.border_color = LILAC if state in ["hover", "focus"] else Color("795497")
		if state == "pressed":
			style.bg_color = Color("75459a")
		style.set_border_width_all(2 if primary else 1)
		style.set_corner_radius_all(8)
		style.content_margin_left = 18
		style.content_margin_right = 18
		button.add_theme_stylebox_override(state, style)
	return button


func _layout() -> void:
	if not is_instance_valid(_menu):
		return
	var menu_width: float = minf(410, size.x * 0.36)
	_menu.size = Vector2(menu_width, 0)
	# Centred beside the divider, whichever sections are showing.
	var menu_height: float = _menu.get_combined_minimum_size().y
	_menu.position = Vector2(size.x * 0.62, maxf(32.0, (size.y - menu_height) * 0.5))
	_heading.position = Vector2(32, 72)
	_heading.size = Vector2(size.x * 0.55, 200)
	_subtitle.position = Vector2(32, 290)
	_subtitle.size = Vector2(size.x * 0.55, 36)
	_version_label.size = Vector2(160, 20)
	_version_label.position = size - Vector2(176, 30)
	queue_redraw()
