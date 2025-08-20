extends GoapAction
class_name MoveToSquadArea

func get_conditions() -> Array:
	return []

func get_priority() -> int:
	return 1

func one_perform():
	await ai_navigation_component.get_tree().physics_frame
	if not is_instance_valid(agent): return
	ai_navigation_component.set_target_position(squad.get_squad_position())

func perform():
	if not agent.navigation_is_valid():
		_failed()
		return
	
	agent.move_along_the_path()
	if agent.physic_state == 0:
		_complete()
