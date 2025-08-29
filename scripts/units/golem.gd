extends Unit

signal grabbed_the_enemy_down
signal grabbed_the_enemy_up
signal pull_the_enemy

var close_enemies: Array
var enemy_for_ability: Unit = null
var friends_behind: Array

func get_actions() -> Array:
	return [MoveToSquadPosition.new(), MoveToBestEnemy.new(), AttackAround.new(), MoveToSquadTarget.new(), GolemAbility.new()]

func onready():
	ai_navigation_component.add_condition("enemy_is_close")
	attack_in_area_component = $AttackInAreaComponent
	friend_detector = $FriendDetector
	$AttackInAreaComponent/CollisionShape2D.disabled = true
	if squad == null:
		return
	match squad.squad_team:
		0:
			attack_in_area_component.set_collision_mask_value(4, true)
			$CloseEnemyDetector.set_collision_mask_value(4, true)
			friend_detector.set_collision_mask_value(3, true)
		1:
			attack_in_area_component.set_collision_mask_value(3, true)
			$CloseEnemyDetector.set_collision_mask_value(3, true)
			friend_detector.set_collision_mask_value(4, true)

func additional_physics_peocess():
	if is_instance_valid(target_enemy) and $FriendDetector/CollisionShape2D.disabled == false:
		friend_detector.position = enemy_detector.position + (target_enemy.global_position.direction_to(global_position) * $FriendDetector/CollisionShape2D.shape.radius)

func _process(_delta: float):
	match physic_state:
		PhysicState.IDLE:
			anim_tree["parameters/conditions/is_idle"] = true
			anim_tree["parameters/conditions/is_walk"] = false
			anim_tree["parameters/conditions/is_stun"] = false
			anim_tree["parameters/conditions/is_attack"] = false
			anim_tree["parameters/conditions/is_ability"] = false
			anim_tree["parameters/conditions/is_death"] = false
		PhysicState.MOVE:
			anim_tree["parameters/conditions/is_idle"] = false
			anim_tree["parameters/conditions/is_walk"] = true
			anim_tree["parameters/conditions/is_stun"] = false
			anim_tree["parameters/conditions/is_attack"] = false
			anim_tree["parameters/conditions/is_ability"] = false
			anim_tree["parameters/conditions/is_death"] = false
			anim_tree["parameters/walk/blend_position"] = velocity.x
			anim_tree["parameters/ability/blend_position"] = velocity.x
		PhysicState.STUN:
			anim_tree["parameters/conditions/is_idle"] = false
			anim_tree["parameters/conditions/is_walk"] = false
			anim_tree["parameters/conditions/is_stun"] = true
			anim_tree["parameters/conditions/is_attack"] = false
			anim_tree["parameters/conditions/is_ability"] = false
			anim_tree["parameters/conditions/is_death"] = false
		PhysicState.DEATH:
			anim_tree["parameters/conditions/is_idle"] = false
			anim_tree["parameters/conditions/is_walk"] = false
			anim_tree["parameters/conditions/is_stun"] = false
			anim_tree["parameters/conditions/is_attack"] = false
			anim_tree["parameters/conditions/is_ability"] = false
			anim_tree["parameters/conditions/is_death"] = true
		PhysicState.ATTACK:
			anim_tree["parameters/conditions/is_idle"] = false
			anim_tree["parameters/conditions/is_walk"] = false
			anim_tree["parameters/conditions/is_stun"] = false
			anim_tree["parameters/conditions/is_attack"] = true
			anim_tree["parameters/conditions/is_ability"] = false
			anim_tree["parameters/conditions/is_death"] = false
		PhysicState.ABILITY:
			anim_tree["parameters/conditions/is_idle"] = false
			anim_tree["parameters/conditions/is_walk"] = false
			anim_tree["parameters/conditions/is_stun"] = false
			anim_tree["parameters/conditions/is_attack"] = false
			anim_tree["parameters/conditions/is_ability"] = true
			anim_tree["parameters/conditions/is_death"] = false
			if enemy_for_ability != null:
				anim_tree["parameters/ability/blend_position"] = global_position.direction_to(enemy_for_ability.global_position).x

func _close_enemy_detector_area_shape_entered(_area_rid: RID, area: HitboxComponent, _area_shape_index: int, _local_shape_index: int):
	if not is_instance_valid(area): return
	
	close_enemies.append(area.get_parent())
	ai_navigation_component.set_condition(["enemy_is_close", true])
	
	var melee_count: int = 0
	for f: Unit in friends_behind:
		if f.unit_type == 0:
			melee_count += 1
	if melee_count > (len(friends_behind) - melee_count):
		ai_navigation_component.set_action_priority(4, 4)
	else:
		if len(near_enemies) > 1:
			ai_navigation_component.set_action_priority(4, 4)
		else:
			ai_navigation_component.set_action_priority(4, 3)
	
	ai_navigation_component.choose_action()
func _close_enemy_detector_area_shape_exited(_area_rid: RID, area: HitboxComponent, _area_shape_index: int, _local_shape_index: int):
	if not is_instance_valid(area): return
	close_enemies.erase(area.get_parent())
	if close_enemies.is_empty():
		ai_navigation_component.set_condition(["enemy_is_close", false])
	
	var melee_count: int = 0
	for f: Unit in friends_behind:
		if f.unit_type == 0:
			melee_count += 1
	if melee_count > (len(friends_behind) - melee_count):
		ai_navigation_component.set_action_priority(4, 4)
	else:
		if len(near_enemies) > 1:
			ai_navigation_component.set_action_priority(4, 4)
		else:
			ai_navigation_component.set_action_priority(4, 3)

func _friend_detector_area_shape_entered(_area_rid: RID, area: HitboxComponent, _area_shape_index: int, _local_shape_index: int):
	if not is_instance_valid(area): return
	if area.get_parent() == self: return
	friends_behind.append(area.get_parent())
func _friend_detector_area_shape_exited(_area_rid: RID, area: HitboxComponent, _area_shape_index: int, _local_shape_index: int):
	if not is_instance_valid(area): return
	if area.get_parent() == self: return
	friends_behind.erase(area.get_parent())

func get_close_enemies() -> Array:
	return close_enemies

func grab_enemy_down():
	emit_signal("grabbed_the_enemy_down")
func grab_enemy_up():
	emit_signal("grabbed_the_enemy_up")
func pull_enemy():
	emit_signal("pull_the_enemy")

func set_enemy_for_ability(en: Unit):
	enemy_for_ability = en
