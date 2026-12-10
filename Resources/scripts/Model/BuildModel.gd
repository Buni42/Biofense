class_name BuildModel
extends RefCounted
## MODEL: state of the tower placement (build mode).

var active := false
var tower_type := ""
var facing := 0
var cell := Vector2i.ZERO
var position := Vector2.ZERO
var cell_free := false

func start(p_tower_type: String) -> void:
	active = true
	tower_type = p_tower_type
	facing = 0
	cell_free = false

func stop() -> void:
	active = false
	tower_type = ""
	cell_free = false

func rotate() -> void:
	facing = TowerModel.next_facing(facing)

func set_target(p_cell: Vector2i, p_position: Vector2, p_cell_free: bool) -> void:
	cell = p_cell
	position = p_position
	cell_free = p_cell_free
