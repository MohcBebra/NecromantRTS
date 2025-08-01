extends Area2D
class_name HealthComponent

@export var max_health: float = 1.0
@export var health: float

func _ready():
	health = max_health

func decrease_health(attack: Attack):
	health -= attack.damage
	
	if health <= 0:
		get_parent().queue_free()

func uprise_health(healiang: float):
	if (health + healiang) <= max_health:
		health += healiang
	else:
		health = max_health
	
