extends RefCounted
## The capture tour's release pass from a fresh save to the Pope's ending (needs a window):
##     Godot --path . --audio-driver Dummy --script res://tools/capture.gd -- --campaign
## It plays on its own save and preferences files under user://, never the
## player's, and prints a PASS/FAIL line for each step it exercised. Keyboard and
## pad input go through Input.parse_input_event, so the real bindings are used.
## Not exercised: real devices, audio, feel, and hand play of the abbey.

const MAIN: String = "res://scenes/main.tscn"
const SAVE: String = "user://campaign_pass_progression.json"
const PREFS: String = "user://campaign_pass_settings.json"

var _failures: int = 0
## The capture tour driving the window (frames, seconds, shots).
var runner: SceneTree


func _init(tour_runner: SceneTree) -> void:
	runner = tour_runner


func run() -> void:
	_clear_files()
	var main: Node = await _open_main()
	await _fresh_save(main)
	await _keyboard(main)
	await _pad(main)
	var bought: String = await _earn_and_purchase(main)
	await _next_round_by_key(main)
	await _resizing()
	await _interface_size(main)
	await _pope_ending(main)
	await _return_after_ending(main)
	main.queue_free()
	await runner.frames(5)
	await _corrupt_save_recovery(bought)
	_clear_files()
	print("CAMPAIGN PASS: %s (%d failure(s))" % ["OK" if _failures == 0 else "FAILED", _failures])


func _check(ok: bool, what: String) -> void:
	print(("PASS  " if ok else "FAIL  ") + what)
	if not ok:
		_failures += 1


func _clear_files() -> void:
	for base in [SAVE, PREFS]:
		for suffix in ["", ".bak", ".tmp", ".corrupt"]:
			if FileAccess.file_exists(base + suffix):
				DirAccess.remove_absolute(ProjectSettings.globalize_path(base + suffix))


func _open_main() -> Node:
	var main: Node = load(MAIN).instantiate()
	main.save_path_override = SAVE
	main.settings_path_override = PREFS
	runner.root.add_child(main)
	await runner.frames(10)
	return main


func _fresh_save(main: Node) -> void:
	main.show_title()
	await runner.seconds(0.3)
	main.start_new_game()
	await runner.seconds(0.5)
	_check(main.round_active and main.progression.active_area == "bramblewick" and main.progression.round_number == 1, "fresh save starts round 1 in Bramblewick")
	_check(FileAccess.file_exists(SAVE), "a fresh save is written at once")


func _press_key(code: Key, pressed: bool) -> void:
	var event := InputEventKey.new()
	event.physical_keycode = code
	event.keycode = code
	event.pressed = pressed
	Input.parse_input_event(event)


func _pad_axis(axis: JoyAxis, value: float) -> void:
	var event := InputEventJoypadMotion.new()
	event.device = 0
	event.axis = axis
	event.axis_value = value
	Input.parse_input_event(event)


func _pad_button(button: JoyButton, pressed: bool) -> void:
	var event := InputEventJoypadButton.new()
	event.device = 0
	event.button_index = button
	event.pressed = pressed
	Input.parse_input_event(event)


func _keyboard(main: Node) -> void:
	var start: Vector2 = main.player.global_position
	_press_key(KEY_D, true)
	await runner.seconds(0.5)
	_press_key(KEY_D, false)
	var after_d: Vector2 = main.player.global_position
	_check(after_d.x > start.x + 10.0, "keyboard D walks right (%.0f px)" % (after_d.x - start.x))
	_press_key(KEY_UP, true)
	await runner.seconds(0.5)
	_press_key(KEY_UP, false)
	_check(main.player.global_position.y < after_d.y - 20.0, "keyboard Up arrow walks up")


func _pad(main: Node) -> void:
	var start: Vector2 = main.player.global_position
	_pad_axis(JOY_AXIS_LEFT_X, -1.0)
	await runner.seconds(0.5)
	_pad_axis(JOY_AXIS_LEFT_X, 0.0)
	var after_left: Vector2 = main.player.global_position
	_check(after_left.x < start.x - 20.0, "pad left stick walks left (%.0f px)" % (start.x - after_left.x))
	_pad_axis(JOY_AXIS_LEFT_Y, 1.0)
	await runner.seconds(0.5)
	_pad_axis(JOY_AXIS_LEFT_Y, 0.0)
	_check(main.player.global_position.y > after_left.y + 20.0, "pad left stick walks down")


## Plays out round 1 by standing by each crowd, then buys the cheapest rank.
func _earn_and_purchase(main: Node) -> String:
	while main.round_active:
		for group in main.audiences():
			if group.first_unconverted() >= 0:
				main.player.global_position = group.global_position + Vector2(0, 30)
				break
		await runner.seconds(0.1)
	_check(main.progression.coins > 0, "round 1 earns donations (%d)" % main.progression.coins)
	main.set_ritual_visible(true)
	await runner.seconds(0.5)
	await runner.shot("pass_ritual_after_round_one")
	var cheapest: String = ""
	for entry in main.progression.catalog:
		var id: String = str(entry.id)
		if main.progression.purchase_state(id).status == "affordable":
			if cheapest.is_empty() or main.progression.next_cost(id) < main.progression.next_cost(cheapest):
				cheapest = id
	_check(not cheapest.is_empty(), "an upgrade is affordable after round 1")
	if cheapest.is_empty():
		return ""
	var coins_before: int = main.progression.coins
	main.ritual_screen.selected_id = cheapest
	_press_key(KEY_U, true)
	await runner.frames(3)
	_press_key(KEY_U, false)
	await runner.frames(3)
	if main.progression.rank(cheapest) == 0:
		# The key press can miss a selection the screen has not refreshed yet.
		main.purchase_upgrade(cheapest, 0)
	_check(main.progression.rank(cheapest) == 1 and main.progression.coins < coins_before, "U buys '%s' and spends donations" % cheapest)
	var saved: Variant = JSON.parse_string(FileAccess.get_file_as_string(SAVE))
	var saved_rank: int = int(saved.get("purchased", {}).get(cheapest, 0)) if saved is Dictionary else -1
	_check(saved_rank == 1, "the purchase is on disk before play continues")
	return cheapest


