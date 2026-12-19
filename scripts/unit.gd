extends CharacterBody2D
class_name Unit

signal near_enemies_changed(near_enemies: Array)
signal enemies_in_attack_area_changed(enemies_in_attack_area: Array)
signal death_complete
signal attack_completed
signal ability_completed

@onready var anim_tree := $AnimationTree
@onready var health_component: HealthComponent = $HealthComponent
@onready var speed_component: SpeedComponent = $SpeedComponent
@onready var hitbox_component: HitboxComponent = $HitboxComponent
@onready var enemy_detector: Area2D = $EnemyDetector
@onready var attack_area: Area2D = $AttackArea
@onready var ai_navigation_component: AiNavigationComponent = $AiNavigationComponent
@onready var stun_timer: Timer = $StunTimer
@onready var ability_timer: Timer = $AbilityTimer
@onready var sprite_2d: Sprite2D = $Sprite2D
@onready var team_circle: Sprite2D = $team_circle
@onready var info_label: RichTextLabel = $InfoLabel
@onready var attack_in_area_component: AttackInAreaComponent = $AttackInAreaComponent
@onready var health_label: Label = $HealthLabel
var friend_detector: Area2D = null


var squad: Squad = null

var actions: Array[GoapAction]:
	set = set_actions

@export var physic_state = PhysicState.IDLE

var near_enemies: Array
var enemies_in_attack_area: Array
var target_enemy: Unit = null
var last_attack_position: Vector2

enum UnitType {MELEE, RANGED}
@export_group("species")
@export var unit_type: UnitType = UnitType.MELEE
@export var has_aoe: bool = false
@export var is_targetable: bool = true
@export var is_direct_damagable: bool = true

@export var aggression: int = 0:
	set = set_agression

func set_actions(new_actions: Array[GoapAction]):
	actions = new_actions
	ai_navigation_component.actions = actions
	for a: GoapAction in ai_navigation_component.actions:
		a._set_own_parameters()

func set_agression(new_agression: int):
	aggression = new_agression
	if sprite_2d:
		sprite_2d.modulate = Color(new_agression / 2. + 1., 1.0, 1.0, 1.0)

func _ready():
	team_circle.scale.x = roundf(float(sprite_2d.texture.get_width()) / float(sprite_2d.hframes) / 20.0)
	
	if get_parent().get_parent() is Squad:
		squad = get_parent().get_parent()
		match squad.team:
			0:
				set_collision_layer_value(3, true)
				hitbox_component.set_collision_layer_value(3, true)
				enemy_detector.set_collision_mask_value(4, true)
				attack_area.set_collision_mask_value(4, true)
				attack_in_area_component.set_collision_mask_value(4, true)
				team_circle.modulate = Color(1, 0.3, 0.3, 1)
			1:
				set_collision_layer_value(4, true)
				hitbox_component.set_collision_layer_value(4, true)
				enemy_detector.set_collision_mask_value(3, true)
				attack_area.set_collision_mask_value(3, true)
				attack_in_area_component.set_collision_mask_value(3, true)
				team_circle.modulate = Color(0.3, 0.3, 1, 1)
	
	ai_navigation_component.max_speed = speed_component.speed
	
	onready()

func onready():
	pass

func _physics_process(_delta: float):
	## скольжение при состояниях
	if physic_state != PhysicState.MOVE:
		if velocity != Vector2.ZERO:
			if (velocity.x < 5. and velocity.x > -5.) and (velocity.y < 5. and velocity.y > -5.):
				velocity = Vector2.ZERO
			else:
				velocity -= velocity.normalized() * 10 # * коэффициент трения * ускорение свободного падения
	move_and_slide()
	
	additional_physics_process()

func additional_physics_process():
	pass

func move_along_the_path(): ## физически вызывается действиями чтоб юнит двигался
	if ai_navigation_component.is_navigation_finished():
		velocity = Vector2.ZERO
		physic_state = PhysicState.IDLE
		return
	var next_path_position: Vector2 = ai_navigation_component.get_next_path_position()
	var new_velocity: Vector2 = global_position.direction_to(next_path_position) * speed_component.speed
	if ai_navigation_component.avoidance_enabled:
		ai_navigation_component.set_velocity(new_velocity)
	else:
		_ai_navigation_component_velocity_computed(new_velocity)
	physic_state = PhysicState.MOVE

################################### CHANGES ####################################
func change_state(state):
	physic_state = state
	if physic_state == PhysicState.ATTACK:
		attack_in_area_component.get_child(0).call_deferred("set_disabled", false)
	else:
		attack_in_area_component.get_child(0).call_deferred("set_disabled", true)

func stun():
	physic_state = PhysicState.STUN
	ai_navigation_component.current_action = null
func unstun():
	physic_state = PhysicState.IDLE
	await get_tree().physics_frame
	ai_navigation_component.choose_action()

