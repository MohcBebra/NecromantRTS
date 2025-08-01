extends Node2D
class_name SpeedComponent

@export var speed: float = 1

func decrease_speed(f: float):
	if (speed - f) >= 1:
		speed -= f
	else:
		speed = 1

func uprise_speed(f: float):
	speed += f
