extends GoapSquadAction
class_name SquadChangeTarget

func one_perform():
	var near_enemies: Array = squad.get_near_enemies()
	var target_unit: Unit = near_enemies[0]
	for ne: Unit in near_enemies:
		if ne.get_health() < target_unit.get_health():
			target_unit = ne
	squad.call_deferred("change_squad_target", target_unit)
	self._complete()

func perform():
	pass