func set_target_enemy(en: Unit): ## можно переопределить
	target_enemy = en

################################### СИГНАЛЫ ####################################
func _ai_navigation_component_velocity_computed(safe_velocity: Vector2):
	match physic_state:
		PhysicState.MOVE:
			velocity = safe_velocity

func _enemy_detector_area_shape_entered(_area_rid: RID, area: HitboxComponent, _area_shape_index: int, _local_shape_index: int):
	near_enemies.append(area.get_parent())
	emit_signal("near_enemies_changed", near_enemies)
func _enemy_detector_area_shape_exited(_area_rid: RID, area: HitboxComponent, _area_shape_index: int, _local_shape_index: int):
	near_enemies.erase(area.get_parent())
	emit_signal("near_enemies_changed", near_enemies)

func _attack_area_area_shape_entered(_area_rid: RID, area: HitboxComponent, _area_shape_index: int, _local_shape_index: int):
	enemies_in_attack_area.append(area.get_parent())
	emit_signal("enemies_in_attack_area_changed", enemies_in_attack_area)
func _attack_area_area_shape_exited(_area_rid: RID, area: HitboxComponent, _area_shape_index: int, _local_shape_index: int):
	enemies_in_attack_area.erase(area.get_parent())
	emit_signal("enemies_in_attack_area_changed", enemies_in_attack_area)

func stun_with_timer():
	stun()
	if not stun_timer.is_stopped():
		stun_timer.stop()
	stun_timer.start()

func _stun_timer_timeout():
	unstun()

func death_animation_complete():
	emit_signal("death_complete")
func attack_animation_complete(): ## не общий
	attack_in_area_component.hitted_hitboxes.clear()
	emit_signal("attack_completed")
func ability_animation_complete(): ## не общий
	emit_signal("ability_completed")

func death():
	physic_state = PhysicState.DEATH
	velocity = Vector2.ZERO
	attack_in_area_component.get_child(0).call_deferred("set_disabled", true)
	hitbox_component.get_child(0).call_deferred("set_disabled", true)
	team_circle.hide()
	info_label.hide()
	health_label.hide()
	
	if ai_navigation_component.current_action != null:
		ai_navigation_component.current_action = null
	if squad != null:
		squad.unit_died(self)
	if anim_tree.tree_root != null:
		await death_complete
	call_deferred("queue_free")

func _hitbox_component_taked_attack(attack: Attack) -> void: ## считываем атаку
	last_attack_position = attack.attack_position

#################################### RETURN ####################################
func get_actions() -> Array: ## у каждого юнита свои действия
	return actions

func get_hitbox() -> HitboxComponent:
	return hitbox_component
func get_enemy_detector() -> Area2D:
	return enemy_detector
func get_ability_timer() -> Timer:
	return ability_timer
func get_attack_area() -> Area2D:
	return attack_area

func get_health() -> float:
	return health_component.health
func get_speed() -> float:
	return speed_component.speed
func get_near_enemies() -> Array:
	return near_enemies

func get_best_enemy() -> Unit: ## для получения наилучшего врага из других скриптов
	var near_enemies1 := near_enemies.duplicate()
	if attack_in_area_component.type == Attack.AttackType.DIRECTED:
		for enemy: Unit in near_enemies1:
			if not enemy.is_direct_damagable:
				near_enemies1.erase(enemy)
	
	if near_enemies1.is_empty(): return null
	if near_enemies1.size() == 1:
		return near_enemies1[0]
	
	var low_hp_enemy: Unit = near_enemies1[0]
	for enemy: Unit in near_enemies1:
		if enemy.get_health() < low_hp_enemy.get_health():
			low_hp_enemy = enemy
	if low_hp_enemy.get_speed() < get_speed():
		return low_hp_enemy
	
	var nearest_enemy: Unit = near_enemies1[0]
	for enemy: Unit in near_enemies1:
		if global_position.distance_to(enemy.global_position) < global_position.distance_to(nearest_enemy.global_position):
			nearest_enemy = enemy
	
	if get_health() < nearest_enemy.get_health():
		return nearest_enemy
	if is_instance_valid(squad.get_squad_target()):
		if near_enemies1.has(squad.get_squad_target()):
			return squad.get_squad_target()
	
	return nearest_enemy

func get_closest_enemy() -> Unit:
	if near_enemies.is_empty(): return null
	var nearest_enemy: Unit = near_enemies[0]
	for enemy: Unit in near_enemies:
		if global_position.distance_to(enemy.global_position) < global_position.distance_to(nearest_enemy.global_position):
			nearest_enemy = enemy
	return nearest_enemy

func navigation_is_valid() -> bool:
	if NavigationServer2D.map_get_iteration_id(ai_navigation_component.get_navigation_map()) == 0:
		velocity = Vector2.ZERO
		return false
	else:
		return true
