extends Node2D
class_name Squad

signal squad_move_position_changed()

@onready var units: Array = self.get_children()

var move_position: Vector2

func _ready():
	#for u: CharacterBody2D in units:
	#	u.global_position += Vector2(randi_range(-10,10), randi_range(-10,10))
	move_position = self.global_position
	move(self.global_position + Vector2(100,0))

func move(coords: Vector2):
	move_position = coords
	squad_move_position_changed.emit()

func get_move_position():
	return move_position