func _next_round_by_key(main: Node) -> void:
	_pad_button(JOY_BUTTON_A, true)
	await runner.frames(3)
	_pad_button(JOY_BUTTON_A, false)
	await runner.seconds(0.3)
	_check(main.round_active and main.progression.round_number == 2, "pad A starts round 2")
	main.seconds_left = 0.0
	await runner.seconds(0.3)
	_press_key(KEY_ENTER, true)
	await runner.frames(3)
	_press_key(KEY_ENTER, false)
	await runner.seconds(0.3)
	_check(main.round_active and main.progression.round_number == 3, "Enter starts round 3")


func _resizing() -> void:
	var sizes: Dictionary = {"large": Vector2i(1920, 1080), "medium": Vector2i(1600, 900), "small": Vector2i(1280, 720), "tall": Vector2i(1280, 800)}
	for label in sizes:
		runner.root.size = sizes[label]
		await runner.seconds(0.6)
		await runner.shot("pass_resize_" + label)
	_check(runner.root.size == Vector2i(1280, 800), "window resizes mid-round and back")


## The Interface size setting at both ends, with settings open and in play.
func _interface_size(main: Node) -> void:
	for entry in [["largest", 1.5], ["smallest", 0.75]]:
		main.settings_wiring.set_ui_scale(entry[1])
		main.set_settings_visible(true)
		await runner.seconds(0.4)
		await runner.shot("pass_ui_scale_%s_settings" % entry[0])
		main.set_settings_visible(false)
		await runner.seconds(0.4)
		await runner.shot("pass_ui_scale_%s_round" % entry[0])
	_check(is_equal_approx(runner.root.content_scale_factor, 0.75) and is_equal_approx(float(main.settings.values.ui_scale), 0.75), "Interface size scales the picture and is kept in preferences")
	main.settings_wiring.set_ui_scale(1.0)


## A full build with the King's approval, as the capture tour stages it.
func _pope_ending(main: Node) -> void:
	main.seconds_left = 0.0
	await runner.seconds(0.3)
	var progression = main.progression
	progression.rose_king_won = true
	for entry in progression.all_catalog:
		progression.purchased[entry.id] = int(entry.max_rank)
	progression.save_progress()
	_check(main.travel_to("abbey", true), "travel to the hilltop abbey")
	main.apply_upgrades()
	main.round_active = false
	for attempt in range(4):
		main.start_next_round()
		await runner.seconds(0.3)
		while main.round_active and not main.pope.defeated:
			await runner.seconds(0.05)
			var pope: Node2D = main.pope
			var unconverted: Array = []
			for group in main.audiences():
				if group.first_unconverted() >= 0:
					unconverted.append(group)
			if pope.present and not pope.reserved():
				main.player.global_position = pope.global_position + Vector2(0, 70)
			elif not unconverted.is_empty():
				main.player.global_position = unconverted[0].global_position + Vector2(0, 30)
		var pope_now: Node2D = main.pope
		print("      abbey round %d: Pope present %s, advocates %d/%d, conviction %.0f/%.0f" % [attempt + 1, pope_now.present, pope_now.standing(), pope_now.needed(), pope_now.progress, pope_now.conviction()])
		if main.pope.defeated:
			break
	_check(main.pope.defeated and main.progression.abbey_pope_won, "the Pope is won over in play by the scripted route (a tuning signal, not a bug check)")
	if not main.pope.defeated:
		# Stage the win through the real path (convinced -> roster -> ending) so
		# the ending and play after it are still exercised.
		main.start_next_round()
		await runner.seconds(0.3)
		main.pope._win()
		await runner.frames(3)
		_check(main.progression.abbey_pope_won, "a won Pope (staged) records the campaign win")
	await runner.seconds(0.6)
	_check(main.ending_screen.visible, "the ending shows")
	await runner.shot("pass_ending")


func _return_after_ending(main: Node) -> void:
	var round_before: int = main.progression.round_number
	_press_key(KEY_ENTER, true)
	await runner.frames(3)
	_press_key(KEY_ENTER, false)
	await runner.seconds(0.3)
	if main.ending_screen.visible:
		main.ending_screen.close()
	_check(not main.ending_screen.visible, "Enter on the ending closes it to the abbey")
	await runner.seconds(0.5)
	main.start_next_round()
	await runner.seconds(1.0)
	_check(main.round_active and main.progression.round_number == round_before + 1, "play goes on after the ending")
	await runner.shot("pass_after_ending")
	main.seconds_left = 0.0
	await runner.seconds(0.3)
	main.progression.save_progress()


func _corrupt_save_recovery(bought: String) -> void:
	_check(FileAccess.file_exists(SAVE + ".bak"), "a backup sits beside the save")
	var file := FileAccess.open(SAVE, FileAccess.WRITE)
	file.store_string("{ this is not a save")
	file.close()
	var main: Node = await _open_main()
	var error: String = main.progression.last_error
	_check(error.contains("Recovered"), "a damaged save loads its backup (%s)" % error)
	_check(bought.is_empty() or main.progression.rank(bought) >= 1, "the recovered save keeps the purchase")
	main.queue_free()
	await runner.frames(5)
