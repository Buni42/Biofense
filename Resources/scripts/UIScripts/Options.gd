extends Control

# save and load data
@export var GameSaveClass: Script
@export var debugInterface: PackedScene
var saved_vars = ["fullscreen_check", "vsync_check", "show_fps_check"]
var vsync := false
var fullscreen := false
var show_fps := false

@onready var buttoncontainer = get_node("TabContainer/controls")
@onready var button_script = load("res://Resources/scripts/UIScripts/keybindings_button.gd")

var buttons = {}
var keybinds

func _ready() -> void:
	loadOptions()
	keybinds = Global.keybinds.duplicate()
	for keys in keybinds.keys():
		var hbox = HBoxContainer.new()
		var label = Label.new()
		var button = Button.new()
		
		hbox.set_h_size_flags(Control.SIZE_EXPAND_FILL)
		label.set_h_size_flags(Control.SIZE_EXPAND_FILL)
		button.set_h_size_flags(Control.SIZE_EXPAND_FILL)
		
		label.text = keys
		
		var button_val = keybinds[keys]
		
		if button_val != null:
			button.text = OS.get_keycode_string(button_val)
		else:
			button.text = "unassigned"
		
		button.set_script(button_script)
		button.key = keys
		button.value = button_val
		button.options = self
		button.toggle_mode = true
		button.focus_mode = Control.FOCUS_NONE

		
		hbox.add_child(label)
		hbox.add_child(button)
		$TabContainer/controls/Control.add_sibling(hbox)
		buttons[keys] = button


func change_bind(key, value):
	keybinds[key] = value
	for i in keybinds.keys():
		if i != key and value != null and keybinds[i] == value:
			keybinds[i] = null
			buttons[i].value = null
			buttons[i].text = "Unassigned"


func save() -> void:
	Global.keybinds = keybinds.duplicate()
	Global.set_keybinds()
	Global.write_config()


func _input(event: InputEvent) -> void:
	if event.is_action_pressed("return"):
		saveOptions()
		self.queue_free()
		get_tree().paused = false

func _process(_delta: float) -> void:
	get_window().mode = Window.MODE_EXCLUSIVE_FULLSCREEN if (fullscreen) else Window.MODE_WINDOWED
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_ENABLED if (vsync) else DisplayServer.VSYNC_DISABLED)
#	get_parent().get_child(1).visible = show_fps

func _on_fullscreen_pressed() -> void:
	if $TabContainer/video/VBoxContainer/HBoxContainer/fullscreen.button_pressed:
		fullscreen = true
	else:
		fullscreen = false
	get_window().mode = Window.MODE_EXCLUSIVE_FULLSCREEN if (fullscreen) else Window.MODE_WINDOWED

func _on_vsync_pressed() -> void:
	if $TabContainer/video/VBoxContainer/HBoxContainer2/vsync.button_pressed:
		vsync = true
	else:
		vsync = false
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_ENABLED if (vsync	) else DisplayServer.VSYNC_DISABLED)

func add_debugInterface():
	GameData.sceneswitcher.get_node("DebugInterface").get_node("VBoxContainer").show()

func remove_debugInterface():
	GameData.sceneswitcher.get_node("DebugInterface").get_node("VBoxContainer").hide()

func _on_showfps_pressed() -> void:
	if $TabContainer/video/VBoxContainer/HBoxContainer3/showfps.button_pressed:
		show_fps = true
	else:
		show_fps = false
	if show_fps:
		add_debugInterface()
	else:
		remove_debugInterface()


func verifySave(options_save):
	for vars in saved_vars:
		if options_save.get(vars) == null:
			return false
	return true

func saveOptions():
	var new_save = GameSaveClass.new()
	new_save.fullscreen_check = fullscreen
	new_save.vsync_check = vsync
	new_save.show_fps_check = show_fps
	DirAccess.make_dir_recursive_absolute("user://saves/")
	ResourceSaver.save(new_save, "user://saves/options_save.tres")
 
func loadOptions():
	if not FileAccess.file_exists("user://saves/options_save.tres"):
		return false
	var options_save = load("user://saves/options_save.tres")
	if not verifySave(options_save):
		return false
	fullscreen = options_save.fullscreen_check
	vsync = options_save.vsync_check
	show_fps = options_save.show_fps_check
	$TabContainer/video/VBoxContainer/HBoxContainer/fullscreen.button_pressed = fullscreen
	$TabContainer/video/VBoxContainer/HBoxContainer2/vsync.button_pressed = vsync
	$TabContainer/video/VBoxContainer/HBoxContainer3/showfps.button_pressed = show_fps


