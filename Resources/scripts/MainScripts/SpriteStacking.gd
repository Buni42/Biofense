@tool
extends Sprite2D
## VISUALIZATION: sprite stacking. Draws every layer of a voxel model as a horizontal slice,
## each slice layer_height pixels above the previous one, to fake a 3D model.
## Turn the model with stack_rotation, never with the node's own rotation:
## rotating the node also rotates the "up" direction, so the stack falls over sideways.
##
## Source of the slices, in order of priority:
##  - stack: a MagicaVoxel .vox file imported by the VoxStack plugin (addons/vox_stack)
##  - texture + vframes: a slice strip image (the original way)
## With a stack that was imported with pre-rendered directions, use_prerendered draws one
## sprite per object instead of one per layer (much cheaper for many enemies / props).

@export var show_sprites: bool = true: set = set_show_sprites
## imported .vox model (drag the .vox file here); overrides texture/vframes
@export var stack: VoxStack: set = set_stack
## draw the baked views of the stack instead of live slices (needs prerender directions on import)
@export var use_prerendered: bool = false: set = set_use_prerendered
## spin the model continuously (decorations, inventory hover)
@export var rotate_sprites: bool = false: set = set_rotate_sprites
## heading of the model in radians (what a vehicle sets when it turns)
@export var stack_rotation: float = 0.0: set = set_stack_rotation
## vertical squash of each slice after it is rotated: 1.0 = top-down, 0.5 = flat on the 2:1 isometric floor
## (pre-rendered views use the squash chosen on import)
@export_range(0.1, 1.0, 0.05) var ground_squash: float = 1.0: set = set_ground_squash
## pixels between two slices (in this node's scale)
@export var layer_height: float = 1.0: set = set_layer_height
## degrees per second when rotate_sprites is on
@export var spin_speed_degrees: float = 57.3
## set z_index from the local y position when the node is ready (turn off to set z_index yourself)
@export var auto_z_index: bool = true
## give every copy its own fixed heading, picked from where it stands (variety for trees and props)
@export var random_heading: bool = false

var _layers: Array[Node2D] = []
var _baked: Sprite2D

func _ready():
	if auto_z_index:
		z_index = int(position.y)
	if random_heading and not Engine.is_editor_hint():
		var rng := RandomNumberGenerator.new()
		rng.seed = hash(Vector2i(global_position.round()))
		stack_rotation = rng.randf() * TAU
	render_sprites()

func set_show_sprites(value: bool) -> void:
	show_sprites = value
	if show_sprites:
		render_sprites()
	else:
		clear_sprites()

func set_stack(value: VoxStack) -> void:
	stack = value
	if is_inside_tree():
		render_sprites()

func set_use_prerendered(value: bool) -> void:
	use_prerendered = value
	if is_inside_tree():
		render_sprites()

func set_rotate_sprites(value: bool) -> void:
	var was_rotating = rotate_sprites
	rotate_sprites = value
	if was_rotating and not rotate_sprites:
		set_stack_rotation(0.0) # back to the default heading when spinning stops (as before)

func set_stack_rotation(value: float) -> void:
	stack_rotation = value
	if _baked != null:
		_baked.frame = posmod(roundi(stack_rotation / (TAU / stack.directions)), stack.directions)
	for layer in _layers:
		if is_instance_valid(layer) and layer.get_child_count() > 0:
			layer.get_child(0).rotation = stack_rotation

func set_ground_squash(value: float) -> void:
	ground_squash = value
	for layer in _layers:
		if is_instance_valid(layer):
			layer.scale = Vector2(1.0, ground_squash)

func set_layer_height(value: float) -> void:
	layer_height = value
	for i in _layers.size():
		if is_instance_valid(_layers[i]):
			_layers[i].position = Vector2(0, -i * layer_height)

func _physics_process(delta):
	if rotate_sprites:
		set_stack_rotation(stack_rotation + deg_to_rad(spin_speed_degrees) * delta)

func clear_sprites():
	for layer in _layers:
		if is_instance_valid(layer):
			layer.queue_free()
	_layers.clear()
	if is_instance_valid(_baked):
		_baked.queue_free()
	_baked = null

func _uses_prerendered() -> bool:
	return use_prerendered and stack != null and stack.prerendered != null and stack.directions > 0

func render_sprites():
	clear_sprites()
	if not show_sprites:
		return
	if _uses_prerendered():
		_baked = Sprite2D.new()
		_baked.texture = stack.prerendered
		_baked.hframes = stack.directions
		_baked.offset = stack.prerender_offset
		_baked.scale = Vector2.ONE / maxi(stack.prerender_supersample, 1)
		call_deferred("add_child", _baked)
		set_stack_rotation(stack_rotation)
		return
	var source: Texture2D = stack.slices if stack != null else texture
	var layer_count: int = stack.layer_count if stack != null else vframes
	if source == null:
		return
	for i in range(0, layer_count):
		# layer = squashes the slice onto the floor plane, slice = the rotated image
		var layer := Node2D.new()
		layer.position = Vector2(0, -i * layer_height)
		layer.scale = Vector2(1.0, ground_squash)
		var slice := Sprite2D.new()
		slice.texture = source
		slice.vframes = layer_count
		slice.hframes = 1 if stack != null else hframes
		slice.frame = i
		slice.rotation = stack_rotation
		layer.add_child(slice)
		_layers.append(layer)
		call_deferred("add_child", layer)
