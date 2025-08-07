extends Unit

enum PhysicState {IDLE, MOVE}
var physic_state := PhysicState.IDLE

func _physics_process(_delta: float):
	if self.velocity == Vector2.ZERO:
		physic_state = PhysicState.IDLE
	else:
		physic_state = PhysicState.MOVE
	move_and_slide()

func _process(_delta: float):
	match physic_state:
		PhysicState.IDLE:
			anim_tree["parameters/conditions/is_idle"] = true
			anim_tree["parameters/conditions/is_walk"] = false
		PhysicState.MOVE:
			anim_tree["parameters/conditions/is_idle"] = false
			anim_tree["parameters/conditions/is_walk"] = true
			anim_tree["parameters/walk/blend_position"] = self.velocity.x
