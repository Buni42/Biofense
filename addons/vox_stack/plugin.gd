@tool
extends EditorPlugin
## Registers the .vox importer and the FileSystem thumbnails.

var _importer: EditorImportPlugin
var _previewer: EditorResourcePreviewGenerator

func _enter_tree() -> void:
	_importer = preload("res://addons/vox_stack/vox_import_plugin.gd").new()
	add_import_plugin(_importer)
	_previewer = preload("res://addons/vox_stack/vox_preview_generator.gd").new()
	EditorInterface.get_resource_previewer().add_preview_generator(_previewer)

func _exit_tree() -> void:
	remove_import_plugin(_importer)
	EditorInterface.get_resource_previewer().remove_preview_generator(_previewer)
	_importer = null
	_previewer = null
