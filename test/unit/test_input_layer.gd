extends GutTest
## The input layer turns device input into intents and holds no state.

func after_each() -> void:
	Input.action_release("right")
	Input.action_release("left")

func test_vehicle_input_reports_the_driving_direction_every_physics_frame() -> void:
	var input: VehicleInput = add_child_autofree(VehicleInput.new())
	watch_signals(input)
	Input.action_press("right")
	await wait_physics_frames(2)
	assert_signal_emitted(input, "direction_changed")
	var last: Array = get_signal_parameters(input, "direction_changed")
	assert_eq(last[0], Vector2(1, 0))

func test_vehicle_input_reports_zero_when_nothing_is_pressed() -> void:
	var input: VehicleInput = add_child_autofree(VehicleInput.new())
	watch_signals(input)
	await wait_physics_frames(2)
	assert_eq(get_signal_parameters(input, "direction_changed")[0], Vector2.ZERO)

func test_action_input_ignores_an_action_that_does_not_exist() -> void:
	var input: ActionInput = add_child_autofree(ActionInput.new())
	input.action = "no_such_action"
	watch_signals(input)
	var event := InputEventKey.new()
	event.keycode = KEY_F12
	event.pressed = true
	input._input(event) # must not raise an engine error
	assert_signal_not_emitted(input, "triggered")

func test_action_input_reports_its_action() -> void:
	var input: ActionInput = add_child_autofree(ActionInput.new())
	input.action = "right"
	watch_signals(input)
	var event := InputEventAction.new()
	event.action = "right"
	event.pressed = true
	input._input(event)
	assert_signal_emitted(input, "triggered")
