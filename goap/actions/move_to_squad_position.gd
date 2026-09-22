extends GoapAction
class_name MoveToSquadPosition

func _start_set_own_priority():
	priority = 1

func get_conditions() -> Array:
	return []

func one_perform():
	ai_navigation_component.set_target_position(squad.get_squad_position())
	ai_navigation_component.target_desired_distance = 20

func perform():
	if not agent.navigation_is_valid():
		return
	agent.move_along_the_path()
	
	if agent.physic_state == 0:
		_complete()
