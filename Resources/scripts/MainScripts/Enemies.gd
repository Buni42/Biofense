extends CharacterBody2D
class_name Enemy
## VISUALIZATION + movement for an enemy: walks to the main tower along the navigation map,
## shows hits and death. Health, speed and reward live in its EnemyModel.

var blood = load("res://Scenes/Particles/Bloodstain.tscn")

var model: EnemyModel
var target_position := Vector2.ZERO
var path: PackedVector2Array = PackedVector2Array()
var _last_hit_from := Vector2.ZERO
@onready var navigPath = $navigPath

func setup(p_model: EnemyModel, p_target_position: Vector2) -> void:
	model = p_model
	target_position = p_target_position
	model.died.connect(_on_model_died)

func _physics_process(_delta):
	if model == null:
		return
	navigPath.global_position = Vector2.ZERO
	generate_path()
	navigate()
	move_and_slide()

func navigate(): # Define the next position to go to
	if path.size() > 1:
		velocity = global_position.direction_to(path[1]) * model.speed
		# If reached the destination, remove this point from path array
		if global_position == path[0]:
			path.remove_at(0)

func generate_path():
	# Godot 4: paths come from the NavigationServer map of the world (the floor tile maps)
	path = NavigationServer2D.map_get_path(get_world_2d().navigation_map, global_position, target_position, true)
	navigPath.points = path

## Called by bullets and towers. from_position orients the blood effect.
func hit(damage: float, from_position: Vector2 = global_position) -> void:
	if model == null or model.is_dead():
		return
	$particles/Blood.emitting = true
	_last_hit_from = from_position
	model.take_damage(damage)

func _on_model_died() -> void:
	var blood_instance = blood.instantiate()
	get_parent().add_child(blood_instance)
	blood_instance.global_position = global_position
	blood_instance.rotation = global_position.angle_to(_last_hit_from)
	blood_instance.emitting = true
	queue_free()

func _on_bullet_entered(body: Node) -> void:
	if body is Bullet or body is ShotgunBullet:
		hit(body.damage, body.global_position)
		body.queue_free()
