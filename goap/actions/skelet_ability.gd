extends GoapAction
class_name SkeletAbility

func _set_own_parameters():
	priority = 4 ## 4-5
	k_agression = 1.0

func get_conditions() -> Array:
	return [["ability_is_ready", true], ["enemy_is_close", true]]

var best_enemy: Unit

func one_perform():
	ai_navigation_component.set_condition(["ability_is_ready", false])
	
	agent.change_state(PhysicState.ABILITY)
	agent.get_node("CloseEnemyDetector").get_child(0).set_deferred("disabled", true)
	await agent.ability_completed
	if not is_instance_valid(agent): return
	agent.actions = [MoveToSquadPosition.new(), MoveToBestEnemy.new(), MoveToSquadTarget.new()]
	agent.is_direct_damagable = false
	agent.is_targetable = false
	agent.change_state(PhysicState.IDLE)
	agent.ability_duration_timer.start()
	agent.get_node("AbilitySprite").show()
	agent.get_node("AbilitySprite").play()
	agent.get_node("DOTAreaComponent").get_child(1).set_deferred("disabled", false)
	
	
	_complete()

func perform():
	pass
