extends GoapAction
class_name MoveToBestEnemy

func _set_own_parameters():
	priority = 3
	k_agression = 1.0

func get_conditions() -> Array:
	return [["enemy_is_near", true]]

var best_enemy: Unit

func one_perform():
	best_enemy = agent.get_best_enemy()
	if not best_enemy:
		_complete()
		return
	
	var desired_distance: float = best_enemy.get_hitbox().get_child(0).shape.radius + agent.get_attack_area().get_child(0).shape.radius - 1.
	ai_navigation_component.target_desired_distance = desired_distance

func perform():
	if not is_instance_valid(best_enemy):
		_complete()
		return
	var near_enemies: Array = agent.get_near_enemies()
	if not near_enemies.has(best_enemy):
		_complete()
		return
	
	await ai_navigation_component.get_tree().physics_frame
	if not is_instance_valid(ai_navigation_component): return
	if ai_navigation_component.current_action != self: return
	
	if not is_instance_valid(best_enemy):
		_complete()
		return
	ai_navigation_component.set_target_position(best_enemy.global_position)
	agent.set_target_enemy(best_enemy)
	
	if not agent.navigation_is_valid():
		_complete()
		return
	agent.move_along_the_path()
	
	if agent.physic_state == PhysicState.IDLE:
		_complete()
