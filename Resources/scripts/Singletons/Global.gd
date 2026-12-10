extends Node
## Key bindings: loads them from the config file into a KeybindsModel (model) and puts them on the
## InputMap (InputBindings, input layer). OptionsScreen edits a copy and hands it back with commit_keybinds().

var keybinds := KeybindsModel.new()

func _ready() -> void:
	var config := ConfigFile.new()
	if config.load(GameConfig.KEYBINDS_PATH) != OK:
		push_error("CONFIG file not found")
		get_tree().quit()
		return
	keybinds.read_config(config)
	InputBindings.apply(keybinds)

## Makes the edited bindings the real ones: used right away and kept in the config file.
func commit_keybinds(edited: KeybindsModel) -> void:
	keybinds.copy_from(edited)
	InputBindings.apply(keybinds)
	var config := ConfigFile.new()
	config.load(GameConfig.KEYBINDS_PATH)
	keybinds.write_config(config)
	config.save(GameConfig.KEYBINDS_PATH)
