extends Control
## A focused utility page over the current village or ritual; never pauses play.
signal close_requested
signal exit_requested
signal title_requested
signal volume_changed(channel: String, value: float)
signal mute_requested
signal voice_mute_requested
signal fullscreen_requested(value: bool)
signal reduce_motion_requested(value: bool)
signal share_requested(value: bool)
signal ui_scale_requested(value: float)
signal binding_requested(action: String, slot: int, code: int)
signal reset_keys_requested
signal pad_binding_requested(action: String, button: int)
signal reset_pad_requested

const Keys = preload("res://addons/hatchery/input/key_bindings.gd")
const Pad = preload("res://addons/hatchery/input/pad_bindings.gd")
const SettingsStore = preload("res://scripts/settings_store.gd")
const Display = preload("res://addons/hatchery/settings/display.gd")
const GameAudio = preload("res://scripts/game_audio.gd")
const FOCUS_RING := Color("d7b9ff")


## The corner settings button: three drawn bars instead of a caption, so it fits
## a small square beside any HUD.
class MenuButtonIcon extends Button:
	func _draw() -> void:
		var bar := Vector2(size.x * 0.42, 2.5)
		var colour := Color("f1e5ff")
		for row in range(3):
			var centre := size * 0.5 + Vector2(0, (row - 1) * 7.0)
			draw_rect(Rect2(centre - bar * 0.5, bar), colour)

