extends CharacterBody2D
class_name Unit

@onready var anim_tree := $AnimationTree
@onready var health_component: HealthComponent = $HealthComponent
@onready var speed_component: SpeedComponent = $SpeedComponent

func get_health() -> float:
	return health_component.health

func get_speed() -> float:
	return speed_component.speed
