extends Node2D
class_name HealthComponent

signal stun
signal death

@export var max_health: float = 1.0
@export var health: float

func _ready():
	health = max_health

func decrease_health(attack: Attack):
	if health <= 0:
		return
	health -= attack.damage
	if health <= 0:
		emit_signal("death")
	if attack.is_stunning:
		emit_signal("stun")

func uprise_health(healiang: float):
	if (health + healiang) <= max_health:
		health += healiang
	else:
		health = max_health
	
