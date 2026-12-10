class_name LevelSelect
extends Node2D
## Composition root of the level select map. Sends the driving direction (VehicleInput) to the vehicle's
## VehicleModel, hands the model to the vehicle node, and reports which level entrance was driven onto.

signal level_chosen(level_name: String)

@onready var vehicle = $car

func _ready() -> void:
	var model := VehicleModel.new()
	var input := VehicleInput.new()
	add_child(input)

	# input -> model
	input.direction_changed.connect(model.set_input_direction)
	# model -> visualization
	vehicle.setup(model)

	# world sensors -> level chosen
	for entrance in get_tree().get_nodes_in_group("level_entrances"):
		if is_ancestor_of(entrance):
			entrance.entered.connect(level_chosen.emit)
