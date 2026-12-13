extends Unit

@onready var ability_duration_timer: Timer = $AbilityDurationTimer
@onready var ability_sprite: AnimatedSprite2D = $AbilitySprite
@onready var close_enemy_detector: Area2D = $CloseEnemyDetector
@onready var dot_area_component: DOTAreaComponent = $DOTAreaComponent

var target_enemy_x_dir: float = 1.
var close_enemies: Array

func onready():
	actions = [MoveToSquadPosition.new(), MoveToBestEnemy.new(), MoveToSquadTarget.new(), EnemyInAreaTargetAttack.new(), SkeletAbility.new()]
	if squad == null:
		return
	match squad.team:
		0:
			close_enemy_detector.set_collision_mask_value(4, true)
			dot_area_component.set_collision_mask_value(4, true)
		1:
			close_enemy_detector.set_collision_mask_value(3, true)
			dot_area_component.set_collision_mask_value(3, true)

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

func _close_enemy_detector_area_shape_entered(_area_rid: RID, area: Area2D, _area_shape_index: int, _local_shape_index: int) -> void:
	close_enemies.append(area.get_parent())
	ai_navigation_component.set_condition(["enemy_is_close", true])
	change_skelet_ability_priority()
	ai_navigation_component.choose_action()
func _close_enemy_detector_area_shape_exited(_area_rid: RID, area: Area2D, _area_shape_index: int, _local_shape_index: int) -> void:
	close_enemies.erase(area.get_parent())
	if close_enemies.is_empty():
		ai_navigation_component.set_condition(["enemy_is_close", false])
	else:
		change_skelet_ability_priority()

func change_skelet_ability_priority():
	if near_enemies.is_empty(): return
	if (len(close_enemies) > 1) or (get_closest_enemy().get_health() > get_health()):
		ai_navigation_component.set_action_priority(4, 5)
	else:
		
		ai_navigation_component.set_action_priority(4, 4)

func _on_ability_duration_timer_timeout() -> void:
	change_state(PhysicState.ABILITY)
	ai_navigation_component.action_failed()
	is_direct_damagable = true
	is_targetable = true
	if not ability_timer.is_stopped():
		ability_timer.stop()
	ability_timer.start()
	ability_sprite.hide()
	ability_sprite.stop()
	dot_area_component.get_child(1).set_deferred("disabled", true)

func _on_ability_end_animation_ended():
	change_state(PhysicState.IDLE)
	actions = [MoveToSquadPosition.new(), MoveToBestEnemy.new(), MoveToSquadTarget.new(), EnemyInAreaTargetAttack.new(), SkeletAbility.new()]
	ai_navigation_component.choose_action()
	close_enemy_detector.get_child(0).set_deferred("disabled", false)
