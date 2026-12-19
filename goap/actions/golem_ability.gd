extends GoapAction
class_name GolemAbility

func _set_own_parameters():
	priority = 3 ## скачет от 3 - 5
	k_agression = 1.0

func get_conditions() -> Array:
	return [["ability_is_ready", true], ["enemy_is_close", true]]

var best_enemy: Unit

func one_perform():
	ai_navigation_component.set_condition(["ability_is_ready", false])
	var timer: Timer = agent.get_ability_timer()
	if not timer.is_stopped():
		timer.stop()
	timer.start()
	
	best_enemy = agent.get_best_closest_enemy()
	agent.set_enemy_for_ability(best_enemy)
	agent.change_state(PhysicState.ABILITY)
	
	await agent.grabbed_the_enemy_down
	if agent.physic_state == PhysicState.STUN: return
	if not is_instance_valid(agent):
		best_enemy.velocity = Vector2.ZERO
		best_enemy.unstun()
		return
	if not is_instance_valid(best_enemy):
		agent.velocity = Vector2.ZERO
		agent.change_state(PhysicState.IDLE)
		_complete()
		return
	
	best_enemy.stun()
	var direction: Vector2
	if best_enemy.global_position.direction_to(agent.global_position).x < 0:
		if best_enemy.global_position.direction_to(agent.global_position).y > 0:
			direction = Vector2(0.4, 0.6) * 200
		else:
			direction = Vector2(-0.4, 0.6) * 200
	else:
		if best_enemy.global_position.direction_to(agent.global_position).y > 0:
			direction = Vector2(-0.4, 0.6) * 200
		else:
			direction = Vector2(0.4, 0.6) * 200
	best_enemy.velocity = direction
	
	await agent.grabbed_the_enemy_up
	if agent.physic_state == PhysicState.STUN: return
	if not is_instance_valid(agent):
		best_enemy.velocity = Vector2.ZERO
		best_enemy.unstun()
		return
	if not is_instance_valid(best_enemy):
		agent.velocity = Vector2.ZERO
		agent.change_state(PhysicState.IDLE)
		_complete()
		return
	best_enemy.velocity = direction / 2 * -1
	
	await agent.pull_the_enemy
	if agent.physic_state == PhysicState.STUN: return
	if not is_instance_valid(agent):
		best_enemy.velocity = Vector2.ZERO
		best_enemy.unstun()
		return
	if not is_instance_valid(best_enemy):
		agent.velocity = Vector2.ZERO
		agent.change_state(PhysicState.IDLE)
		_complete()
		return
	agent.velocity = best_enemy.global_position.direction_to(agent.global_position) * 200
	best_enemy.velocity = agent.velocity * 1.3
	
	await agent.ability_completed
	if agent.physic_state == PhysicState.STUN: return
	if not is_instance_valid(agent):
		best_enemy.velocity = Vector2.ZERO
		best_enemy.unstun()
		return
	if not is_instance_valid(best_enemy):
		agent.velocity = Vector2.ZERO
		agent.change_state(PhysicState.IDLE)
		_complete()
		return
	agent.velocity = Vector2.ZERO
	best_enemy.velocity = Vector2.ZERO
	
	agent.change_state(PhysicState.IDLE)
	best_enemy.stun_with_timer()
	_complete()

func perform():
	pass
