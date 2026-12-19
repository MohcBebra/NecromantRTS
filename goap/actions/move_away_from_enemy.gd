extends GoapAction
class_name MoveAwayFromEnemy

func _set_own_parameters():
	priority = 2
	k_agression = 1.0

func get_conditions() -> Array:
	return [["enemy_is_near", true]]

var closest_enemy: Unit

func one_perform():
	closest_enemy = agent.get_closest_enemy()
	
	ai_navigation_component.target_desired_distance = 0.

func perform():
	if not is_instance_valid(closest_enemy):
		_complete()
		return
	
	var near_enemies: Array = agent.get_near_enemies()
	if not near_enemies.has(closest_enemy):
		_complete()
		return
	
	var dir: Vector2 = closest_enemy.global_position.direction_to(agent.global_position)
	var dist: float = 20.
	var target_position: Vector2 = agent.global_position + dir * dist
	ai_navigation_component.set_target_position(target_position)
	
	if not agent.navigation_is_valid():
		_complete()
		return
	agent.move_along_the_path()
	
	if agent.physic_state == PhysicState.IDLE:
		_complete()