var sliders: Dictionary = {}
var percentages: Dictionary = {}
var mute_button: CheckButton
var speech_button: CheckButton
var fullscreen_button: CheckButton
var motion_button: CheckButton
var share_button: CheckButton
var ui_scale_slider: HSlider
var ui_scale_label: Label
var close_button: Button
var exit_button: Button
var notice: Label
var panel: PanelContainer
var tabs: TabContainer
var binding_buttons: Dictionary = {}
var binding_message: Label
var cancel_button: Button
var reset_keys_button: Button
var reset_pad_button: Button
var pad_buttons: Dictionary = {}
var capture_pad: bool = false
var current_pad: Dictionary = {}
var capture_action: String = ""
var capture_slot: int = 0
var current_bindings: Dictionary = {}


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	var shade := ColorRect.new()
	shade.color = Color(0.035, 0.02, 0.06, 0.78)
	shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	shade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(shade)
	panel = PanelContainer.new()
	add_child(panel)
	var surface := StyleBoxFlat.new()
	surface.bg_color = Color("21182e")
	surface.border_color = Color("76548e")
	surface.set_border_width_all(1)
	surface.set_corner_radius_all(18)
	surface.content_margin_left = 30
	surface.content_margin_right = 30
	surface.content_margin_top = 24
	surface.content_margin_bottom = 24
	panel.add_theme_stylebox_override("panel", surface)
	var body := VBoxContainer.new()
	body.add_theme_constant_override("separation", 16)
	panel.add_child(body)
	body.add_child(_label("Settings", 32))
	tabs = TabContainer.new()
	tabs.size_flags_vertical = Control.SIZE_EXPAND_FILL
	tabs.get_tab_bar().focus_mode = Control.FOCUS_NONE
	var tab_page := StyleBoxEmpty.new()
	tab_page.content_margin_top = 14
	tabs.add_theme_stylebox_override("panel", tab_page)
	for state in ["tab_selected", "tab_unselected", "tab_hovered"]:
		var tab_style := _box(Color("443052") if state == "tab_selected" else Color("2a1f37") if state == "tab_hovered" else Color("1b1426"), Color("906dac") if state == "tab_selected" else Color("4b3660"), 6)
		tab_style.corner_radius_bottom_left = 0
		tab_style.corner_radius_bottom_right = 0
		tab_style.content_margin_left = 18
		tab_style.content_margin_right = 18
		tab_style.content_margin_top = 12
		tab_style.content_margin_bottom = 12
		tabs.add_theme_stylebox_override(state, tab_style)
	tabs.add_theme_color_override("font_selected_color", Color("f1e5ff"))
	tabs.add_theme_color_override("font_unselected_color", Color("bdaece"))
	tabs.add_theme_color_override("font_hovered_color", Color("f1e5ff"))
	tabs.tab_changed.connect(func(_index: int) -> void:
		cancel_capture()
		focus_first.call_deferred())
	body.add_child(tabs)
	var scroll := ScrollContainer.new()
	scroll.name = "Sound & display"
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	tabs.add_child(scroll)
	var rows := VBoxContainer.new()
	rows.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	rows.add_theme_constant_override("separation", 12)
	scroll.add_child(rows)
	rows.add_child(_label("Sound", 20, Color("d7b9ff")))
	mute_button = _toggle("Mute all sound   ·   M")
	mute_button.toggled.connect(func(_value: bool) -> void: mute_requested.emit())
	rows.add_child(mute_button)
	for entry in [["master", "Master volume"], ["music", "Background music"], ["footsteps", "Footsteps"], ["speech", "Speech"]]:
		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 16)
		var label := _label(entry[1], 17)
		label.custom_minimum_size.x = 168
		row.add_child(label)
		var slider := HSlider.new()
		slider.min_value = 0
		slider.max_value = 100
		slider.step = 1
		slider.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		slider.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		slider.custom_minimum_size = Vector2(140, 56)
		slider.focus_mode = Control.FOCUS_ALL
		slider.add_theme_stylebox_override("focus", _focus_box(6))
		slider.value_changed.connect(func(value: float) -> void: volume_changed.emit(entry[0], value / 100.0))
		row.add_child(slider)
		var percent := _label("100%", 16, Color("d7b9ff"))
		percent.custom_minimum_size.x = 48
		percent.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		row.add_child(percent)
		sliders[entry[0]] = slider
		percentages[entry[0]] = percent
		rows.add_child(row)
	speech_button = _toggle("Mute nonsense speech   ·   V")
	speech_button.toggled.connect(func(_value: bool) -> void: voice_mute_requested.emit())
	rows.add_child(speech_button)
	rows.add_child(HSeparator.new())
	rows.add_child(_label("Display", 20, Color("d7b9ff")))
	rows.add_child(_ui_scale_row())
	fullscreen_button = _toggle("Fullscreen   ·   F11")
	fullscreen_button.toggled.connect(func(value: bool) -> void: fullscreen_requested.emit(value))
	rows.add_child(fullscreen_button)
	motion_button = _toggle("Reduce motion (still payouts, no cloak flutter)")
	motion_button.toggled.connect(func(value: bool) -> void: reduce_motion_requested.emit(value))
	rows.add_child(motion_button)
	share_button = _toggle("Share anonymous play stats")
	share_button.toggled.connect(func(value: bool) -> void: share_requested.emit(value))
	rows.add_child(share_button)
	_build_key_mapping()
	var hint := _label("Movement and the round timer continue, including while choosing a key.", 14, Color("bdaece"))
	hint.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	body.add_child(hint)
	notice = _label("", 14, Color("e1cf9b"))
	notice.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	body.add_child(notice)
	close_button = Button.new()
	close_button.text = "Back to game   ·   Esc"
	close_button.custom_minimum_size.y = 56
	close_button.focus_mode = Control.FOCUS_ALL
	close_button.pressed.connect(func() -> void: close_requested.emit())
	for state in ["normal", "hover", "pressed"]:
		close_button.add_theme_stylebox_override(state, _box(Color("654580") if state == "hover" else Color("443052"), Color("906dac"), 6))
	close_button.add_theme_stylebox_override("focus", _focus_box(6))
	close_button.add_theme_font_size_override("font_size", 16)
	var actions := HBoxContainer.new()
	actions.add_theme_constant_override("separation", 12)
	body.add_child(actions)
	close_button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	actions.add_child(close_button)
	var title_button := Button.new()
	title_button.text = "Title screen"
	title_button.custom_minimum_size = Vector2(130, 56)
	title_button.focus_mode = Control.FOCUS_ALL
	title_button.pressed.connect(func() -> void: title_requested.emit())
	_style_secondary(title_button)
	title_button.add_theme_font_size_override("font_size", 16)
	actions.add_child(title_button)
	exit_button = Button.new()
	exit_button.text = "Exit Game"
	exit_button.custom_minimum_size = Vector2(140, 56)
	exit_button.focus_mode = Control.FOCUS_ALL
	exit_button.pressed.connect(func() -> void: exit_requested.emit())
	_style_secondary(exit_button)
	exit_button.add_theme_font_size_override("font_size", 16)
	# A browser owns its tab's lifetime; SceneTree.quit cannot close it.
	exit_button.disabled = not Display.can_quit()
	exit_button.tooltip_text = "Close the browser tab to exit." if exit_button.disabled else "Save preferences and close Small Following."
	actions.add_child(exit_button)
	resized.connect(_layout)
	# Wrapped text can briefly report a tall minimum before containers get width.
	panel.minimum_size_changed.connect(_layout, CONNECT_DEFERRED)
	_layout()
	hide()


