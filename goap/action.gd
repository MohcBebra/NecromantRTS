extends Node
class_name GoapAction

var ai_component: AiComponent
var agent: Unit
var squad: Squad

func enter(ai: AiComponent, a: Unit, s: Squad):
	ai_component = ai
	agent = a
	squad = s

func perform():
	pass

func complete():
	ai_component.action_complete()
