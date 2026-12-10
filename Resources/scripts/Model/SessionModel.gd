class_name SessionModel
extends RefCounted
## MODEL: what the player is doing across screens: which level was chosen and whether the
## main menu offers "new game". Knows nothing about nodes, input or drawing.

signal new_game_changed(value: bool)

## level chosen on the level select (a key of GameConfig.LEVEL_TIERS)
var level_name := ""

## true once a run has ended: the main menu then shows the "new game" button
var new_game := false:
	set(value):
		if value == new_game:
			return
		new_game = value
		new_game_changed.emit(new_game)
