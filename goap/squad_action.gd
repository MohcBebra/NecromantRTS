extends Node
class_name GoapSquadAction

var squad: Squad
var squad_ai: SquadAi

func _enter(sai: SquadAi, s: Squad):
	squad_ai = sai
	squad = s
	one_perform()

func get_conditions() -> Array:
	return []

func get_priority() -> int:
	return 1

func one_perform():
	pass

func perform():
	pass

func _failed():
	squad_ai.action_failed()
func _complete():
	squad_ai.action_complete()
