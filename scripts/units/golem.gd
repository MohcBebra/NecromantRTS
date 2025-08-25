extends Unit

func onready():
	attack_component = $AttackComponent
	$AttackComponent/CollisionShape2D.disabled = true
	if squad.squad_team == 0:
		attack_component.set_collision_mask_value(4, true)
	else:
		attack_component.set_collision_mask_value(3, true)

func get_actions() -> Array:
	return [MoveToSquadPosition.new(), AttackEnemy.new(), MoveToSquadTarget.new()]

func _process(_delta: float):
	match physic_state:
		PhysicState.IDLE:
			anim_tree["parameters/conditions/is_idle"] = true
			anim_tree["parameters/conditions/is_walk"] = false
			anim_tree["parameters/conditions/is_stun"] = false
			anim_tree["parameters/conditions/is_attack"] = false
		PhysicState.MOVE:
			anim_tree["parameters/conditions/is_idle"] = false
			anim_tree["parameters/conditions/is_walk"] = true
			anim_tree["parameters/conditions/is_stun"] = false
			anim_tree["parameters/conditions/is_attack"] = false
			anim_tree["parameters/walk/blend_position"] = self.velocity.x
		PhysicState.STUN:
			anim_tree["parameters/conditions/is_idle"] = false
			anim_tree["parameters/conditions/is_walk"] = false
			anim_tree["parameters/conditions/is_stun"] = true
			anim_tree["parameters/conditions/is_attack"] = false
		PhysicState.ATTACK:
			anim_tree["parameters/conditions/is_idle"] = false
			anim_tree["parameters/conditions/is_walk"] = false
			anim_tree["parameters/conditions/is_stun"] = false
			anim_tree["parameters/conditions/is_attack"] = true
