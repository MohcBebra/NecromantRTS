extends Unit

var target_enemy_x_dir: float = 1.

func get_actions() -> Array:
	return [MoveToSquadPosition.new(), MoveToBestEnemy.new(), MoveToSquadTarget.new(), EnemyInAreaTargetAttack.new()]

func onready():
	if squad == null:
		return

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
			anim_tree["parameters/attack/blend_position"] = target_enemy_x_dir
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

func set_target_enemy(en: Unit): ## переопределен
	if not is_instance_valid(en): return
	target_enemy = en
	var direction: Vector2 = global_position.direction_to(target_enemy.global_position)
	target_enemy_x_dir = sign(direction.x)
	if target_enemy_x_dir == -1.:
		attack_in_area_component.get_child(0).rotation = PI
	else:
		attack_in_area_component.get_child(0).rotation = 0.
	