## Keyboard and gamepad reach every control through Godot's focus navigation.
func focus_first() -> void:
	if not visible:
		return
	var target: Control = mute_button if tabs.current_tab == 0 else reset_keys_button
	if is_instance_valid(target) and target.is_visible_in_tree():
		target.grab_focus()


func _unhandled_input(event: InputEvent) -> void:
	if not visible or not capture_action.is_empty() or event.is_echo():
		return
	var step: int = 0
	if event is InputEventJoypadButton and event.pressed:
		for action in SettingsStore.PAD_ACTIONS:
			if event.is_action(action):
				return
		match event.button_index:
			JOY_BUTTON_B:
				close_requested.emit()
				get_viewport().set_input_as_handled()
				return
			JOY_BUTTON_LEFT_SHOULDER: step = -1
			JOY_BUTTON_RIGHT_SHOULDER: step = 1
	elif event is InputEventKey and event.pressed:
		if event.physical_keycode == KEY_PAGEUP: step = -1
		elif event.physical_keycode == KEY_PAGEDOWN: step = 1
	if step != 0:
		tabs.current_tab = posmod(tabs.current_tab + step, tabs.get_tab_count())
		get_viewport().set_input_as_handled()


func _layout() -> void:
	if panel == null:
		return
	panel.size = Vector2(minf(680, size.x - 32), minf(740, size.y - 32))
	panel.position = (size - panel.size) * 0.5


func refresh(audio: GameAudio, fullscreen: bool, message: String, reduce_motion: bool = false, share: bool = true, ui_scale: float = 1.0) -> void:
	ui_scale_slider.set_value_no_signal(ui_scale * 100.0)
	ui_scale_label.text = "%d%%" % roundi(ui_scale * 100.0)
	for channel in sliders:
		sliders[channel].set_value_no_signal(audio.volumes[channel] * 100.0)
		percentages[channel].text = "%d%%" % roundi(audio.volumes[channel] * 100.0)
	mute_button.set_pressed_no_signal(audio.muted)
	speech_button.set_pressed_no_signal(audio.voice_muted)
	fullscreen_button.set_pressed_no_signal(fullscreen)
	motion_button.set_pressed_no_signal(reduce_motion)
	share_button.set_pressed_no_signal(share)
	mute_button.text = "Mute all sound   ·   " + Keys.hint("toggle_audio")
	speech_button.text = "Mute nonsense speech   ·   " + Keys.hint("toggle_voice")
	fullscreen_button.text = "Fullscreen   ·   " + Keys.hint("toggle_fullscreen")
	# Saving is automatic; main passes only a failure that needs the player's attention.
	notice.text = message
	notice.visible = not message.is_empty()


## Interface size, applied when the slider is let go so the page does not
## rescale under the pointer mid-drag.
func _ui_scale_row() -> HBoxContainer:
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 16)
	var label := _label("Interface size", 17)
	label.custom_minimum_size.x = 168
	row.add_child(label)
	ui_scale_slider = HSlider.new()
	ui_scale_slider.min_value = SettingsStore.UI_SCALE_RANGE.x * 100.0
	ui_scale_slider.max_value = SettingsStore.UI_SCALE_RANGE.y * 100.0
	ui_scale_slider.step = 5
	ui_scale_slider.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	ui_scale_slider.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	ui_scale_slider.custom_minimum_size = Vector2(140, 56)
	ui_scale_slider.focus_mode = Control.FOCUS_ALL
	ui_scale_slider.add_theme_stylebox_override("focus", _focus_box(6))
	ui_scale_slider.value_changed.connect(func(value: float) -> void: ui_scale_label.text = "%d%%" % roundi(value))
	ui_scale_slider.drag_ended.connect(func(_changed: bool) -> void: ui_scale_requested.emit(ui_scale_slider.value / 100.0))
	# Keys and pad step the slider without a drag; apply those at once.
	ui_scale_slider.gui_input.connect(func(event: InputEvent) -> void:
		if not (event is InputEventMouse) and event.is_pressed():
			ui_scale_requested.emit.call_deferred(ui_scale_slider.value / 100.0))
	row.add_child(ui_scale_slider)
	ui_scale_label = _label("100%", 16, Color("d7b9ff"))
	ui_scale_label.custom_minimum_size.x = 48
	ui_scale_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	row.add_child(ui_scale_label)
	return row


