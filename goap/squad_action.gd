extends Node
class_name GoapSquadAction

var squad: Squad
var squad_ai: SquadAi

func _enter(s: Squad, sai: SquadAi):
	squad = s
	squad_ai = sai
	one_perform()

func one_perform():
	pass

func perform():
	pass

func _failed():
	squad_ai.action_failed()
func _pre_complete():
	squad_ai.action_pre_complete()
func _complete():
	squad_ai.action_complete()
