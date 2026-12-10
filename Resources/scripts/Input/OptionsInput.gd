class_name OptionsInput
extends Node
## INPUT: turns the options screen's toggles, save button, key-rebind buttons and the "return" key into intents.
## Holds no settings and draws nothing; the options screen decides what an intent does.

signal fullscreen_set(value: bool)
signal vsync_set(value: bool)
signal show_fps_set(value: bool)
signal key_assigned(action: String, keycode: int)
## the player started or stopped choosing a key for an action (the view shows "press key")
signal key_capture_changed(action: String, capturing: bool)
signal save_keybinds_requested
signal close_requested

var _capturing_action := ""

func bind(view: OptionsView) -> void:
	view.fullscreen_button.pressed.connect(func(): fullscreen_set.emit(view.fullscreen_button.button_pressed))
	view.vsync_button.pressed.connect(func(): vsync_set.emit(view.vsync_button.button_pressed))
	view.show_fps_button.pressed.connect(func(): show_fps_set.emit(view.show_fps_button.button_pressed))
	view.save_button.pressed.connect(save_keybinds_requested.emit)
	for action in view.key_buttons.keys():
		view.key_buttons[action].toggled.connect(_on_key_button_toggled.bind(action))

func _on_key_button_toggled(pressed: bool, action: String) -> void:
	if pressed:
		_capturing_action = action
		key_capture_changed.emit(action, true)

func _input(event: InputEvent) -> void:
	if _capturing_action != "":
		_capture(event)
		return
	if event.is_action_pressed("return"):
		close_requested.emit()

func _capture(event: InputEvent) -> void:
	var action := _capturing_action
	if event is InputEventKey and event.pressed:
		_capturing_action = ""
		get_viewport().set_input_as_handled() # the key is for the action, not for "return"
		key_assigned.emit(action, event.keycode)
		key_capture_changed.emit(action, false)
	elif event is InputEventMouseButton and event.pressed:
		_capturing_action = ""
		key_capture_changed.emit(action, false)