func _build_key_mapping() -> void:
	var page := VBoxContainer.new()
	page.name = "Key mapping"
	page.add_theme_constant_override("separation", 10)
	tabs.add_child(page)
	var intro := _label("Click a binding, then press a key. Keys use physical keyboard positions.", 14, Color("bdaece"))
	intro.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	page.add_child(intro)
	var scroll := ScrollContainer.new()
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	page.add_child(scroll)
	var holder := VBoxContainer.new()
	holder.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	holder.add_theme_constant_override("separation", 10)
	scroll.add_child(holder)
	var grid := GridContainer.new()
	grid.columns = 4
	grid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	grid.add_theme_constant_override("h_separation", 12)
	grid.add_theme_constant_override("v_separation", 6)
	holder.add_child(grid)
	for title in ["Action", "Primary", "Alternate", ""]:
		grid.add_child(_label(title, 14, Color("d7b9ff")))
	for action in SettingsStore.KEY_ACTIONS:
		var label := _label(SettingsStore.KEY_ACTIONS[action], 16)
		label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		grid.add_child(label)
		var buttons: Array[Button] = []
		for slot in range(2):
			var button := _key_button("")
			button.custom_minimum_size.x = 112
			button.clip_text = true
			button.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
			button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			button.pressed.connect(begin_capture.bind(action, slot))
			grid.add_child(button)
			buttons.append(button)
		binding_buttons[action] = buttons
		var clear := _key_button("Clear")
		clear.tooltip_text = "Clear the alternate key for " + SettingsStore.KEY_ACTIONS[action]
		clear.pressed.connect(func() -> void:
			cancel_capture()
			binding_requested.emit(action, 1, 0))
		grid.add_child(clear)
	holder.add_child(_label("Gamepad buttons", 20, Color("d7b9ff")))
	var pad_grid := GridContainer.new()
	pad_grid.columns = 2
	pad_grid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	pad_grid.add_theme_constant_override("h_separation", 12)
	pad_grid.add_theme_constant_override("v_separation", 6)
	holder.add_child(pad_grid)
	for action in SettingsStore.PAD_ACTIONS:
		var label := _label(SettingsStore.PAD_ACTIONS[action], 16)
		label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		pad_grid.add_child(label)
		var button := _key_button("")
		button.custom_minimum_size.x = 200
		button.clip_text = true
		button.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
		button.pressed.connect(begin_pad_capture.bind(action))
		pad_grid.add_child(button)
		pad_buttons[action] = button
	var fixed := _label("Esc: settings / cancel choice   ·   Tab: village / ritual\nThese navigation keys stay fixed. Analog stick movement stays available.", 14, Color("bdaece"))
	fixed.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	page.add_child(fixed)
	binding_message = _label("", 14, Color("e1cf9b"))
	binding_message.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	page.add_child(binding_message)
	var actions := HBoxContainer.new()
	page.add_child(actions)
	reset_keys_button = _key_button("Restore default keys")
	reset_keys_button.pressed.connect(func() -> void:
		cancel_capture()
		reset_keys_requested.emit())
	actions.add_child(reset_keys_button)
	reset_pad_button = _key_button("Restore default buttons")
	reset_pad_button.pressed.connect(func() -> void:
		cancel_capture()
		reset_pad_requested.emit())
	actions.add_child(reset_pad_button)
	cancel_button = _key_button("Cancel key choice")
	cancel_button.pressed.connect(cancel_capture)
	cancel_button.hide()
	actions.add_child(cancel_button)


func _key_button(title: String) -> Button:
	var button := Button.new()
	button.text = title
	button.focus_mode = Control.FOCUS_ALL
	button.custom_minimum_size.y = 48
	button.add_theme_font_size_override("font_size", 15)
	_style_secondary(button)
	return button


