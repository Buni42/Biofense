class_name MenuInput
extends Node
## INPUT: turns the button presses of the main menu, pause screen and death screen into intents.
## Holds no game state and draws nothing; the composition root (SceneSwitcher, GameScene) decides what an intent does.

signal play_requested
signal new_game_requested
signal options_requested
signal quit_requested
signal resume_requested
signal main_menu_requested

func bind_main_menu(menu: MainMenu) -> void:
	menu.play.pressed.connect(play_requested.emit)
	menu.newg.pressed.connect(new_game_requested.emit)
	menu.options.pressed.connect(options_requested.emit)
	menu.quit.pressed.connect(quit_requested.emit)

func bind_pause_screen(screen: PauseScreen) -> void:
	screen.continue_button.pressed.connect(resume_requested.emit)
	screen.options_button.pressed.connect(options_requested.emit)
	screen.exit_button.pressed.connect(main_menu_requested.emit)

func bind_death_screen(screen: DeathScreen) -> void:
	screen.main_menu_button.pressed.connect(main_menu_requested.emit)

## Where the pointer is on screen right now (for effects that start at the click).
func pointer_position() -> Vector2:
	return get_viewport().get_mouse_position()
