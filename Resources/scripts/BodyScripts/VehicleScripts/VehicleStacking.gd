@tool
extends Sprite2D

@export var show_sprites: bool = false: set = set_show_sprites
@export var rotate_sprites: bool = false: set = set_rotate_sprites
var _nextsprite = null
var CameraRotation = 0
var up_vector = Vector2(cos(CameraRotation - PI/2), sin(CameraRotation - PI/2))

func _ready():
# warning-ignore:narrowing_conversion
	z_index = -position.dot(up_vector)
	render_sprites()


func set_show_sprites(_show_sprites):
	show_sprites = _show_sprites
	if show_sprites:
		render_sprites()
	else:
		clear_sprites()


func SetRotation(_rotation):
	for sprite in get_children():
		sprite.rotation = _rotation


func set_rotate_sprites(_rotate_sprites):
	rotate_sprites = _rotate_sprites



func clear_sprites():
	for sprite in get_children():
		sprite.queue_free()


func render_sprites():
	clear_sprites()
	for i in range(0, vframes):
		_nextsprite = Sprite2D.new()
		_nextsprite.texture = texture
		_nextsprite.vframes = vframes
		_nextsprite.frame = i
		_nextsprite.position.y = -i
		call_deferred("add_child", _nextsprite)