func _style_secondary(button: Button) -> void:
	button.add_theme_font_size_override("font_size", 15)
	button.add_theme_color_override("font_color", Color("f1e5ff"))
	button.add_theme_color_override("font_disabled_color", Color("8a7b9c"))
	for state in ["normal", "hover", "pressed", "disabled"]:
		var style := _box(Color("654580") if state == "hover" else Color("2b2036") if state == "disabled" else Color("35273f"), Color("4b3660") if state == "disabled" else Color("76548e"), 6)
		style.content_margin_left = 12
		style.content_margin_right = 12
		button.add_theme_stylebox_override(state, style)
	button.add_theme_stylebox_override("focus", _focus_box(6))


func _box(fill: Color, border: Color, radius: int) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = fill
	style.border_color = border
	style.set_border_width_all(1)
	style.set_corner_radius_all(radius)
	return style


## Keyboard and gamepad focus: a rounded lilac ring drawn over the control.
func _focus_box(radius: int) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.draw_center = false
	style.border_color = FOCUS_RING
	style.set_border_width_all(2)
	style.set_corner_radius_all(radius)
	style.expand_margin_left = 2
	style.expand_margin_right = 2
	style.expand_margin_top = 2
	style.expand_margin_bottom = 2
	return style


func refresh_bindings(mapping: Dictionary) -> void:
	current_bindings = mapping.duplicate(true)
	for action in binding_buttons:
		for slot in range(2):
			var button: Button = binding_buttons[action][slot]
			button.text = "Press a key…" if capture_action == action and capture_slot == slot and not capture_pad else Keys.key_name(int(mapping[action][slot]))
			button.tooltip_text = "%s: %s" % [SettingsStore.KEY_ACTIONS[action], button.text]


func refresh_pad(mapping: Dictionary) -> void:
	current_pad = mapping.duplicate()
	for action in pad_buttons:
		var button: Button = pad_buttons[action]
		button.text = "Press a button…" if capture_action == action and capture_pad else Pad.button_name(int(mapping[action]))
		button.tooltip_text = "%s: %s" % [SettingsStore.PAD_ACTIONS[action], button.text]


func begin_pad_capture(action: String) -> void:
	capture_action = action
	capture_pad = true
	binding_message.text = "Press a gamepad button for %s. Esc cancels." % SettingsStore.PAD_ACTIONS[action]
	cancel_button.show()
	refresh_bindings(current_bindings)
	refresh_pad(current_pad)


func begin_capture(action: String, slot: int) -> void:
	capture_action = action
	capture_slot = slot
	capture_pad = false
	binding_message.text = "Press a new key for %s. Esc cancels." % SettingsStore.KEY_ACTIONS[action]
	cancel_button.show()
	refresh_bindings(current_bindings)


func cancel_capture() -> void:
	capture_action = ""
	if is_instance_valid(cancel_button):
		cancel_button.hide()
		binding_message.text = ""
		refresh_bindings(current_bindings)
		refresh_pad(current_pad)


func capture_key(event: InputEvent) -> bool:
	if capture_action.is_empty():
		return false
	if capture_pad and event is InputEventJoypadButton:
		if event.pressed:
			pad_binding_requested.emit(capture_action, event.button_index)
		return true
	if not event is InputEventKey:
		return false
	# Tab retains its between-round escape route through main.gd.
	if event.is_action("toggle_ritual"):
		cancel_capture()
		return false
	if event.pressed and not event.echo:
		if event.is_action("toggle_settings"):
			cancel_capture()
		elif capture_pad:
			binding_message.text = "Press a gamepad button, or Esc to cancel."
		elif event.alt_pressed or event.ctrl_pressed or event.meta_pressed or event.shift_pressed:
			binding_message.text = "Choose a single key without Shift, Ctrl, Alt or Meta."
		else:
			var code: int = event.physical_keycode if event.physical_keycode != 0 else event.keycode
			binding_requested.emit(capture_action, capture_slot, code)
	return true


func _toggle(title: String) -> CheckButton:
	var button := CheckButton.new()
	button.text = title
	button.focus_mode = Control.FOCUS_ALL
	button.custom_minimum_size.y = 56
	button.add_theme_font_size_override("font_size", 17)
	button.add_theme_stylebox_override("focus", _focus_box(8))
	return button


func _label(value: String, font_size: int, color: Color = Color("f1e5ff")) -> Label:
	var label := Label.new()
	label.text = value
	label.add_theme_font_size_override("font_size", font_size)
	label.add_theme_color_override("font_color", color)
	return label
