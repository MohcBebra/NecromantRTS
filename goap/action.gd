extends Node
class_name GoapAction

var ai_navigation_component: AiNavigationComponent
var agent: Unit
var squad: Squad

var priority: int = 1

func _start_set_own_priority(): ## для начального приоритета действия
	priority = 1

func _enter(ai: AiNavigationComponent, a: Unit, s: Squad):
	ai_navigation_component = ai
	agent = a
	squad = s
	if not is_instance_valid(agent) or agent.physic_state == PhysicState.DEATH:
		return
	one_perform()

func get_conditions() -> Array:
	return []

func get_priority() -> int:
	return priority

func set_priority(i: int):
	priority = i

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
