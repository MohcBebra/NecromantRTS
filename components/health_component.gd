extends Node2D
class_name HealthComponent

signal unit_damaged
signal unit_died

@export var max_health: float = 1.0
@export var health: float

func _ready():
	health = max_health

func decrease_health(damage: float):
	if health <= 0:
		return
	health -= damage
	if health <= 0:
		emit_signal("unit_died")
	emit_signal("unit_damaged")

func uprise_health(healiang: float):
	if (health + healiang) <= max_health:
		health += healiang
	else:
		health = max_health
	
