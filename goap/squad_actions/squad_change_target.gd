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
		_failed()
		return
	var near_enemies: Array = squad.get_near_enemies()
	if near_enemies.is_empty():
		_complete()
		return
	var target_unit: Unit = near_enemies[0]
	for ne: Unit in near_enemies:
		if ne.get_health() < target_unit.get_health():
			target_unit = ne
	squad.call_deferred("change_squad_target", target_unit)
	if not timer.is_stopped():
		timer.timeout.disconnect(Callable(timer_timeout))
		timer.stop()
	timer.timeout.connect(Callable(timer_timeout))
	timer.start()

func perform():
	pass

func timer_timeout():
	timer.timeout.disconnect(Callable(timer_timeout))
	if squad_ai.current_action != self:
		return
	_complete()
