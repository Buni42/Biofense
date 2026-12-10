extends "res://Resources/scripts/TowerScripts/StackedTower.gd"
## VISUALIZATION + sensing for the Tesla coil: zaps every enemy in range with lightning.
## When it may zap and how hard comes from its TowerModel.

signal zapped

@onready var _SuperLightning = $SuperLightning
@onready var _PassPointsFlags = $PassPointsFlags

var pass_point_flag_texture = preload("res://addons/DrunkBull.SuperLightning/addon_icon2.png")

func _physics_process(delta: float) -> void:
	if not built:
		return
	model.tick(delta)
	select_enemy() # drops enemies that died or left
	_SuperLightning.clear_pass_points()
	for enemy in enemy_array:
		_SuperLightning.add_pass_point(_SuperLightning.to_local(enemy.global_position))
	update_pass_points_flags()
	if not enemy_array.is_empty() and model.try_fire():
		for enemy in enemy_array.duplicate():
			_SuperLightning.spawn(Vector2(), _SuperLightning.to_local(enemy.global_position), model.fire_interval)
			_SuperLightning.lightning()
			enemy.hit(model.damage, global_position)
		zapped.emit()
	_SuperLightning.clear_pass_points()

func update_pass_points_flags():
	for i in _PassPointsFlags.get_children():
		i.queue_free()
	# adds a sprite to pass points
	for i in _SuperLightning.pass_points:
		var sprite = Sprite2D.new()
		sprite.texture = pass_point_flag_texture
		sprite.position = i
		_PassPointsFlags.add_child(sprite)

func _on_ButtonClearPassPoints_pressed() -> void:
	_SuperLightning.clear_pass_points()
	update_pass_points_flags()

func _on_select_mouse_entered() -> void:
	pass
