extends Sprite2D

@export var states: Dictionary

func set_state(id: String) -> bool:
	if not states.has(id): return false
	texture = states[id]
	return true
