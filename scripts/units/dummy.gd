extends Unit

enum Team {RED, BLUE}
@export var team: Team = Team.RED

func _ready():
	match team:
		Team.RED:
			set_collision_layer_value(3, true)
			hitbox_component.set_collision_layer_value(3, true)
		Team.BLUE:
			set_collision_layer_value(4, true)
			hitbox_component.set_collision_layer_value(4, true)
