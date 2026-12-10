class_name VoxStackRenderer
extends RefCounted
## Turns a voxel model into sprite-stack images. Pure image code: no nodes, no editor API.
##
## Slice strip: one image, slice_size.x wide and slice_size.y * layers tall.
## Frame i (vframes) is layer z = i, bottom layer first - the same layout SpriteStacking.gd draws.
## Image x = voxel x, image row = (size.y - 1 - voxel y), so MagicaVoxel's +y points up in the image.

## yaw_steps: turn the model 0/1/2/3 x 90 degrees around the vertical axis before slicing.
static func build_slice_strip(model: Dictionary, palette: Array, yaw_steps: int = 0, flip_x: bool = false) -> Image:
	var size: Vector3i = model.size
	var w := size.x if yaw_steps % 2 == 0 else size.y
	var h := size.y if yaw_steps % 2 == 0 else size.x
	var image := Image.create_empty(w, h * size.z, false, Image.FORMAT_RGBA8)
	var voxels: PackedByteArray = model.voxels
	for i in range(0, voxels.size(), 4):
		var x := voxels[i]
		var y := voxels[i + 1]
		var z := voxels[i + 2]
		var c: Color = palette[voxels[i + 3]]
		# image coordinates before turning: column x, row (size.y - 1 - y)
		var col := x
		var row := size.y - 1 - y
		match yaw_steps % 4:
			1: # 90 degrees clockwise
				var t := col
				col = size.y - 1 - row
				row = t
			2:
				col = size.x - 1 - col
				row = size.y - 1 - row
			3:
				var t := col
				col = row
				row = size.x - 1 - t
		if flip_x:
			col = w - 1 - col
		image.set_pixel(col, z * h + row, c)
	return image

## Bakes `directions` views of a stack into one horizontal sheet (hframes = directions).
## Each frame is what SpriteStacking.gd would draw at stack_rotation = k * TAU / directions
## with the given ground_squash and layer_height (in source pixels).
## supersample: the sheet is drawn that many times larger than the source pixels, so squashing
## (e.g. 0.5) and rotating do not drop thin rows of voxels; show it at scale 1 / supersample.
## only_direction >= 0 renders just that view into a one-frame sheet (thumbnails).
## Returns {"image": Image, "frame_size": Vector2i, "offset": Vector2}; offset (in sheet pixels)
## puts the ground (bottom layer) on the node origin like the live stack does.
static func prerender(strip: Image, layers: int, directions: int, ground_squash: float, layer_height: float = 1.0, only_direction: int = -1, supersample: int = 2) -> Dictionary:
	var k := float(maxi(supersample, 1))
	var slice_w := strip.get_width()
	var slice_h := strip.get_height() / layers
	var diag := ceilf(sqrt(slice_w * slice_w + slice_h * slice_h)) + 2.0
	var frame_w := int(ceil(diag * k))
	var foot_h := int(ceil(diag * ground_squash * k)) + 2
	var frame_h := foot_h + int(ceil((layers - 1) * layer_height * k))
	var frames := directions if only_direction < 0 else 1
	var sheet := Image.create_empty(frame_w * frames, frame_h, false, Image.FORMAT_RGBA8)
	var half := Vector2(slice_w, slice_h) / 2.0
	for d in directions:
		if only_direction >= 0 and d != only_direction:
			continue
		var out_frame := d if only_direction < 0 else 0
		var angle := d * TAU / directions
		var cs := cos(angle)
		var sn := sin(angle)
		for layer in layers:
			# center of this layer's footprint inside the frame (sheet pixels)
			var cx := frame_w / 2.0
			var cy := frame_h - foot_h / 2.0 - layer * layer_height * k
			var y0 := int(floor(cy - foot_h / 2.0))
			for py in range(maxi(y0, 0), mini(y0 + foot_h + 1, frame_h)):
				for px in frame_w:
					# screen = squash(rotate(local)) -> local = rotate(-a, unsquash(screen))
					var u := (px + 0.5 - cx) / k
					var v := (py + 0.5 - cy) / (k * ground_squash)
					var sx := int(floor(u * cs + v * sn + half.x))
					var sy := int(floor(-u * sn + v * cs + half.y))
					if sx < 0 or sy < 0 or sx >= slice_w or sy >= slice_h:
						continue
					var c := strip.get_pixel(sx, layer * slice_h + sy)
					if c.a > 0.0:
						sheet.set_pixel(out_frame * frame_w + px, py, c)
	var ground_center_y := frame_h - foot_h / 2.0
	var offset := Vector2(0, frame_h / 2.0 - ground_center_y)
	return {"image": sheet, "frame_size": Vector2i(frame_w, frame_h), "offset": offset}
