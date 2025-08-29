extends Area2D
class_name AttackInAreaComponent

@export var damage: float = 1.0
@export var knockback_force: float = 1.0
@export var is_stunning: bool = false

func _on_area_entered(hitbox: HitboxComponent):
	var attack: Attack = Attack.new()
	attack.damage = damage
	attack.knockback_force = knockback_force
	attack.is_stunning = is_stunning
	attack.attack_position = self.global_position
	hitbox.take_attack(attack)
