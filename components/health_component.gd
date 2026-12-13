extends Node2D
class_name HealthComponent

signal stun
signal death

@export var max_health: int = 1
@export var health_label: Label
var health: int

func _ready():
	health = max_health
	
	if health_label:
		health_label.text = str(health)

func decrease_health(attack: Attack):
	if health <= 0:
		return
	health -= attack.damage
	if health <= 0:
		emit_signal("death")
		health_label.hide()
		return
	if attack.is_stunning:
		emit_signal("stun")
	
	if health_label:
		health_label.text = str(health)

#func uprise_health(healing: int):
	#if (health + healing) <= max_health:
		#health += healing
	#else:
		#health = max_health
	#
	#if health_label:
		#health_label.text = str(health)
	#if health_label:
		#health_label.text = str(health)
