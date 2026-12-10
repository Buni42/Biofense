class_name OptionsScreen
extends Control
## Composition root of the options screen. Connects OptionsInput intents to the models and the models to
## OptionsView, and reads and writes the options file. It is the only script that knows all three layers.
##
## The video options are the app-wide GameData.options. The key bindings are edited on a copy
## and only become the real ones (Global) when the player presses save.

const OptionsSave := preload("res://Resources/scripts/MainScripts/options_save.gd")

signal closed

@onready var view: OptionsView = $TabContainer

var _keybinds: KeybindsModel

func _ready() -> void:
	var options := GameData.options
	_load_options(options)
	_keybinds = Global.keybinds.duplicate_model()

	# model -> visualization
	view.bind(options, _keybinds)

	# input -> model
	var input := OptionsInput.new()
	add_child(input)
	input.bind(view)
	input.fullscreen_set.connect(options.set_fullscreen)
	input.vsync_set.connect(options.set_vsync)
	input.show_fps_set.connect(options.set_show_fps)
	input.key_assigned.connect(_keybinds.assign)
	input.save_keybinds_requested.connect(_save_keybinds)
	input.close_requested.connect(_close)

	# input -> visualization (feedback while a key is being chosen)
	input.key_capture_changed.connect(view.show_key_capture)

func _save_keybinds() -> void:
	Global.commit_keybinds(_keybinds)

func _close() -> void:
	_save_options(GameData.options)
	closed.emit()
	queue_free()

# --- options file (the model provides the data, this reads and writes the file) ---

func _load_options(options: OptionsModel) -> void:
	if not FileAccess.file_exists(GameConfig.OPTIONS_SAVE_PATH):
		return
	options.read_save(load(GameConfig.OPTIONS_SAVE_PATH))

func _save_options(options: OptionsModel) -> void:
	var save := OptionsSave.new()
	options.write_save(save)
	DirAccess.make_dir_recursive_absolute(GameConfig.SAVE_DIR)
	ResourceSaver.save(save, GameConfig.OPTIONS_SAVE_PATH)
