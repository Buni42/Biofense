extends Button

var key
var value
var options

var input_ready = false

func _toggled(button_pressed: bool) -> void:
	if button_pressed:
		input_ready = true
		set_text("press key")

func _input(event: InputEvent) -> void:
	if input_ready:
		if event is InputEventKey:
			value = event.keycode
			text = OS.get_keycode_string(value)
			options.change_bind(key, value)
			button_pressed = false
			input_ready = false
		if event is InputEventMouseButton:
			if value != null:
				text = OS.get_keycode_string(value)
			else:
				text = "unassigned"
			button_pressed = false
			input_ready = false
