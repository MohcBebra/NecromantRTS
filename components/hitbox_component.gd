extends Node2D
class_name HitboxComponent

@export var health_component: HealthComponent
@export var agent_is_pushes_away: bool = true

func take_attack(attack: Attack):
	if health_component:
		health_component.decrease_health(attack.damage)
	
	if agent_is_pushes_away:
		var agent: Unit = get_parent()
		agent.velocity += attack.attack_position.direction_to(agent.global_position) * attack.knockback_force
