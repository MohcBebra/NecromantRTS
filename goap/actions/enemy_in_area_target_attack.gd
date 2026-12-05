extends GoapAction
class_name EnemyInAreaTargetAttack

func _set_own_parameters():
	priority = 4
	k_agression = 0.0

func get_conditions() -> Array:
	return [["enemy_in_attack_area", true]]

func one_perform():
	if agent.physic_state == PhysicState.ATTACK:
		return
	agent.set_target_enemy(agent.get_best_enemy())
	agent.change_state(PhysicState.ATTACK)
	await agent.attack_completed
	if not is_instance_valid(agent): return
	
	agent.change_state(PhysicState.IDLE)
	_complete()

func perform():
	pass
