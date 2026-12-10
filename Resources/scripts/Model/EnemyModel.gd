class_name EnemyModel
extends RefCounted
## MODEL: one enemy's stats and health. The Enemy node moves and draws it.

signal died

var type: String
var hp: float
var speed: float
var reward: float
var damage: int
var damage_interval: float
var _attack_cooldown := 0.0

func _init(p_type: String) -> void:
	var data: Dictionary = GameConfig.ENEMIES[p_type]
	type = p_type
	hp = data["hp"]
	speed = data["speed"]
	reward = data["blood"]
	damage = data["damage"]
	damage_interval = data["rod"]

func is_dead() -> bool:
	return hp <= 0

func take_damage(amount: float) -> void:
	if is_dead():
		return
	hp -= amount
	if is_dead():
		died.emit()

## Called every frame while this enemy touches the main tower.
## Returns the damage to deal now: immediately on contact, then every damage_interval seconds.
func attack_tick(delta: float) -> int:
	_attack_cooldown -= delta
	if _attack_cooldown > 0.0:
		return 0
	_attack_cooldown = damage_interval
	return damage

func stop_attacking() -> void:
	_attack_cooldown = 0.0
