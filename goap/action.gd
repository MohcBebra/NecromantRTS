extends Node
class_name GoapAction

var ai_navigation_component: AiNavigationComponent
var agent: Unit
var squad: Squad

func _enter(ai: AiNavigationComponent, a: Unit, s: Squad):
	#print("enter")
	ai_navigation_component = ai
	agent = a
	squad = s
	self.one_perform()

func get_conditions() -> Array:
	return []

func get_priority() -> int:
	return 1

func one_perform():
	pass

func perform():
	pass

func _failed():
	#print("failed")
	ai_navigation_component.action_failed()
func _complete():
	#print("complete")
	ai_navigation_component.action_complete()
