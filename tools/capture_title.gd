extends "res://addons/hatchery/testing/title_capture.gd"
## Focused, silent windowed capture of the real startup screen (the toolkit's
## title capture).
## Run with --audio-driver Dummy --script res://tools/capture_title.gd [-- --details].


const CreditsPage = preload("res://addons/hatchery/ui/credits_page.gd")


func window_size() -> Vector2i:
	return Vector2i(1280, 800)


func label() -> String:
	return "title"


## With --details: the question a new game asks over an existing save.
func details() -> void:
	main.title_screen.has_progress = true
	main.title_screen.request_new_game()
	await seconds(0.3)
	await shot("title_new_game")
	main.title_screen._new_game_confirm.hide()
	CreditsPage.open(main.title_screen, null, main.title_screen.CREDIT_LINES)
	await seconds(0.5)
	await shot("credits")
