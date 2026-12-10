class_name TowerModel
extends RefCounted
## MODEL: one built tower's stats, facing, targeting rule and rate of fire.
## The tower node senses enemies and draws; it asks this model what to do.

const FACINGS := 4

var type: String
var damage: float
var fire_interval: float
var facing: int
var _cooldown := 0.0

func _init(p_type: String, p_facing: int = 0) -> void:
	var data: Dictionary = GameConfig.TOWERS[p_type]
	type = p_type
	damage = data["damage"]
	fire_interval = data["rof"]
	facing = p_facing

static func next_facing(p_facing: int) -> int:
	return (p_facing + 1) % FACINGS

## Index of the enemy to shoot at: the one farthest from the tower (original targeting rule).
func pick_target(tower_position: Vector2, enemy_positions: Array) -> int:
	var best := -1
	var best_distance := -1.0
	for i in enemy_positions.size():
		var distance: float = tower_position.distance_to(enemy_positions[i])
		if distance > best_distance:
			best_distance = distance
			best = i
	return best

func tick(delta: float) -> void:
	_cooldown = maxf(0.0, _cooldown - delta)

## True when the tower may fire now; starts the reload.
func try_fire() -> bool:
	if _cooldown > 0.0:
		return false
	_cooldown = fire_interval
	return true
