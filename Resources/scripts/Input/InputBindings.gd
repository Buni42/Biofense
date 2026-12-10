class_name InputBindings
extends RefCounted
## INPUT: puts the keys of a KeybindsModel on the InputMap actions.

static func apply(keybinds: KeybindsModel) -> void:
	for action in keybinds.binds.keys():
		var events := InputMap.action_get_events(action)
		if not events.is_empty():
			InputMap.action_erase_event(action, events[0])
		var keycode = keybinds.binds[action]
		if keycode != null:
			var event := InputEventKey.new()
			event.keycode = keycode
			InputMap.action_add_event(action, event)
