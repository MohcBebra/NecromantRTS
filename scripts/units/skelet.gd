extends Unit


func get_actions() -> Array:
	return [MoveToSquadPosition.new(), MoveToBestEnemy.new(), MoveToSquadTarget.new(), EnemyInAreaAttack.new()]

func onready():
	attack_in_area_component = $AttackInAreaComponent
	$AttackInAreaComponent/CollisionShape2D.disabled = true
	if squad == null:
		return
	match squad.team:
		0:
			attack_in_area_component.set_collision_mask_value(4, true)
		1:
			attack_in_area_component.set_collision_mask_value(3, true)

func additional_physics_process():
	pass

func _process(_delta: float) -> void:
	match physic_state:
		PhysicState.IDLE:
			anim_tree["parameters/conditions/is_ability_end"] = false
			anim_tree["parameters/conditions/is_ability_idle"] = true
			anim_tree["parameters/conditions/is_ability_start"] = false
			anim_tree["parameters/conditions/is_ability_walk"] = false
			anim_tree["parameters/conditions/is_attack"] = false
			anim_tree["parameters/conditions/is_death"] = false
			anim_tree["parameters/conditions/is_idle"] = true
			anim_tree["parameters/conditions/is_stun"] = false
			anim_tree["parameters/conditions/is_walk"] = false
		PhysicState.MOVE:
			anim_tree["parameters/conditions/is_ability_end"] = false
			anim_tree["parameters/conditions/is_ability_idle"] = false
			anim_tree["parameters/conditions/is_ability_start"] = false
			anim_tree["parameters/conditions/is_ability_walk"] = true
			anim_tree["parameters/conditions/is_attack"] = false
			anim_tree["parameters/conditions/is_death"] = false
			anim_tree["parameters/conditions/is_idle"] = false
			anim_tree["parameters/conditions/is_stun"] = false
			anim_tree["parameters/conditions/is_walk"] = true
			anim_tree["parameters/walk/blend_position"] = velocity.x
			anim_tree["parameters/attack/blend_position"] = velocity.x
		PhysicState.ATTACK:
			anim_tree["parameters/conditions/is_ability_end"] = false
			anim_tree["parameters/conditions/is_ability_idle"] = false
			anim_tree["parameters/conditions/is_ability_start"] = false
			anim_tree["parameters/conditions/is_ability_walk"] = false
			anim_tree["parameters/conditions/is_attack"] = true
			anim_tree["parameters/conditions/is_death"] = false
			anim_tree["parameters/conditions/is_idle"] = false
			anim_tree["parameters/conditions/is_stun"] = false
			anim_tree["parameters/conditions/is_walk"] = false
			#anim_tree["parameters/attack/blend_position"] = ## x до врага
		PhysicState.STUN:
			anim_tree["parameters/conditions/is_ability_end"] = false
			anim_tree["parameters/conditions/is_ability_idle"] = false
			anim_tree["parameters/conditions/is_ability_start"] = false
			anim_tree["parameters/conditions/is_ability_walk"] = false
			anim_tree["parameters/conditions/is_attack"] = false
			anim_tree["parameters/conditions/is_death"] = false
			anim_tree["parameters/conditions/is_idle"] = false
			anim_tree["parameters/conditions/is_stun"] = true
			anim_tree["parameters/conditions/is_walk"] = false
		PhysicState.ABILITY:
			anim_tree["parameters/conditions/is_ability_end"] = true
			anim_tree["parameters/conditions/is_ability_idle"] = false
			anim_tree["parameters/conditions/is_ability_start"] = true
			anim_tree["parameters/conditions/is_ability_walk"] = false
			anim_tree["parameters/conditions/is_attack"] = false
			anim_tree["parameters/conditions/is_death"] = false
			anim_tree["parameters/conditions/is_idle"] = false
			anim_tree["parameters/conditions/is_stun"] = false
			anim_tree["parameters/conditions/is_walk"] = false
		PhysicState.DEATH:
			anim_tree["parameters/conditions/is_ability_end"] = false
			anim_tree["parameters/conditions/is_ability_idle"] = false
			anim_tree["parameters/conditions/is_ability_start"] = false
			anim_tree["parameters/conditions/is_ability_walk"] = false
			anim_tree["parameters/conditions/is_attack"] = false
			anim_tree["parameters/conditions/is_death"] = true
			anim_tree["parameters/conditions/is_idle"] = false
			anim_tree["parameters/conditions/is_stun"] = false
			anim_tree["parameters/conditions/is_walk"] = false
