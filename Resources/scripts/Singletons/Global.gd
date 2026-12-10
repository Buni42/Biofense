extends Node

var path = "res://Resources/Config/keybinds.ini"
var configfile

var keybinds = {}

func _ready() -> void:
	configfile = ConfigFile.new()
	if configfile.load(path) == OK:
		for key in configfile.get_section_keys("keybinds"):
			var key_value = configfile.get_value("keybinds", key)
			
			if str(key_value) != "":
				keybinds[key] = key_value
			else:
				keybinds[key] = null

	else:
		push_error("CONFIG file not found")
		get_tree().quit()
	
	set_keybinds() 

func set_keybinds():
	for key in keybinds.keys():
		var key_val = keybinds[key]
		var actionlist = InputMap.action_get_events(key)
		
		if !actionlist.is_empty():
			InputMap.action_erase_event(key, actionlist[0])
		
		if key_val != null:
			var new_key = InputEventKey.new()
			new_key.set("keycode", key_val)
			InputMap.action_add_event(key, new_key)
		

func write_config():
	for key in keybinds.keys():
		var key_val = keybinds[key]
		if key_val != null:
			configfile.set_value("keybinds", key, key_val)
		else:
			configfile.set_value("keybinds", key, "")
		configfile.save(path)

