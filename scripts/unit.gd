extends CharacterBody2D
class_name Unit

signal near_enemies_changed(near_enemies: Array)

@onready var anim_tree := $AnimationTree
@onready var health_component: HealthComponent = $HealthComponent
@onready var speed_component: SpeedComponent = $SpeedComponent
@onready var hitbox_component: HitboxComponent = $HitboxComponent
@onready var enemy_detector: Area2D = $EnemyDetector
@onready var ai_navigation_component: AiNavigationComponent = $AiNavigationComponent

@export var physic_state = 0

var near_enemies: Array

func _ready():
	ai_navigation_component.max_speed = speed_component.speed

func _physics_process(_delta: float):
	move_and_slide()

func get_actions() -> Array:
	return []

func move_along_the_path():
	if ai_navigation_component.is_navigation_finished():
		velocity = Vector2.ZERO
		physic_state = 0
		return
	var next_path_position: Vector2 = ai_navigation_component.get_next_path_position()
	var new_velocity: Vector2 = global_position.direction_to(next_path_position) * speed_component.speed
	if ai_navigation_component.avoidance_enabled:
		ai_navigation_component.set_velocity(new_velocity)
	else:
		_ai_navigation_component_velocity_computed(new_velocity)
	physic_state = 1

################################### CHANGES ####################################
func change_state(state: int):
	physic_state = state

################################### СИГНАЛЫ ####################################
func _ai_navigation_component_velocity_computed(safe_velocity: Vector2):
	if physic_state == 1:
		velocity = safe_velocity

func _enemy_detector_body_entered(body: Unit):
	near_enemies.append(body)
	emit_signal("near_enemies_changed", near_enemies)
func _enemy_detector_body_exited(body: Unit):
	near_enemies.erase(body)
	emit_signal("near_enemies_changed", near_enemies)

#################################### RETURN ####################################
func get_hitbox() -> HitboxComponent:
	return hitbox_component
func get_enemy_detector() -> Area2D:
	return enemy_detector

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
