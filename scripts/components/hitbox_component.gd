extends Node2D
class_name HitboxComponent

@export var health_component: HealthComponent

func get_attacked(attack: Attack):
	if health_component:
		health_component.decrease_health(attack)
