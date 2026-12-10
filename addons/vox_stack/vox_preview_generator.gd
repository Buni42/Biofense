@tool
extends EditorResourcePreviewGenerator
## FileSystem dock thumbnail for imported .vox files: the model seen at 45 degrees.

func _handles(type: String) -> bool:
	return type == "Resource"

func _generate(resource: Resource, size: Vector2i, _metadata: Dictionary) -> Texture2D:
	if not resource is VoxStack or resource.slices == null:
		return null
	var strip: Image = resource.slices.get_image()
	var view: Image = VoxStackRenderer.prerender(strip, resource.layer_count, 8, 0.5, 1.0, 1, 2).image
	var scale := minf(float(size.x) / view.get_width(), float(size.y) / view.get_height())
	var target := Vector2i(maxi(1, int(view.get_width() * scale)), maxi(1, int(view.get_height() * scale)))
	view.resize(target.x, target.y, Image.INTERPOLATE_NEAREST)
	var canvas := Image.create_empty(size.x, size.y, false, Image.FORMAT_RGBA8)
	canvas.blit_rect(view, Rect2i(Vector2i.ZERO, target), (size - target) / 2)
	return ImageTexture.create_from_image(canvas)
