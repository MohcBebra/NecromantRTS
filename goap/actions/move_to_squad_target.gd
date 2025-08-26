extends GoapAction
class_name MoveToSquadTarget

func get_conditions() -> Array:
	return [["squad_has_target", true]]

func get_priority() -> int:
	return 2

func one_perform():
	#if not is_instance_valid(squad.get_squad_target()):
		#print("TARGET = previously freed SUKA: ", squad.get_squad_target())
		#ai_navigation_component.set_condition(["squad_has_target", false])
		#_complete()
		#return
	ai_navigation_component.set_target_position(squad.get_squad_target().global_position)

func perform():
	if not agent.navigation_is_valid():
		return
	agent.move_along_the_path()
	
	if agent.physic_state == 0 or squad.get_squad_target() == null:
		_complete()
