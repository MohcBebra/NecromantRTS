extends GoapAction
class_name MoveToBestEnemy

func _set_own_parameters():
	priority = 3
	k_agression = 1.0

func get_conditions() -> Array:
	return [["enemy_is_near", true]]

var best_enemy: Unit

func one_perform():
	var near_enemies: Array = agent.get_near_enemies()
	
	best_enemy = get_best_enemy(near_enemies)
	
	var desired_distance: float = best_enemy.get_hitbox().get_child(0).shape.radius + agent.get_attack_area().get_child(0).shape.radius - 1
	ai_navigation_component.target_desired_distance = desired_distance

func get_best_enemy(near_enemies: Array) -> Unit:
	var low_hp_enemy: Unit = near_enemies[0]
	for enemy: Unit in near_enemies:
		if enemy.get_health() < low_hp_enemy.get_health():
			low_hp_enemy = enemy
	if low_hp_enemy.get_speed() < agent.get_speed():
		return low_hp_enemy
	
	var nearest_enemy: Unit = near_enemies[0]
	for enemy: Unit in near_enemies:
		if agent.global_position.distance_to(enemy.global_position) < agent.global_position.distance_to(nearest_enemy.global_position):
			nearest_enemy = enemy
	
	if agent.get_health() < nearest_enemy.get_health():
		return nearest_enemy
	if is_instance_valid(squad.get_squad_target()):
		if near_enemies.has(squad.get_squad_target()):
			return squad.get_squad_target()
	
	return nearest_enemy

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
