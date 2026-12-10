extends GutTest
## SessionModel, OptionsModel, KeybindsModel, InventoryModel.

const OptionsSave := preload("res://Resources/scripts/MainScripts/options_save.gd")

# --- SessionModel ---

func test_session_new_game_signal_only_fires_on_a_change() -> void:
	var session := SessionModel.new()
	watch_signals(session)
	session.new_game = false
	assert_signal_not_emitted(session, "new_game_changed")
	session.new_game = true
	assert_signal_emitted_with_parameters(session, "new_game_changed", [true])
	session.new_game = true
	assert_signal_emit_count(session, "new_game_changed", 1)

# --- OptionsModel ---

func test_options_changed_fires_only_when_a_value_changes() -> void:
	var options := OptionsModel.new()
	watch_signals(options)
	options.set_fullscreen(false)
	assert_signal_not_emitted(options, "changed")
	options.set_fullscreen(true)
	options.set_vsync(true)
	options.set_show_fps(true)
	assert_signal_emit_count(options, "changed", 3)
	assert_true(options.fullscreen and options.vsync and options.show_fps)

func test_options_save_round_trip() -> void:
	var options := OptionsModel.new()
	options.set_fullscreen(true)
	options.set_show_fps(true)
	var save := OptionsSave.new()
	options.write_save(save)
	var loaded := OptionsModel.new()
	watch_signals(loaded)
	assert_true(loaded.read_save(save))
	assert_true(loaded.fullscreen)
	assert_false(loaded.vsync)
	assert_true(loaded.show_fps)
	assert_signal_emitted(loaded, "changed")

func test_options_read_save_rejects_missing_data() -> void:
	var options := OptionsModel.new()
	assert_false(options.read_save(null))
	assert_false(options.read_save(Resource.new()), "a resource without the option values")

# --- KeybindsModel ---

func _binds() -> KeybindsModel:
	var model := KeybindsModel.new()
	model.binds = {"up": KEY_W, "down": KEY_S, "left": KEY_A}
	return model

func test_assigning_a_key_takes_it_from_the_action_that_had_it() -> void:
	var model := _binds()
	watch_signals(model)
	model.assign("left", KEY_W)
	assert_eq(model.binds["left"], KEY_W)
	assert_null(model.binds["up"], "up lost W")
	assert_signal_emit_count(model, "bind_changed", 2)

func test_assigning_null_unassigns_without_touching_others() -> void:
	var model := _binds()
	model.assign("up", null)
	assert_null(model.binds["up"])
	assert_eq(model.binds["down"], KEY_S)

func test_duplicate_is_independent_until_copied_back() -> void:
	var model := _binds()
	var edit := model.duplicate_model()
	edit.assign("up", KEY_I)
	assert_eq(model.binds["up"], KEY_W, "original untouched")
	model.copy_from(edit)
	assert_eq(model.binds["up"], KEY_I)

func test_keybinds_config_round_trip_keeps_unassigned_actions() -> void:
	var model := _binds()
	model.assign("left", null)
	var config := ConfigFile.new()
	model.write_config(config)
	var loaded := KeybindsModel.new()
	loaded.read_config(config)
	assert_eq(loaded.binds["up"], KEY_W)
	assert_null(loaded.binds["left"])

# --- InventoryModel ---

func _inventory() -> InventoryModel:
	return InventoryModel.new({"towers": ["Turret_one", "", "TeslaCoil"], "bombs": ["Orsini"]})

func test_inventory_copies_the_starting_layout() -> void:
	var layout := {"towers": ["Turret_one"]}
	var inventory := InventoryModel.new(layout)
	inventory.click_slot("towers", 0)
	assert_eq(layout["towers"][0], "Turret_one", "the layout passed in is not modified")

func test_click_picks_up_an_item() -> void:
	var inventory := _inventory()
	watch_signals(inventory)
	inventory.click_slot("towers", 0)
	assert_eq(inventory.held, "Turret_one")
	assert_eq(inventory.item_in("towers", 0), "")
	assert_signal_emitted_with_parameters(inventory, "slot_changed", ["towers", 0, ""])
	assert_signal_emitted_with_parameters(inventory, "held_changed", ["Turret_one"])

func test_click_on_empty_slot_with_nothing_held_does_nothing() -> void:
	var inventory := _inventory()
	watch_signals(inventory)
	inventory.click_slot("towers", 1)
	assert_signal_not_emitted(inventory, "slot_changed")
	assert_eq(inventory.held, "")

func test_click_puts_the_held_item_in_an_empty_slot() -> void:
	var inventory := _inventory()
	inventory.click_slot("towers", 0)
	inventory.click_slot("towers", 1)
	assert_eq(inventory.item_in("towers", 1), "Turret_one")
	assert_eq(inventory.held, "")

func test_click_on_a_full_slot_swaps_with_the_held_item() -> void:
	var inventory := _inventory()
	inventory.click_slot("towers", 0)
	inventory.click_slot("towers", 2)
	assert_eq(inventory.item_in("towers", 2), "Turret_one")
	assert_eq(inventory.held, "TeslaCoil")

func test_drop_throws_the_held_item_away() -> void:
	var inventory := _inventory()
	inventory.click_slot("bombs", 0)
	watch_signals(inventory)
	inventory.drop_held()
	assert_eq(inventory.held, "")
	assert_signal_emitted_with_parameters(inventory, "held_changed", [""])
	inventory.drop_held()
	assert_signal_emit_count(inventory, "held_changed", 1, "nothing held, nothing to drop")
