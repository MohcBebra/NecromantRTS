extends GoapSquadGoal
class_name FindEnemy

func get_priority() -> int:
	return 1

func get_action_list() -> Array:
	return [WanderAround]

func check_goal_is_complete():
	if not squad_ai.get_spotted_enemies().is_empty():
		self._goal_achieved()
