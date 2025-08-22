extends GoapSquadAction
class_name SquadWanderAround

func get_conditions() -> Array:
	return [["enemy_is_near", false]]

func get_priority() -> int:
	return 1

var timer: Timer

func one_perform():
	timer = squad_ai.get_node("TimerForNewWanderAround")
	await squad_ai.get_tree().physics_frame
	await squad_ai.get_tree().physics_frame
	if squad_ai.current_action != self:
		_failed()
		return
	var navigation_polygon: PackedVector2Array = squad.get_parent().get_parent().get_node("NavigationRegion2D").navigation_polygon.get_vertices()
	var x: float = randf() * 100
	var y: float = (100 - x)
	var rand_sign: Array = [-1,1]
	var random_point: Vector2 = squad.get_squad_position() + Vector2(x * rand_sign.pick_random(), y * rand_sign.pick_random())
	if Geometry2D.is_point_in_polygon(random_point, navigation_polygon):
		squad.call_deferred("change_squad_position", random_point)
		timer.timeout.connect(Callable(timer_timeout))
		timer.start()
	else:
		_failed()

func perform():
	pass

func timer_timeout():
	timer.timeout.disconnect(Callable(timer_timeout))
	if squad_ai.current_action != self:
		return
	_complete()
