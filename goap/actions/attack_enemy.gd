extends GoapAction
class_name AttackEnemy

func get_conditions() -> Array:
	return [["enemy_is_near", true]]

func get_priority() -> int:
	return 2

var nearest_enemy: Unit

func one_perform():
	var near_enemies: Array = agent.get_near_enemies()
	if near_enemies.is_empty():
		_failed()
		return
	nearest_enemy = near_enemies[0]
	for enemy: Unit in near_enemies:
		if agent.global_position.distance_to(enemy.global_position) < agent.global_position.distance_to(nearest_enemy.global_position):
			nearest_enemy = enemy
	
	var desired_distance = nearest_enemy.get_node("HitboxComponent").get_child(0).shape.radius + agent.get_node("AttackComponent").get_child(0).shape.radius
	ai_navigation_component.target_desired_distance = desired_distance

func perform():
	if not is_instance_valid(nearest_enemy):
		_complete()
		return
	var near_enemies: Array = agent.get_near_enemies()
	if not near_enemies.has(nearest_enemy) or not agent.navigation_is_valid():
		_failed()
		return
	if agent.physic_state == 2:
		return
	
	await ai_navigation_component.get_tree().physics_frame
	if not is_instance_valid(agent): return
	if not is_instance_valid(nearest_enemy):
		_complete()
		return
	ai_navigation_component.set_target_position(nearest_enemy.global_position)
	
	agent.move_along_the_path()
	
	if agent.physic_state == 0:
		agent.change_state(2)
		await agent.get_node("AnimationTree").animation_finished
		if not is_instance_valid(agent): return
		agent.change_state(0)
		_complete()
