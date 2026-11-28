extends Node
class_name GoapAction

var ai_navigation_component: AiNavigationComponent
var agent: Unit
var squad: Squad

var priority: int = 1
var k_agression: float = 0.0

func _set_own_parameters(): ## для начального приоритета действия
	priority = 1
	k_agression = 0.0

func _enter(ai: AiNavigationComponent, a: Unit, s: Squad):
	ai_navigation_component = ai
	agent = a
	squad = s
	if not is_instance_valid(agent) or agent.physic_state == PhysicState.DEATH:
		return
	one_perform()

func get_conditions() -> Array:
	return []

func one_perform():
	pass

func perform():
	pass

func _failed():
	ai_navigation_component.action_failed()
func _complete():
	if not is_instance_valid(agent) or agent.physic_state == PhysicState.DEATH:
		return
	ai_navigation_component.action_complete()
