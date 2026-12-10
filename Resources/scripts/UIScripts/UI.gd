extends CanvasLayer
## VISUALIZATION: in-level HUD (main tower health, blood, tower preview, inventory and pause screen).
## Shows the model through its signals and never changes game state.

const PREVIEW_VALID_COLOR := Color("109708d2") # green; Godot 3 wrote this as ARGB "d2109708"
const PREVIEW_INVALID_COLOR := Color("970808d2") # red; Godot 3: "d2970808"

@export var MainTowerHealthBarPath : NodePath
@onready var MainTowerHealthBar = get_node(MainTowerHealthBarPath)

var inventory_opened = false
var _preview_root: Control
var _preview_tower: Node2D

func bind(level: LevelModel) -> void:
	level.main_tower_health_changed.connect(updateMainTowerHealthBar)
	level.main_tower_destroyed.connect(_on_level_over)
	get_node("HUD/infobar/BloodCurrency").bind(level)
	updateMainTowerHealthBar(level.main_tower_health, GameConfig.MAIN_TOWER_HEALTH)

# --- tower preview ---

func show_tower_preview(tower_type: String, facing: int) -> void:
	hide_tower_preview()
	var tower_scene = load("res://Scenes/TowerScenes/" + tower_type + ".tscn").instantiate()
	_preview_tower = tower_scene.get_child(0)
	_preview_tower.set_name("DragTower")
	_preview_tower.position = Vector2.ZERO # built towers sit exactly on the tile center too
	_preview_tower.show_facing(facing)
	_preview_tower.modulate = PREVIEW_INVALID_COLOR
	_preview_root = Control.new()
	_preview_root.set_name("TowerPreview")
	_preview_root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_preview_root.add_child(tower_scene, true)
	add_child(_preview_root, true)
	move_child(_preview_root, 0)

func update_tower_preview(new_position: Vector2, valid: bool, facing: int) -> void:
	if _preview_tower == null:
		return
	_preview_root.position = new_position
	_preview_tower.modulate = PREVIEW_VALID_COLOR if valid else PREVIEW_INVALID_COLOR
	_preview_tower.show_facing(facing)

func hide_tower_preview() -> void:
	if _preview_root != null:
		_preview_root.free()
	_preview_root = null
	_preview_tower = null

# --- panels ---

func inventory_view() -> InventoryView:
	return get_node("HUD/Inventory")

func toggle_inventory() -> void:
	var inventory := inventory_view()
	inventory.visible = not inventory.visible
	inventory_opened = inventory.visible

func show_pause_screen() -> PauseScreen:
	var screen: PauseScreen = load("res://Scenes/UIScenes/PauseScreen.tscn").instantiate()
	get_node("HUD").add_child(screen)
	return screen

# --- model updates ---

func updateMainTowerHealthBar(health: int, _max_health: int = GameConfig.MAIN_TOWER_HEALTH) -> void:
	var health_tween = create_tween()
	health_tween.tween_property(MainTowerHealthBar, 'value', health, .01).set_trans(Tween.TRANS_LINEAR)
	if health >= 750:
		MainTowerHealthBar.tint_progress = Color('27b017')
	elif health <= 750 and health >= 300:
		MainTowerHealthBar.tint_progress = Color('b04d17')
	elif health <= 300:
		MainTowerHealthBar.tint_progress = Color('a21919')

func _on_level_over() -> void:
	hide_tower_preview()
	get_node("HUD/Inventory").hide()
	inventory_opened = false
