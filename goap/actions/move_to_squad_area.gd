extends GoapAction
class_name MoveToSquadArea

func get_conditions() -> Array:
	return []

func get_priority() -> int:
	return 1

func one_perform():
	await ai_navigation_component.get_tree().physics_frame
	ai_navigation_component.max_speed = agent.get_node("SpeedComponent").speed
	ai_navigation_component.velocity_computed.connect(Callable(ai_velocity_computed))
	ai_navigation_component.set_target_position(squad.get_squad_position())

func perform():
	if NavigationServer2D.map_get_iteration_id(ai_navigation_component.get_navigation_map()) == 0:
		agent.velocity = Vector2.ZERO
		ai_navigation_component.velocity_computed.disconnect(Callable(ai_velocity_computed))
		self._failed()
		return
	if ai_navigation_component.is_navigation_finished():
		agent.velocity = Vector2.ZERO
		ai_navigation_component.velocity_computed.disconnect(Callable(ai_velocity_computed))
		self._complete()
		return
	
	var next_path_position: Vector2 = ai_navigation_component.get_next_path_position()
	var new_velocity: Vector2 = agent.global_position.direction_to(next_path_position) * agent.get_node("SpeedComponent").speed
	if ai_navigation_component.avoidance_enabled:
		ai_navigation_component.set_velocity(new_velocity)
	else:
		ai_velocity_computed(new_velocity)

func ai_velocity_computed(safe_velocity: Vector2):
	agent.velocity = safe_velocity
