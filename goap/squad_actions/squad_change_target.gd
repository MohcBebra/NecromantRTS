extends GoapSquadAction
class_name SquadChangeTarget

func get_conditions() -> Array:
	return [["enemy_is_near", true]]

func get_priority() -> int:
	return 2

func one_perform():
	var near_enemies: Array = squad.get_near_enemies()
	var target_unit: Unit = near_enemies[0]
	for ne: Unit in near_enemies:
		if is_instance_valid(ne):
			if ne.get_health() < target_unit.get_health():
				target_unit = ne
	squad.call_deferred("change_squad_target", target_unit)
	_complete()

func perform():
	pass
