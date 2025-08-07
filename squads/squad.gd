extends Node2D
class_name Squad

signal squad_position_changed()

enum SquadTeam {RED, BLUE}
@export var squad_team := SquadTeam.RED

@onready var units: Array = self.get_node("Units").get_children()

var squad_position: Vector2

func _ready(): #начальная настройка юнитов
	for u: CharacterBody2D in units:
		if squad_team == 0:
			u.set_collision_layer_value(3, true)
			u.get_node("HitboxComponent").set_collision_layer_value(3, true)
			u.get_node("EnemyDetector").set_collision_mask_value(4, true)
		else:
			u.set_collision_layer_value(4, true)
			u.get_node("HitboxComponent").set_collision_layer_value(4, true)
			u.get_node("EnemyDetector").set_collision_mask_value(3, true)
		u.global_position += Vector2(randi_range(-10,10), randi_range(-10,10))
	squad_position = self.global_position

func move(coords: Vector2): #движение отряда
	squad_position = coords
	emit_signal("squad_position_changed")

func get_squad_position() -> Vector2:
	return squad_position

func get_units() -> Array:
	return units
