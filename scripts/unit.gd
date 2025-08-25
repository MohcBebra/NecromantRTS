extends CharacterBody2D
class_name Unit

signal near_enemies_changed(near_enemies: Array)
signal attack_completed

@onready var anim_tree := $AnimationTree
@onready var health_component: HealthComponent = $HealthComponent
@onready var speed_component: SpeedComponent = $SpeedComponent
@onready var hitbox_component: HitboxComponent = $HitboxComponent
@onready var enemy_detector: Area2D = $EnemyDetector
@onready var ai_navigation_component: AiNavigationComponent = $AiNavigationComponent
var attack_component: AttackComponent = null

@onready var stun_timer: Timer = $StunTimer
@onready var sprite: Sprite2D = $Sprite2D
@onready var team_circle: Sprite2D = $team_circle

var squad: Squad = null

@export var physic_state = PhysicState.IDLE

var near_enemies: Array

func _ready():
	team_circle.scale.x = roundf(float(sprite.texture.get_width()) / float(sprite.hframes) / 20.0)
	
	if get_parent().get_parent() is Squad:
		squad = get_parent().get_parent()
		if squad.squad_team == 0:
			set_collision_layer_value(3, true)
			hitbox_component.set_collision_layer_value(3, true)
			enemy_detector.set_collision_mask_value(4, true)
			team_circle.modulate = Color(1, 0.3, 0.3, 1)
		else:
			set_collision_layer_value(4, true)
			hitbox_component.set_collision_layer_value(4, true)
			enemy_detector.set_collision_mask_value(3, true)
			team_circle.modulate = Color(0.3, 0.3, 1, 1)
	
	ai_navigation_component.max_speed = speed_component.speed
	
	onready()

func onready():
	pass

func _physics_process(_delta: float):
	if physic_state == PhysicState.STUN or physic_state == PhysicState.ATTACK:
		if velocity != Vector2.ZERO:
			velocity -= velocity.normalized() * 10 # * коэффициент трения | 10 - ускорение свободного падения
	
	move_and_slide()

func move_along_the_path(): #физически вызывается действиями чтоб юнит двигался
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
	if attack_component != null:
		if physic_state == PhysicState.ATTACK:
			attack_component.get_child(0).call_deferred("set_disabled", false)
		else:
			attack_component.get_child(0).call_deferred("set_disabled", true)

################################### СИГНАЛЫ ####################################
func _ai_navigation_component_velocity_computed(safe_velocity: Vector2):
	match physic_state:
		PhysicState.MOVE:
			velocity = safe_velocity

func _enemy_detector_body_entered(body: Unit):
	near_enemies.append(body)
	emit_signal("near_enemies_changed", near_enemies)
func _enemy_detector_body_exited(body: Unit):
	near_enemies.erase(body)
	emit_signal("near_enemies_changed", near_enemies)

func _health_component_unit_damaged():
	if physic_state == PhysicState.ATTACK:
		return
	physic_state = PhysicState.STUN
	stun_timer.start()
func _stun_timer_timeout():
	physic_state = PhysicState.IDLE
	ai_navigation_component.choose_action()

func attack_animation_complete():#не общий
	emit_signal("attack_completed")

#################################### RETURN ####################################
func get_actions() -> Array: #у каждого юнита свои действия
	return []

func get_hitbox() -> HitboxComponent:
	return hitbox_component
func get_enemy_detector() -> Area2D:
	return enemy_detector

func get_attack_component() -> AttackComponent:#не общий
	return attack_component

func get_health() -> float:
	return health_component.health
func get_speed() -> float:
	return speed_component.speed
func get_near_enemies() -> Array:
	return near_enemies

func navigation_is_valid() -> bool:
	if NavigationServer2D.map_get_iteration_id(ai_navigation_component.get_navigation_map()) == 0:
		velocity = Vector2.ZERO
		return false
	else:
		return true
