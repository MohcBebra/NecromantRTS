extends Area2D
class_name AttackInAreaComponent

@export var damage: float = 1.0
@export var knockback_force: float = 1.0
@export var is_stunning: bool = false

var hitted_hitboxes: Array[HitboxComponent]

func _on_area_entered(hitbox: HitboxComponent):
	if hitted_hitboxes.has(hitbox):
		return
	
	var attack: Attack = Attack.new()
	attack.damage = damage
	attack.knockback_force = knockback_force
	attack.is_stunning = is_stunning
	attack.attack_position = self.global_position
	hitbox.take_attack(attack)
	
	hitted_hitboxes.append(hitbox)
