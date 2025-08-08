extends GoapSquadGoal
class_name SquadFindEnemy

func get_conditions() -> Array:
	return []

func get_priority() -> int:
	return 1

func get_action_list() -> Array:
	return [SquadWanderAround]

func check_goal_is_complete():
	if not squad.get_near_enemies().is_empty():
		self._goal_achieved("enemy_is_near", true)
