@tool
class_name VoxStack
extends Resource
## An imported MagicaVoxel model, ready for SpriteStacking.gd.

## all layers stacked vertically (vframes = layer_count), bottom layer first
@export var slices: Texture2D
@export var layer_count: int = 0
@export var slice_size: Vector2i = Vector2i.ZERO
## optional pre-rendered views (hframes = directions); null when directions was 0 on import
@export var prerendered: Texture2D
@export var directions: int = 0
## ground_squash the views were baked with
@export var prerender_squash: float = 1.0
## Sprite2D offset (sheet pixels) that puts the model's ground on the node origin
@export var prerender_offset: Vector2 = Vector2.ZERO
## the sheet is this many times larger than the source pixels; draw it at scale 1 / supersample
@export var prerender_supersample: int = 1
