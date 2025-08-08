extends GoapSquadAction
class_name SquadWanderAround

func _enter(s: Squad, sai: SquadAi):
	squad = s
	squad_ai = sai
	squad.get_node("TimerForNewWanderAround").timeout.connect(Callable(_timer_for_new_wander_around))
	one_perform()

func one_perform():
	await squad_ai.get_tree().physics_frame
	await squad_ai.get_tree().physics_frame
	var current_action = squad_ai.get_current_action()
	if (current_action != null and current_action != self):
		self._complete()
		return
	var navigation_polygon: PackedVector2Array = squad.get_parent().get_parent().get_node("NavigationRegion2D").navigation_polygon.get_vertices()
	var x: float = randf() * 100
	var y: float = (100 - x)
	var rand_sign: Array = [-1,1]
	var random_point: Vector2 = squad.get_squad_position() + Vector2(x * rand_sign.pick_random(), y * rand_sign.pick_random())
	if Geometry2D.is_point_in_polygon(random_point, navigation_polygon):
		squad.call_deferred("change_squad_position", random_point)
		squad.get_node("TimerForNewWanderAround").start()
		self._pre_complete()
	else:
		one_perform()

func perform():
	pass

func _timer_for_new_wander_around():
	one_perform()
