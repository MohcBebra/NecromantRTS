extends GoapSquadGoal
class_name SquadFocusEnemy

func get_conditions() -> Array:
	return [["enemy_is_near", true]]

func get_priority() -> int:
	return 2

func get_action_list() -> Array:
	return [SquadChangeTarget]

func check_goal_is_complete():
	pass
