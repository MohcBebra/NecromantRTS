extends GoapSquadAction
class_name SquadChangeTarget

func get_conditions() -> Array:
	return [["enemy_is_near", true]]

func get_priority() -> int:
	return 2

var timer: Timer

func one_perform():
	timer = squad_ai.get_node("TimerSquadChangeTarget")
	if squad_ai.current_action != self:
		return
	
	var near_enemies: Array = squad.get_near_enemies()
	if near_enemies.is_empty():
		_complete()
		return
	
	var best_enemy: Unit = get_best_enemy(near_enemies)
	
	squad.call_deferred("change_squad_target", best_enemy)
	if not timer.is_stopped():
		timer.timeout.disconnect(Callable(timer_timeout))
		timer.stop()
	timer.timeout.connect(Callable(timer_timeout))
	timer.start()

func perform():
	pass

func get_best_enemy(near_enemies: Array) -> Unit:
	var low_hp_enemy: Unit = near_enemies[0]
	for enemy: Unit in near_enemies:
		if enemy.get_health() < low_hp_enemy.get_health():
			low_hp_enemy = enemy
	
	var nearest_enemy: Unit = near_enemies[0]
	for enemy: Unit in near_enemies:
		if squad.get_squad_position().distance_to(enemy.global_position) < squad.get_squad_position().distance_to(nearest_enemy.global_position):
			nearest_enemy = enemy
	
	if low_hp_enemy != nearest_enemy:
		return nearest_enemy
	return nearest_enemy

func timer_timeout():
	timer.timeout.disconnect(Callable(timer_timeout))
	if squad_ai.current_action != self:
		return
	_complete()
