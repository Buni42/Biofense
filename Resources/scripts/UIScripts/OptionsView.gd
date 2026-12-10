class_name OptionsView
extends TabContainer
## VISUALIZATION: the tabs of the options screen. Shows OptionsModel and KeybindsModel through their signals,
## applies the video options to the window, and never changes a model. Clicks and keys are read by OptionsInput.

@onready var fullscreen_button: BaseButton = $video/VBoxContainer/HBoxContainer/fullscreen
@onready var vsync_button: BaseButton = $video/VBoxContainer/HBoxContainer2/vsync
@onready var show_fps_button: BaseButton = $video/VBoxContainer/HBoxContainer3/showfps
@onready var save_button: BaseButton = $controls/Control2/SaveButton

## action name -> the button that shows (and, through OptionsInput, rebinds) its key
var key_buttons := {}

var _options: OptionsModel
var _keybinds: KeybindsModel

func bind(options: OptionsModel, keybinds: KeybindsModel) -> void:
	_options = options
	_keybinds = keybinds
	_build_key_rows()
	options.changed.connect(_on_options_changed)
	keybinds.bind_changed.connect(_show_key)
	_on_options_changed()

func _build_key_rows() -> void:
	for action in _keybinds.binds.keys():
		var row := HBoxContainer.new()
		var label := Label.new()
		var button := Button.new()
		row.set_h_size_flags(Control.SIZE_EXPAND_FILL)
		label.set_h_size_flags(Control.SIZE_EXPAND_FILL)
		button.set_h_size_flags(Control.SIZE_EXPAND_FILL)
		button.toggle_mode = true
		button.focus_mode = Control.FOCUS_NONE
		label.text = action
		row.add_child(label)
		row.add_child(button)
		$controls/Control.add_sibling(row)
		key_buttons[action] = button
		_show_key(action)

func _show_key(action: String) -> void:
	var keycode = _keybinds.binds[action]
	key_buttons[action].text = OS.get_keycode_string(keycode) if keycode != null else "unassigned"

## While the player picks a key for an action the button asks for it; afterwards it shows the key again.
func show_key_capture(action: String, capturing: bool) -> void:
	if capturing:
		key_buttons[action].text = "press key"
	else:
		key_buttons[action].button_pressed = false
		_show_key(action)

func _on_options_changed() -> void:
	fullscreen_button.button_pressed = _options.fullscreen
	vsync_button.button_pressed = _options.vsync
	show_fps_button.button_pressed = _options.show_fps
	get_window().mode = Window.MODE_EXCLUSIVE_FULLSCREEN if _options.fullscreen else Window.MODE_WINDOWED
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_ENABLED if _options.vsync else DisplayServer.VSYNC_DISABLED)
