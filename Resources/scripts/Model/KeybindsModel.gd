class_name KeybindsModel
extends RefCounted
## MODEL: which key triggers which input action. Knows nothing about the InputMap, nodes or files:
## InputBindings (input layer) applies it to the InputMap, the composition root reads and writes the file.

signal bind_changed(action: String)

const SECTION := "keybinds"

## action name -> keycode (int), or null when the action has no key
var binds := {}

func assign(action: String, keycode) -> void:
	binds[action] = keycode
	bind_changed.emit(action)
	# a key triggers one action only: take it away from the others
	if keycode == null:
		return
	for other in binds.keys():
		if other != action and binds[other] == keycode:
			binds[other] = null
			bind_changed.emit(other)

## An independent copy to edit; copy_from() commits it back.
func duplicate_model() -> KeybindsModel:
	var copy := KeybindsModel.new()
	copy.binds = binds.duplicate()
	return copy

func copy_from(other: KeybindsModel) -> void:
	binds = other.binds.duplicate()
	for action in binds.keys():
		bind_changed.emit(action)

# --- config file data ---

func read_config(config: ConfigFile) -> void:
	binds.clear()
	for action in config.get_section_keys(SECTION):
		var value = config.get_value(SECTION, action)
		binds[action] = value if str(value) != "" else null

func write_config(config: ConfigFile) -> void:
	for action in binds.keys():
		config.set_value(SECTION, action, binds[action] if binds[action] != null else "")
