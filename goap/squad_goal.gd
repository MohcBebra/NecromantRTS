extends Node
class_name GoapSquadGoal

var squad: Squad
var squad_ai: SquadAi

func _enter(s: Squad, sai: SquadAi):
	squad = s
	squad_ai = sai

func get_priority() -> int:
	return 1

func get_action_list() -> Array:
	return []

func check_goal_is_complete():
	pass

func _goal_achieved():
	squad_ai.goal_achieved()
