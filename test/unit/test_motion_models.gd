extends GutTest
## VehicleModel and BombModel.

# --- VehicleModel ---

func test_vehicle_accelerates_toward_the_wanted_direction() -> void:
	var vehicle := VehicleModel.new()
	vehicle.set_input_direction(Vector2.RIGHT)
	vehicle.tick(0.1)
	assert_gt(vehicle.velocity.x, 0.0)
	assert_lt(vehicle.velocity.x, VehicleModel.SPEED, "not at full speed at once")
	for i in 200:
		vehicle.tick(0.1)
	assert_almost_eq(vehicle.velocity.x, VehicleModel.SPEED, 1.0)

func test_vehicle_slows_down_when_there_is_no_input() -> void:
	var vehicle := VehicleModel.new()
	vehicle.velocity = Vector2(VehicleModel.SPEED, 0)
	vehicle.tick(0.1)
	assert_lt(vehicle.velocity.x, VehicleModel.SPEED)

func test_vehicle_turns_toward_its_driving_direction() -> void:
	var vehicle := VehicleModel.new()
	vehicle.set_input_direction(Vector2.RIGHT)
	for i in 100:
		vehicle.tick(0.1)
	assert_almost_eq(vehicle.heading, Vector2.RIGHT.angle() - VehicleModel.FORWARD_OFFSET, 0.01)

func test_vehicle_keeps_its_heading_when_standing_still() -> void:
	var vehicle := VehicleModel.new()
	vehicle.heading = 1.25
	vehicle.tick(0.5)
	assert_eq(vehicle.heading, 1.25)

# --- BombModel ---

func test_bomb_heads_for_its_target_at_its_speed() -> void:
	var bomb := BombModel.new()
	bomb.speed = 100.0
	bomb.set_target(Vector2(10, 0))
	assert_eq(bomb.velocity_from(Vector2.ZERO), Vector2(100, 0))

func test_bomb_has_arrived_when_close_enough() -> void:
	var bomb := BombModel.new()
	bomb.set_target(Vector2(100, 100))
	assert_false(bomb.has_arrived(Vector2.ZERO))
	assert_true(bomb.has_arrived(Vector2(100, 103)))
