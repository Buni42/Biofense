@tool
extends EditorImportPlugin
## Imports a MagicaVoxel .vox file as a VoxStack resource.
## Re-imports automatically when the .vox file changes (e.g. after saving in MagicaVoxel).

func _get_importer_name() -> String:
	return "biofense.vox_stack"

func _get_visible_name() -> String:
	return "VoxStack (sprite stack)"

func _get_recognized_extensions() -> PackedStringArray:
	return PackedStringArray(["vox"])

func _get_save_extension() -> String:
	return "res"

func _get_resource_type() -> String:
	return "Resource"

func _get_priority() -> float:
	return 1.0

func _get_import_order() -> int:
	return 0

func _get_preset_count() -> int:
	return 1

func _get_preset_name(_preset_index: int) -> String:
	return "Default"

func _can_import_threaded() -> bool:
	return false

func _get_import_options(_path: String, _preset_index: int) -> Array[Dictionary]:
	return [
		{"name": "model_index", "default_value": 0,
			"property_hint": PROPERTY_HINT_RANGE, "hint_string": "0,255,1"},
		{"name": "turn", "default_value": 0,
			"property_hint": PROPERTY_HINT_ENUM, "hint_string": "0 degrees,90 degrees,180 degrees,270 degrees"},
		{"name": "flip_x", "default_value": false},
		{"name": "prerender/directions", "default_value": 0,
			"property_hint": PROPERTY_HINT_ENUM, "hint_string": "Off:0,8:8,16:16,32:32"},
		{"name": "prerender/ground_squash", "default_value": 0.5,
			"property_hint": PROPERTY_HINT_RANGE, "hint_string": "0.1,1.0,0.05"},
		{"name": "prerender/layer_height", "default_value": 1.0,
			"property_hint": PROPERTY_HINT_RANGE, "hint_string": "0.25,4.0,0.25"},
		# higher = sharper views and no lost rows when squashed, but slower import and bigger textures
		{"name": "prerender/supersample", "default_value": 2,
			"property_hint": PROPERTY_HINT_RANGE, "hint_string": "1,8,1"},
	]

func _get_option_visibility(_path: String, option_name: StringName, options: Dictionary) -> bool:
	if option_name in [&"prerender/ground_squash", &"prerender/layer_height", &"prerender/supersample"]:
		return options.get("prerender/directions", 0) > 0
	return true

func _import(source_file: String, save_path: String, options: Dictionary, _platform_variants: Array[String], _gen_files: Array[String]) -> Error:
	var bytes := FileAccess.get_file_as_bytes(source_file)
	if bytes.is_empty():
		push_error("VoxStack: cannot read " + source_file)
		return ERR_CANT_OPEN
	var vox := VoxParser.parse(bytes)
	if vox.error != "":
		push_error("VoxStack: %s: %s" % [source_file, vox.error])
		return ERR_PARSE_ERROR
	var index: int = options.model_index
	if index >= vox.models.size():
		push_error("VoxStack: %s has %d model(s), model_index %d does not exist" % [source_file, vox.models.size(), index])
		return ERR_INVALID_PARAMETER
	if vox.models.size() > 1:
		print("VoxStack: %s has %d models, importing model %d (set model_index to pick another)" % [source_file, vox.models.size(), index])

	var model: Dictionary = vox.models[index]
	var strip := VoxStackRenderer.build_slice_strip(model, vox.palette, options.turn, options.flip_x)
	var stack := VoxStack.new()
	stack.layer_count = model.size.z
	stack.slice_size = Vector2i(strip.get_width(), strip.get_height() / model.size.z)
	stack.slices = ImageTexture.create_from_image(strip)

	var directions: int = options["prerender/directions"]
	if directions > 0:
		var baked := VoxStackRenderer.prerender(strip, stack.layer_count, directions,
			options["prerender/ground_squash"], options["prerender/layer_height"], -1, options["prerender/supersample"])
		stack.prerendered = ImageTexture.create_from_image(baked.image)
		stack.directions = directions
		stack.prerender_squash = options["prerender/ground_squash"]
		stack.prerender_offset = baked.offset
		stack.prerender_supersample = options["prerender/supersample"]

	return ResourceSaver.save(stack, "%s.%s" % [save_path, _get_save_extension()], ResourceSaver.FLAG_COMPRESS)
