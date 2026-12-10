extends Sprite2D

class_name paint

var surface_image : Image = Image.new()
var surface_texture : ImageTexture = ImageTexture.new()
var blood_texture : ImageTexture = ImageTexture.new()
var blood_image : Image = Image.new()

func _ready() -> void:
	#create our surface image and display it
	surface_image.create(1500,1000,false,Image.FORMAT_RGBAH)
	surface_image.fill(Color(0,0,0,0))
	surface_texture.create_from_image(surface_image)
	
	#We do this once, instead of every single time in blood objects
# warning-ignore:return_value_discarded
	blood_image.load("res://Assets/Particles/BloodArt/blood1.png")
	blood_image.convert(Image.FORMAT_RGBAH)
	blood_texture.create_from_image(blood_image)
	
	texture = surface_texture
	
func draw_blood(draw_pos : Vector2):
	false # surface_image.lock() # TODOConverter3To4, Image no longer requires locking, `false` helps to not break one line if/else, so it can freely be removed # must lock before drawing
	#stamp the blood on to surface
	surface_image.blit_rect(blood_image,Rect2(Vector2(0,0),Vector2(3,3)),draw_pos)
	false # surface_image.unlock() # TODOConverter3To4, Image no longer requires locking, `false` helps to not break one line if/else, so it can freely be removed # unlock the surface again
	pass
	
# warning-ignore:unused_argument
func _physics_process(_delta: float) -> void:
	#Update this surface here, instead of every blood call(better optimised
	surface_texture.create_from_image(surface_image)
	
	#Reset the texture so it's empty again
	if(Input.is_action_just_pressed("ui_accept")):
		surface_image.fill(Color(0,0,0,0))
	
	#Allow drawing with the right mouse button
	if(Input.is_action_pressed("build_cancel")):
		draw_blood(get_global_mouse_position())
