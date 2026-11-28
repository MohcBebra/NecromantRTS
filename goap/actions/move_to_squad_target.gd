extends GoapAction
class_name MoveToSquadTarget

func _set_own_parameters():
	priority = 3
	k_agression = 0.0

func get_conditions() -> Array:
	return [["squad_has_target", true]]

func one_perform():
	ai_navigation_component.set_target_position(squad.get_squad_target().global_position)
	ai_navigation_component.target_desired_distance = 20

func perform():
	if not agent.navigation_is_valid():
		return
	agent.move_along_the_path()
	
	if agent.physic_state == 0 or squad.get_squad_target() == null:
		_complete()
