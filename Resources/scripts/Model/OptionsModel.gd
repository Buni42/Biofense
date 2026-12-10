class_name OptionsModel
extends RefCounted
## MODEL: the video options (fullscreen, vsync, fps counter).
## Applying them to the window and the fps counter is the views' job: they listen to "changed".
## Reading and writing the save file is the composition root's job; this only fills a save Resource.

signal changed

var fullscreen := false
var vsync := false
var show_fps := false

func set_fullscreen(value: bool) -> void:
	if value != fullscreen:
		fullscreen = value
		changed.emit()

func set_vsync(value: bool) -> void:
	if value != vsync:
		vsync = value
		changed.emit()

func set_show_fps(value: bool) -> void:
	if value != show_fps:
		show_fps = value
		changed.emit()

# --- save data ---

func write_save(save: Resource) -> void:
	save.fullscreen_check = fullscreen
	save.vsync_check = vsync
	save.show_fps_check = show_fps

## Loads the values of a save. Returns false (and changes nothing) if the save is missing a value.
func read_save(save: Resource) -> bool:
	if save == null:
		return false
	for property in ["fullscreen_check", "vsync_check", "show_fps_check"]:
		if save.get(property) == null:
			return false
	fullscreen = save.fullscreen_check
	vsync = save.vsync_check
	show_fps = save.show_fps_check
	changed.emit()
	return true
