extends Node2D
## VISUALIZATION + sensing for a tower: shows the sprite/range and keeps track of enemies in range.
## Decisions (target, rate of fire, damage) come from its TowerModel. Not built = build preview.

signal fire(bullet_scene: PackedScene, target: Vector2, origin: Vector2, damage: float)

@export var bullet: PackedScene
## turn the range (indicator + detection area) to the tower's facing; off for round ranges (Tesla)
@export var range_follows_facing := true

## Screen directions of the 4 facings along the 2:1 isometric floor:
## 0 = down-right, 1 = up-right, 2 = up-left, 3 = down-left
const ISO_FACING_DIRECTIONS := [Vector2(2, 1), Vector2(2, -1), Vector2(-2, -1), Vector2(-2, 1)]

var _range_scale := Vector2.ZERO

var model: TowerModel
var built := false
var enemy_array := []

## Turns this node into a built tower driven by p_model.
func setup(p_model: TowerModel) -> void:
	model = p_model
	built = true
	show_facing(model.facing)

## Shows one of the 4 facings (used by built towers and by the build preview).
func show_facing(facing: int) -> void:
	get_node("Sprite2D").set_frame(facing)
	apply_range_facing(facing)

static func facing_direction(facing: int) -> Vector2:
	return ISO_FACING_DIRECTIONS[facing].normalized()

## Lays the range along the isometric tiles: its length follows the facing direction and its
## width follows the other tile direction, so it is a parallelogram that matches the floor grid.
func apply_range_facing(facing: int) -> void:
	if not range_follows_facing:
		return
	var range_node: Node2D = get_node("tower_range")
	if _range_scale == Vector2.ZERO:
		_range_scale = range_node.scale # the size set in the scene
	var along := facing_direction(facing)
	var across := facing_direction((facing + 1) % 4)
	range_node.transform = Transform2D(along * _range_scale.x, across * _range_scale.y, range_node.position)

func _physics_process(delta: float) -> void:
	if not built:
		return
	model.tick(delta)
	var target = select_enemy()
	if target == null:
		return
	aim_at(target.global_position, delta)
	if model.try_fire():
		fire.emit(bullet, target.global_position, bullet_origin(), model.damage)

## Turns the turret toward the target (towers with a fixed sprite don't turn).
func aim_at(_target_position: Vector2, _delta: float) -> void:
	pass

## Where bullets start: the BulletSpawn marker if the scene has one.
func bullet_origin() -> Vector2:
	return $BulletSpawn.global_position if has_node("BulletSpawn") else global_position

func select_enemy():
	enemy_array = enemy_array.filter(func(e): return is_instance_valid(e) and not e.is_queued_for_deletion())
	if enemy_array.is_empty():
		return null
	var positions = enemy_array.map(func(e): return e.global_position)
	return enemy_array[model.pick_target(global_position, positions)]

func _on_EnemyDetectionArea_body_entered(body: Node) -> void:
	if body is Enemy and not enemy_array.has(body):
		enemy_array.append(body)

func _on_EnemyDetectionArea_body_exited(body: Node) -> void:
	enemy_array.erase(body)
