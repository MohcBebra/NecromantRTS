extends GoapSquadAction
class_name SquadWanderAround

func get_conditions() -> Array:
	return [["enemy_is_near", false]]

func get_priority() -> int:
	return 1

var timer: Timer

func one_perform():
	await squad_ai.get_tree().physics_frame
	await squad_ai.get_tree().physics_frame
	timer = squad_ai.get_node("TimerNewWanderAround")
	if squad_ai.current_action != self:
		return
	var navigation_polygon: PackedVector2Array = squad.get_parent().get_parent().get_node("NavigationRegion2D").navigation_polygon.get_vertices()
	var random_point: Vector2 = create_random_point()
	if Geometry2D.is_point_in_polygon(random_point, navigation_polygon):
		squad.call_deferred("change_squad_position", random_point)
		if not timer.is_stopped():
			timer.timeout.disconnect(Callable(timer_timeout))
			timer.stop()
		timer.timeout.connect(Callable(timer_timeout))
		timer.start()
	else:
		one_perform()

func perform():
	pass

func create_random_point() -> Vector2:
	var x: float = randf() * 100
	var y: float = (100 - x)
	var rand_sign: Array = [-1,1]
	var random_point: Vector2 = squad.get_squad_position() + Vector2(x * rand_sign.pick_random(), y * rand_sign.pick_random())
	return random_point

func timer_timeout():
	timer.timeout.disconnect(Callable(timer_timeout))
	if squad_ai.current_action != self:
		return
	_complete()
