extends Node

## Central autoload holding the running game across screens.

var state: GameState = null


func start(new_state: GameState) -> void:
	state = new_state


func is_running() -> bool:
	return state != null and not state.finished


func save(slot: int) -> bool:
	return state != null and SaveStore.write(slot, state)


func load_slot(slot: int) -> bool:
	var loaded: GameState = SaveStore.read(slot)
	if loaded == null:
		return false
	state = loaded
	return true
