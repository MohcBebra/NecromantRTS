extends GoapAction
class_name MoveToSquadArea

func perform():
	if not agent.global_position.is_equal_approx(squad.get_move_position()):
		agent.velocity = (squad.get_move_position() - agent.global_position).normalized() * agent.get_node("SpeedComponent").speed
	else:
		agent.velocity = Vector2.ZERO
		complete()
