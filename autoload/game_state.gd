extends Node

enum State { DREAM, CAMP, EXPEDITION }

var current: State = State.DREAM

func change_state(new_state: State) -> void:
	if new_state == current:
		return
	current = new_state
	EventBus.game_state_changed.emit(current)
