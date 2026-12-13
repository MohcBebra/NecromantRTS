extends Area2D
class_name AttackInAreaComponent

@export var type: Attack.AttackType = Attack.AttackType.DIRECTED
@export var damage: int = 1
@export var knockback_force: float = 1.0
@export var is_stunning: bool = false

var hitted_hitboxes: Array[HitboxComponent]

func _on_area_shape_entered(_area_rid: RID, hitbox: HitboxComponent, _area_shape_index: int, _local_shape_index: int) -> void:
	if hitted_hitboxes.has(hitbox):
		return
	
	var attack: Attack = Attack.new()
	attack.type = type
	attack.damage = damage
	attack.knockback_force = knockback_force
	attack.is_stunning = is_stunning
	attack.attack_position = self.global_position
	hitbox.take_attack(attack)
	
	hitted_hitboxes.append(hitbox)
