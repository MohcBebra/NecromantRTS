extends Node2D
class_name HitboxComponent

signal taked_attack(attack: Attack)

@export var health_component: HealthComponent
@export var agent_is_pushes_away: bool = true

func take_attack(attack: Attack):
	if attack.type == Attack.AttackType.DIRECTED:
		if not get_parent().is_direct_damagable:
			return
	emit_signal("taked_attack", attack)
	
	if health_component:
		health_component.decrease_health(attack)
	
	if agent_is_pushes_away:
		var agent: Unit = get_parent()
		
		agent.velocity += attack.attack_position.direction_to(agent.global_position) * attack.knockback_force
