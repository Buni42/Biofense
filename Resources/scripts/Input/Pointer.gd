class_name Pointer
extends RefCounted
## INPUT: where the mouse pointer is.

## The pointer position in the world of the node's canvas (what Node2D.get_global_mouse_position() gives).
static func world_position(node: Node) -> Vector2:
	var viewport := node.get_viewport()
	return viewport.get_canvas_transform().affine_inverse() * viewport.get_mouse_position()
