extends Unit

enum Team {RED, BLUE}
@export var team: Team = Team.RED

func onready():
	match team:
		Team.RED:
			$team_circle.modulate = Color(1, 0.4, 0.4, 0.8)
			set_collision_layer_value(3, true)
			hitbox_component.set_collision_layer_value(3, true)
		Team.BLUE:
			$team_circle.modulate = Color(0.4, 0.4, 1, 0.8)
			set_collision_layer_value(4, true)
			hitbox_component.set_collision_layer_value(4, true)
